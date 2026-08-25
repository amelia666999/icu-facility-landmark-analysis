# Pairing logic only. Inputs must already be restricted to valid units,
# ICU-relative offsets, and a single patient stay.

pair_pao2_fio2 <- function(pao2, fio2, max_back_minutes = 240) {
  stopifnot(all(c("offset_min", "value") %in% names(pao2)),
            all(c("offset_min", "value") %in% names(fio2)))
  pao2 <- pao2[is.finite(pao2$offset_min) & is.finite(pao2$value), , drop = FALSE]
  fio2 <- fio2[is.finite(fio2$offset_min) & is.finite(fio2$value), , drop = FALSE]
  if (!nrow(pao2) || !nrow(fio2)) return(data.frame())
  out <- lapply(seq_len(nrow(pao2)), function(i) {
    p <- pao2[i, ]
    cand <- fio2[fio2$offset_min <= p$offset_min &
                   fio2$offset_min >= p$offset_min - max_back_minutes, , drop = FALSE]
    if (!nrow(cand)) return(NULL)
    cand <- cand[order(cand$offset_min, decreasing = TRUE), , drop = FALSE]
    f <- cand[1, ]
    data.frame(pao2_offset_min = p$offset_min, pao2 = p$value,
               fio2_offset_min = f$offset_min, fio2_percent = f$value,
               pf_ratio = 100 * p$value / f$value)
  })
  do.call(rbind, out)
}

