args <- commandArgs(trailingOnly = TRUE)
input <- if (length(args) >= 1L) args[[1L]] else Sys.getenv("PREDICTIONS_CSV")
output <- if (length(args) >= 2L) args[[2L]] else file.path(Sys.getenv("ANALYSIS_OUTPUT_DIR", "outputs"), "facility_model_metrics_with_95ci_four.csv")
if (!nzchar(input) || !file.exists(input)) stop("Provide a prediction CSV with y, probability, landmark_h, class, and group")
dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
utils_script <- if (file.exists("R/analysis_utils.R")) "R/analysis_utils.R" else "analysis_utils.R"
source(utils_script)
B <- as.integer(Sys.getenv("BOOTSTRAP_REPS", "1000"))
if (!is.finite(B) || B < 100) stop("BOOTSTRAP_REPS must be >=100")
set.seed(as.integer(Sys.getenv("BOOTSTRAP_SEED", "20260823")))
dat <- readr::read_csv(input, show_col_types = FALSE)
required <- c("y", "probability", "landmark_h", "class", "group")
if (!all(required %in% names(dat))) stop("Missing columns: ", paste(setdiff(required, names(dat)), collapse = ", "))
one <- function(x) {
  est <- binary_metrics(x$y, x$probability)
  draws <- replicate(B, {
    idx <- sample.int(nrow(x), nrow(x), replace = TRUE)
    binary_metrics(x$y[idx], x$probability[idx])
  }, simplify = FALSE) %>% bind_rows()
  bind_rows(lapply(names(est), function(v) tibble(metric = v, estimate = est[[v]],
    lower95 = quantile(draws[[v]], 0.025, na.rm = TRUE),
    upper95 = quantile(draws[[v]], 0.975, na.rm = TRUE), B = B)))
}
res <- dat %>% group_by(landmark_h, class, group) %>% group_split() %>% lapply(function(x) {
  one(x) %>% mutate(landmark_h = x$landmark_h[[1L]], class = x$class[[1L]], group = x$group[[1L]])
}) %>% bind_rows()
readr::write_csv(res, output)
cat("Wrote", B, "bootstrap replicates per analysis cell.\n")
