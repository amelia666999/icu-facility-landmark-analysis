# Minimum Reproducibility Package

This package supports verification of the manuscript's reported aggregate results. It contains executable analysis code, prespecified variable and method summaries, aggregate tables, calibration-drift/DCA/Fine-Gray outputs, and figures.

## Included

- Parameterized R analysis scripts and unit tests
- MIT License, `DESCRIPTION`, and `CITATION.cff`
- A harmonized input-field template without patient records
- Aggregate manuscript tables and model-performance outputs
- Aggregate calibration-drift, DCA, Fine-Gray, complete-case, and hospital-heterogeneity outputs
- Two manuscript figures

## Not included

MIMIC-IV/eICU-CRD raw tables, patient-level extracts, staged partitions, patient-level predictions, model RDS files, database SQL files, credentials, and connection configuration are excluded. These data are restricted and must be obtained directly from PhysioNet by an authorized researcher.

## Verification boundary

The aggregate files permit checking the numerical values reported in tables and figures. Full rerunning of the analysis additionally requires authorized local database access and local extraction according to the study SAP. The public scripts use explicit input paths and environment variables; they do not contain credentials.

## Frozen analysis features

- Landmarks: 24, 48, 72, and 96 hours
- Development: MIMIC-IV
- External validation: eICU-CRD
- Updating levels: L0 direct transport, L1 intercept recalibration, L2 intercept-plus-slope recalibration, L3 eICU redevelopment
- Primary model: landmark-specific multinomial Elastic Net
- Bootstrap: 1,000 replicates for reported uncertainty
- Fine-Gray: secondary competing-risk sensitivity analysis
- P/F: MIMIC official derived ratio; eICU raw PaO2/FiO2 pairing, treated as measurement heterogeneity

