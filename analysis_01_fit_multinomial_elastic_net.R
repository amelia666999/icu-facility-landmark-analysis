args <- commandArgs(trailingOnly = TRUE)
input <- if (length(args) >= 1L) args[[1L]] else Sys.getenv("MIMIC_FEATURES_CSV")
output_dir <- if (length(args) >= 2L) args[[2L]] else Sys.getenv("ANALYSIS_OUTPUT_DIR", "outputs")
if (!nzchar(input) || !file.exists(input)) stop("Provide a harmonized MIMIC CSV as the first argument or MIMIC_FEATURES_CSV")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
utils_script <- if (file.exists("R/analysis_utils.R")) "R/analysis_utils.R" else "analysis_utils.R"
source(utils_script)
dat <- readr::read_csv(input, show_col_types = FALSE)
models <- list(); metrics <- list()
for (h in LANDMARKS) {
  fit <- fit_landmark_multinomial(dat, h)
  models[[as.character(h)]] <- fit
  x <- dat %>% filter(landmark_h == h, split %in% c("train", "validation"), !is.na(facility_code))
  p <- predict_multinomial(fit$model, apply_median_imputation(design_matrix(x), fit$imputation))
  for (set_name in c("train", "validation")) {
    keep <- x$split == set_name
    for (k in 1:3) metrics[[length(metrics) + 1L]] <-
      binary_metrics(as.integer(x$facility_code[keep] == k), p[keep, k]) %>%
        mutate(dataset = paste0("mimic_", set_name), landmark_h = h, class = k)
  }
}
saveRDS(models, file.path(output_dir, "mimic_multinomial_facility_models_four.rds"))
readr::write_csv(bind_rows(metrics), file.path(output_dir, "mimic_multinomial_facility_metrics_four.csv"))
cat("Fitted four landmark multinomial Elastic Net models.\n")
