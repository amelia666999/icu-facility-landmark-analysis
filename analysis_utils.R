suppressPackageStartupMessages({
  library(dplyr)
  library(tibble)
  library(glmnet)
  library(pROC)
})

LANDMARKS <- c(24L, 48L, 72L, 96L)
SOFA_COMPONENTS <- c("coagulation", "liver", "renal", "cns", "respiration", "cardiovascular")
MODEL_PREDICTORS <- c(
  "age", "creatinine", "bilirubin", "platelets", "glucose", "lactate",
  "pf_ratio", "gcs_total", "urine_ml_24h", "map", "dose_score",
  SOFA_COMPONENTS, paste0(SOFA_COMPONENTS, "_missing"), "sex_male", "sex_missing",
  "resp_support_any", "resp_support_missing"
)

as_numeric_safe <- function(x) {
  if (is.numeric(x)) return(as.numeric(x))
  z <- tolower(trimws(as.character(x)))
  ifelse(z %in% c("true", "yes", "y", "1"), 1,
         ifelse(z %in% c("false", "no", "n", "0"), 0,
                suppressWarnings(as.numeric(z))))
}

design_matrix <- function(dat, predictors = MODEL_PREDICTORS) {
  dat$sex_male <- ifelse(tolower(trimws(as.character(dat$sex))) == "male", 1,
                         ifelse(tolower(trimws(as.character(dat$sex))) == "female", 0, NA))
  dat$sex_missing <- as.integer(is.na(dat$sex_male))
  dat$resp_support_any <- ifelse(is.na(dat$resp_support), NA_real_,
                                 as.integer(nchar(trimws(as.character(dat$resp_support))) > 0))
  dat$resp_support_missing <- as.integer(is.na(dat$resp_support_any))
  for (v in predictors) if (!v %in% names(dat)) dat[[v]] <- NA_real_
  x <- as.matrix(as.data.frame(lapply(dat[predictors], as_numeric_safe)))
  colnames(x) <- predictors
  x
}

fit_median_imputation <- function(x) {
  apply(x, 2, function(z) {
    z <- z[is.finite(z)]
    if (length(z)) median(z) else 0
  })
}

apply_median_imputation <- function(x, medians) {
  stopifnot(ncol(x) == length(medians))
  for (j in seq_along(medians)) {
    z <- x[, j]
    z[!is.finite(z)] <- medians[[j]]
    x[, j] <- z
  }
  x
}

fit_landmark_multinomial <- function(dat, h, alpha_grid = c(0.1, 0.5, 0.9), seed = 20260823) {
  tr <- dat %>% filter(landmark_h == h, split == "train", !is.na(facility_code))
  y <- factor(tr$facility_code, levels = 1:3)
  x0 <- design_matrix(tr)
  medians <- fit_median_imputation(x0)
  x <- apply_median_imputation(x0, medians)
  set.seed(seed + h)
  fits <- lapply(alpha_grid, function(a) {
    cv.glmnet(x, y, family = "multinomial", alpha = a, nfolds = 5,
              type.measure = "deviance", standardize = TRUE)
  })
  scores <- vapply(fits, function(f) min(f$cvm), numeric(1))
  i <- which.min(scores)
  list(model = fits[[i]], imputation = medians, predictors = colnames(x),
       alpha = alpha_grid[[i]], landmark_h = h)
}

predict_multinomial <- function(fit, x) {
  p <- predict(fit, x, s = "lambda.min", type = "response")
  if (is.list(p)) p <- as.matrix(do.call(cbind, p))
  if (length(dim(p)) == 3L) p <- p[, , 1L]
  p <- as.matrix(p)
  if (ncol(p) == 1L) p <- cbind(1 - p, p)
  colnames(p) <- as.character(seq_len(ncol(p)))
  p
}

binary_metrics <- function(y, p) {
  y <- as.integer(y)
  p <- pmin(pmax(as.numeric(p), 1e-7), 1 - 1e-7)
  auc <- tryCatch(as.numeric(pROC::roc(y, p, quiet = TRUE, direction = "<")$auc),
                  error = function(e) NA_real_)
  lp <- qlogis(p)
  intercept <- tryCatch(unname(coef(glm(y ~ 1 + offset(lp), family = binomial()))[1]),
                        error = function(e) NA_real_)
  slope <- tryCatch(unname(coef(glm(y ~ lp, family = binomial()))[2]),
                    error = function(e) NA_real_)
  bins <- cut(p, breaks = seq(0, 1, length.out = 11), include.lowest = TRUE)
  tab <- tibble(y = y, p = p, bin = bins) %>% group_by(bin) %>%
    summarise(n = n(), pbar = mean(p), ybar = mean(y), .groups = "drop")
  ece <- sum(tab$n * abs(tab$pbar - tab$ybar)) / sum(tab$n)
  ord <- order(p, decreasing = TRUE)
  yy <- y[ord]
  precision <- cumsum(yy) / seq_along(yy)
  recall <- cumsum(yy) / sum(yy)
  auprc <- if (sum(yy) > 0) sum(diff(c(0, recall)) * precision) else NA_real_
  tibble(c_stat = auc, auprc = auprc, brier = mean((p - y)^2),
         cal_intercept = intercept, cal_slope = slope, ece = ece,
         n = length(y), prevalence = mean(y))
}

recalibrate_binary <- function(y, p, level = c("L1", "L2")) {
  level <- match.arg(level)
  lp <- qlogis(pmin(pmax(p, 1e-7), 1 - 1e-7))
  if (level == "L1") return(plogis(coef(glm(y ~ 1 + offset(lp), family = binomial()))[[1]] + lp))
  fit <- glm(y ~ lp, family = binomial())
  plogis(coef(fit)[[1]] + coef(fit)[[2]] * lp)
}

decision_curve <- function(y, p, thresholds = seq(0.05, 0.95, 0.05)) {
  n <- length(y)
  prev <- mean(y)
  bind_rows(lapply(thresholds, function(t) {
    treated <- p >= t
    tp <- sum(treated & y == 1L)
    fp <- sum(treated & y == 0L)
    tibble(threshold = t, net_benefit = tp / n - fp / n * t / (1 - t),
           treat_all = prev - (1 - prev) * t / (1 - t), treat_none = 0)
  }))
}

