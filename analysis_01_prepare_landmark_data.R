# Validate a harmonized landmark CSV before modeling. This script does not
# alter source data and writes only a schema/duplicate audit.
args <- commandArgs(trailingOnly = TRUE)
input <- if (length(args) >= 1L) args[[1L]] else Sys.getenv("LANDMARK_FEATURES_CSV")
output <- if (length(args) >= 2L) args[[2L]] else file.path(Sys.getenv("ANALYSIS_OUTPUT_DIR", "outputs"), "landmark_input_audit.csv")
if (!nzchar(input) || !file.exists(input)) stop("Provide a harmonized landmark CSV")
suppressPackageStartupMessages({library(readr); library(dplyr); library(tibble)})
dat <- read_csv(input, show_col_types = FALSE)
required <- c("stay_key", "landmark_h", "facility_code")
if (!all(required %in% names(dat))) stop("Missing required columns: ", paste(setdiff(required, names(dat)), collapse = ", "))
audit <- tibble(input = input, n_rows = nrow(dat), n_stays = n_distinct(dat$stay_key),
                n_duplicate_keys = sum(duplicated(dat[c("stay_key", "landmark_h")])),
                invalid_landmarks = sum(!dat$landmark_h %in% c(24L, 48L, 72L, 96L)),
                invalid_outcomes = sum(!dat$facility_code %in% 1:3))
dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
write_csv(audit, output)
print(audit)

