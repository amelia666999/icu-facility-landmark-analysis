# Pure SOFA component scoring functions.
# Source extraction, unit validation, and missing-data handling are separate.

score_respiration <- function(pf_ratio, respiratory_support = FALSE) {
  if (!is.finite(pf_ratio)) return(NA_integer_)
  if (pf_ratio >= 400) return(0L)
  if (pf_ratio < 100 && isTRUE(respiratory_support)) return(4L)
  if (pf_ratio < 200 && isTRUE(respiratory_support)) return(3L)
  if (pf_ratio < 300) return(2L)
  1L
}

score_platelets <- function(x) {
  if (!is.finite(x)) return(NA_integer_)
  if (x >= 150) 0L else if (x >= 100) 1L else if (x >= 50) 2L else if (x >= 20) 3L else 4L
}

score_bilirubin <- function(x) {
  if (!is.finite(x)) return(NA_integer_)
  if (x < 1.2) 0L else if (x < 2.0) 1L else if (x < 6.0) 2L else if (x < 12.0) 3L else 4L
}

score_cardiovascular <- function(map, vaso_drug = NA_character_, dose = NA_real_) {
  if (is.finite(map) && map >= 70 && !isTRUE(is.finite(dose) && dose > 0)) return(0L)
  if (is.finite(dose) && dose > 0 && !is.na(vaso_drug)) {
    d <- tolower(trimws(vaso_drug))
    if (d == "dobutamine") return(2L)
    if (d %in% c("dopamine", "epinephrine", "norepinephrine")) {
      if (d == "dopamine" && dose <= 5) return(2L)
      if (d == "dopamine" && dose <= 15) return(3L)
      if (d %in% c("epinephrine", "norepinephrine") && dose <= 0.1) return(3L)
      return(4L)
    }
  }
  if (is.finite(map) && map < 70) return(1L)
  NA_integer_
}

score_cns <- function(gcs_total) {
  if (!is.finite(gcs_total)) return(NA_integer_)
  if (gcs_total >= 15) 0L else if (gcs_total >= 13) 1L else if (gcs_total >= 10) 2L else if (gcs_total >= 6) 3L else 4L
}

score_renal <- function(creatinine, urine_output_ml_24h = NA_real_) {
  cr <- if (!is.finite(creatinine)) NA_integer_ else if (creatinine < 1.2) 0L else if (creatinine < 2.0) 1L else if (creatinine < 3.5) 2L else if (creatinine < 5.0) 3L else 4L
  uo <- if (!is.finite(urine_output_ml_24h)) NA_integer_ else if (urine_output_ml_24h < 200) 4L else if (urine_output_ml_24h < 500) 3L else NA_integer_
  if (is.na(cr)) uo else if (is.na(uo)) cr else max(cr, uo)
}

score_sofa_total <- function(respiration, coagulation, liver, cardiovascular, cns, renal) {
  x <- c(respiration, coagulation, liver, cardiovascular, cns, renal)
  if (anyNA(x)) return(NA_integer_)
  as.integer(sum(x))
}

