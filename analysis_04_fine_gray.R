args <- commandArgs(trailingOnly = TRUE)
input_dir <- if (length(args) >= 1L) args[[1L]] else Sys.getenv("INDEXED_SURVIVAL_DIR", "outputs")
output_path <- if (length(args) >= 2L) args[[2L]] else file.path(Sys.getenv("ANALYSIS_OUTPUT_DIR", "outputs"), "fine_gray_facility_indexed_four.csv")
if (!dir.exists(input_dir)) stop("Indexed survival input directory not found")
dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
suppressPackageStartupMessages({library(survival); library(dplyr); library(tibble); library(readr)})
components <- c("age", "coagulation", "liver", "renal", "cns", "respiration", "cardiovascular")
events <- c("Home", "Facility-based", "Death")
run_one <- function(path, source_db, h) {
  x <- readRDS(path)
  required <- c("event_time_h", "event_code", components)
  if (!all(required %in% names(x))) stop("Missing Fine-Gray columns in ", path)
  x$event_time_h <- as.numeric(x$event_time_h)
  x$event_code <- as.integer(x$event_code)
  for (v in components) {
    z <- as.numeric(x[[v]])
    z[!is.finite(z)] <- if (any(is.finite(z))) median(z[is.finite(z)]) else 0
    x[[v]] <- z
  }
  x$event_factor <- factor(x$event_code, levels = 0:3, labels = c("censor", events))
  out <- list()
  for (event in events) {
    fg_data <- finegray(Surv(event_time_h, event_factor) ~ ., data = x[c("event_time_h", "event_factor", components)], etype = event)
    fit <- coxph(Surv(fgstart, fgstop, fgstatus) ~ age + coagulation + liver + renal + cns + respiration + cardiovascular,
                 data = fg_data, weights = fgwt)
    co <- summary(fit)$coefficients
    out[[length(out) + 1L]] <- tibble(source_db = source_db, landmark_h = h,
      target_event = event, variable = rownames(co), sHR = exp(co[, "coef"]),
      se = co[, "se(coef)"], lower95 = exp(co[, "coef"] - 1.96 * co[, "se(coef)"]),
      upper95 = exp(co[, "coef"] + 1.96 * co[, "se(coef)"]),
      p_value = co[, "Pr(>|z|)"])
  }
  bind_rows(out)
}
files <- list.files(input_dir, pattern = "^indexed_facility_survival_(mimic|eicu)_[0-9]+h\\.rds$", full.names = TRUE)
if (!length(files)) stop("No indexed survival RDS files found")
rows <- lapply(files, function(path) {
  m <- regexec("indexed_facility_survival_(mimic|eicu)_([0-9]+)h\\.rds$", basename(path))
  z <- regmatches(basename(path), m)[[1L]]
  run_one(path, z[[2L]], as.integer(z[[3L]]))
})
write_csv(bind_rows(rows), output_path)
cat("Completed Fine-Gray sensitivity analysis.\n")

