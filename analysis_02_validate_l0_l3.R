args <- commandArgs(trailingOnly = TRUE)
eicu_input <- if (length(args) >= 1L) args[[1L]] else Sys.getenv("EICU_FEATURES_CSV")
model_path <- if (length(args) >= 2L) args[[2L]] else Sys.getenv("MIMIC_MODELS_RDS", "outputs/mimic_multinomial_facility_models_four.rds")
output_dir <- if (length(args) >= 3L) args[[3L]] else Sys.getenv("ANALYSIS_OUTPUT_DIR", "outputs")
if (!nzchar(eicu_input) || !file.exists(eicu_input)) stop("Provide a harmonized eICU CSV as the first argument or EICU_FEATURES_CSV")
if (!file.exists(model_path)) stop("MIMIC model RDS not found")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
utils_script <- if (file.exists("R/analysis_utils.R")) "R/analysis_utils.R" else "analysis_utils.R"
source(utils_script)
dat <- readr::read_csv(eicu_input, show_col_types = FALSE)
models <- readRDS(model_path); results <- list(); l3_models <- list()
for (h in LANDMARKS) {
  x <- dat %>% filter(landmark_h == h, !is.na(facility_code))
  fit <- models[[as.character(h)]]
  xmat <- apply_median_imputation(design_matrix(x), fit$imputation)
  p0 <- predict_multinomial(fit$model, xmat)
  p1 <- p2 <- p0
  for (k in 1:3) {
    yk <- as.integer(x$facility_code == k)
    p1[, k] <- recalibrate_binary(yk, p0[, k], "L1")
    p2[, k] <- recalibrate_binary(yk, p0[, k], "L2")
  }
  p1 <- p1 / rowSums(p1); p2 <- p2 / rowSums(p2)
  set.seed(20260823 + h)
  l3_data <- dat %>% filter(landmark_h == h) %>% mutate(split = "train")
  l3 <- fit_landmark_multinomial(l3_data, h)
  p3 <- predict_multinomial(l3$model, apply_median_imputation(design_matrix(x), l3$imputation))
  l3_models[[as.character(h)]] <- l3
  for (level in c("L0", "L1", "L2", "L3")) {
    pp <- list(L0 = p0, L1 = p1, L2 = p2, L3 = p3)[[level]]
    for (k in 1:3) results[[length(results) + 1L]] <-
      binary_metrics(as.integer(x$facility_code == k), pp[, k]) %>%
        mutate(landmark_h = h, level = level, class = k)
  }
}
saveRDS(l3_models, file.path(output_dir, "eicu_l3_models_four.rds"))
readr::write_csv(bind_rows(results), file.path(output_dir, "eicu_external_l0_l3_metrics_four.csv"))
cat("Completed eICU L0-L3 external validation.\n")
