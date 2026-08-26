# Analysis entry points

All scripts accept local file paths or environment variables and contain no database credentials.

1. `00_extract_local.R` runs a user-supplied SQL file against an authorized local MIMIC-IV or eICU-CRD database. SQL files are intentionally not included because they depend on local schema setup and restricted data access.
2. `01_prepare_landmark_data.R` checks one-row-per-stay/landmark keys, landmark values, and outcome coding.
3. `01_fit_multinomial_elastic_net.R` fits four landmark models on a harmonized MIMIC feature CSV.
4. `02_validate_l0_l3.R` evaluates frozen MIMIC models on eICU and fits the prespecified L3 local model.
5. `03_calibration_drift_dca.R` derives cross-landmark calibration drift and decision-curve outputs from validation predictions.
6. `04_fine_gray.R` runs the secondary competing-risk sensitivity analysis on indexed survival tables.
7. `05_bootstrap_ci.R` computes bootstrap confidence intervals. Set `BOOTSTRAP_REPS=1000` for the prespecified analysis.

Expected feature columns and outcome coding are documented in `data_dictionary_template.csv`.

