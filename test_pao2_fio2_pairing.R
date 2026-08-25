source(file.path("R", "pao2_fio2_pairing.R"))
p <- data.frame(offset_min = c(100, 500), value = c(80, 60))
f <- data.frame(offset_min = c(50, 300, 450, 700), value = c(50, 40, 60, 100))
x <- pair_pao2_fio2(p, f)
stopifnot(nrow(x) == 2L, x$fio2_offset_min[1] == 50, x$fio2_offset_min[2] == 450)
stopifnot(!any(x$fio2_offset_min > x$pao2_offset_min))
stopifnot(abs(x$pf_ratio[1] - 160) < 1e-8)
cat("PaO2/FiO2 pairing tests passed.\n")

