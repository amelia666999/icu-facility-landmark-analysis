# Four-Landmark ICU Facility-Based Disposition Prediction

This repository contains the shareable analysis layer for the study:

**Four-Landmark Dynamic Prediction of Post-ICU Facility-Based Disposition: Development, External Validation, and Calibration Drift Across MIMIC-IV and eICU-CRD**

## Scope

The repository is being released in stages. The initial safe release contains pure SOFA scoring functions, PaO2/FiO2 pairing logic, and unit tests. Database extraction scripts will be added only after absolute paths, credentials, and restricted-data dependencies have been removed.

MIMIC-IV and eICU-CRD patient-level data are not included and must be obtained directly from PhysioNet under its credentialing and data-use requirements.

## Run the current tests

From the repository root, with R installed:

```r
source("tests/test_sofa_rules.R")
source("tests/test_pao2_fio2_pairing.R")
```

## Reproducibility boundary

The final release will document R/Python versions, package dependencies, execution order, and a stable version tag. No passwords, tokens, database configuration files, raw tables, staged partitions, or patient-level outputs belong in this repository.

## License

License selection is pending author confirmation.

