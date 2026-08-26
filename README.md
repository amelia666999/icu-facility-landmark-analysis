# Four-Landmark ICU Facility-Based Disposition Prediction

This repository contains the shareable analysis layer for the study:

**Four-Landmark Dynamic Prediction of Post-ICU Facility-Based Disposition: Development, External Validation, and Calibration Drift Across MIMIC-IV and eICU-CRD**

## Scope

The repository is being released in stages. The public release contains pure SOFA scoring functions, PaO2/FiO2 pairing logic, parameterized local extraction, model fitting, L0-L3 validation, calibration drift, DCA, Fine-Gray sensitivity analysis, bootstrap utilities, and unit tests. Database-specific SQL and restricted patient-level data are intentionally excluded.

MIMIC-IV and eICU-CRD patient-level data are not included and must be obtained directly from PhysioNet under its credentialing and data-use requirements.

## Run the current tests

From the repository root, with R installed:

```r
source("test_sofa_rules.R")
source("test_pao2_fio2_pairing.R")
```

From the repository root, run `Rscript tests/test_sofa_rules.R` and `Rscript tests/test_pao2_fio2_pairing.R`.

## Main analysis workflow

Run `analysis/01_prepare_landmark_data.R`, then `analysis/01_fit_multinomial_elastic_net.R`, `analysis/02_validate_l0_l3.R`, `analysis/03_calibration_drift_dca.R`, `analysis/04_fine_gray.R`, and `analysis/05_bootstrap_ci.R` with authorized local input files. The same scripts are also available as uniquely named root-level files in the web-upload release. Each accepts explicit file arguments or documented environment variables.

## Reproducibility boundary

The release documents R/Python versions, package dependencies, execution order, and a stable version tag. No passwords, tokens, database configuration files, raw tables, staged partitions, or patient-level outputs belong in this repository.

## License

Released under the MIT License. This license applies to the code only; it does not grant access to MIMIC-IV or eICU-CRD data.
