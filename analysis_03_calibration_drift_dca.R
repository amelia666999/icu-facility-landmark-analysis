args <- commandArgs(trailingOnly = TRUE)
metrics_path <- if (length(args) >= 1L) args[[1L]] else Sys.getenv("VALIDATION_METRICS_CSV", "outputs/eicu_external_l0_l3_metrics_four.csv")
predictions_path <- if (length(args) >= 2L) args[[2L]] else Sys.getenv("VALIDATION_PREDICTIONS_RDS", "outputs/eicu_validation_predictions_four.rds")
output_dir <- if (length(args) >= 3L) args[[3L]] else Sys.getenv("ANALYSIS_OUTPUT_DIR", "outputs")
if (!file.exists(metrics_path)) stop("Validation metrics CSV not found")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
utils_script <- if (file.exists("R/analysis_utils.R")) "R/analysis_utils.R" else "analysis_utils.R"
source(utils_script)
metrics <- readr::read_csv(metrics_path, show_col_types = FALSE)
drift <- metrics %>%
  select(landmark_h, level, class, cal_intercept, cal_slope, ece) %>%
  group_by(landmark_h, class) %>%
  mutate(delta_slope = cal_slope - cal_slope[level == "L0"][1L],
         delta_ece = ece - ece[level == "L0"][1L]) %>%
  ungroup()
readr::write_csv(drift, file.path(output_dir, "calibration_drift_curve_four.csv"))
if (file.exists(predictions_path)) {
  pred <- readRDS(predictions_path)
  dca <- bind_rows(lapply(pred, function(x) {
    decision_curve(x$y, x$probability) %>%
      mutate(landmark_h = x$landmark_h, class = x$class, level = x$level)
  }))
  readr::write_csv(dca, file.path(output_dir, "dca_facility_four.csv"))
}
cat("Wrote calibration drift and DCA outputs.\n")
