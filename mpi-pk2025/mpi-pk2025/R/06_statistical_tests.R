# =============================================================================
# 06_statistical_tests.R
# Uji statistik: CI untuk H dan MPI, two-proportion z-test
# =============================================================================
# Prasyarat: jalankan 01–04 terlebih dahulu
# =============================================================================

cat("--- [06] Uji Statistik ---\n")

w_all <- df$Wfinal_kel
w_urb <- df_urb$Wfinal_kel
w_rur <- df_rur$Wfinal_kel

# =============================================================================
# FUNGSI: Weighted proportion dengan CI (metode Wald + Kish effective n)
# Referensi: Kish, L. (1965). Survey Sampling. Wiley.
# =============================================================================
wprop_ci <- function(x, w, conf = 0.95) {
  p     <- weighted.mean(x, w)
  n_eff <- sum(w)^2 / sum(w^2)          # effective sample size (Kish 1965)
  se    <- sqrt(p * (1 - p) / n_eff)
  z     <- qnorm(1 - (1 - conf) / 2)
  list(est=p, lower=p - z*se, upper=p + z*se, se=se, n_eff=n_eff)
}

# =============================================================================
# FUNGSI: Weighted variance (manual, tanpa package eksternal)
# =============================================================================
wtd_var <- function(x, w) {
  w  <- w / sum(w)
  mu <- sum(w * x)
  sum(w * (x - mu)^2)
}

# =============================================================================
# 1. CONFIDENCE INTERVAL UNTUK H
# =============================================================================
cat("\nConfidence Interval 95% untuk H (Incidence):\n")

ci_nas <- wprop_ci(df$miskin_mpi,     w_all)
ci_urb <- wprop_ci(df_urb$miskin_mpi, w_urb)
ci_rur <- wprop_ci(df_rur$miskin_mpi, w_rur)

for (nm in c("Nasional","Perkotaan","Perdesaan")) {
  ci <- list(Nasional=ci_nas, Perkotaan=ci_urb, Perdesaan=ci_rur)[[nm]]
  cat(sprintf("  %-12s  H = %.4f (%.2f%%)  CI95%% [%.4f, %.4f]\n",
              nm, ci$est, ci$est*100, ci$lower, ci$upper))
}

# =============================================================================
# 2. TWO-PROPORTION Z-TEST: H perkotaan vs perdesaan
# H0: H_perkotaan = H_perdesaan
# H1: H_perdesaan > H_perkotaan (one-sided) / != (two-sided, dilaporkan)
# =============================================================================
cat("\nTwo-Proportion Z-Test (H perkotaan vs perdesaan):\n")

diff       <- ci_rur$est - ci_urb$est
se_diff    <- sqrt(ci_urb$se^2 + ci_rur$se^2)
z_stat     <- diff / se_diff
p_value    <- 2 * pnorm(-abs(z_stat))      # two-sided
ci_diff_lo <- diff - 1.96 * se_diff
ci_diff_hi <- diff + 1.96 * se_diff

cat(sprintf("  Selisih H (Rur - Urb) : %.4f (%.2f pp)\n", diff, diff*100))
cat(sprintf("  CI 95%% selisih        : [%.4f, %.4f]\n", ci_diff_lo, ci_diff_hi))
cat(sprintf("  Z-statistik           : %.4f\n", z_stat))
cat(sprintf("  P-value (two-sided)   : %.2e\n", p_value))
cat(sprintf("  Kesimpulan            : %s\n",
            ifelse(p_value < 0.001, "Signifikan *** (p < 0,001)",
            ifelse(p_value < 0.01,  "Signifikan ** (p < 0,01)",
            ifelse(p_value < 0.05,  "Signifikan * (p < 0,05)",
                                    "Tidak signifikan")))))

# =============================================================================
# 3. BOOTSTRAP CI UNTUK MPI (non-parametrik, B=500)
# =============================================================================
cat("\nBootstrap CI 95% untuk MPI (B=500, seed=42)...\n")

set.seed(42)
B <- 500

boot_mpi <- function(data_sub) {
  idx <- sample(nrow(data_sub), replace=TRUE)
  d   <- data_sub[idx, ]
  w   <- d$Wfinal_kel
  H   <- weighted.mean(d$miskin_mpi, w)
  A   <- weighted.mean(d$c_score[d$miskin_mpi==1], w[d$miskin_mpi==1])
  H * A
}

mpi_boot_nas <- replicate(B, boot_mpi(df))
mpi_boot_urb <- replicate(B, boot_mpi(df_urb))
mpi_boot_rur <- replicate(B, boot_mpi(df_rur))

ci_mpi_nas <- quantile(mpi_boot_nas, c(0.025, 0.975))
ci_mpi_urb <- quantile(mpi_boot_urb, c(0.025, 0.975))
ci_mpi_rur <- quantile(mpi_boot_rur, c(0.025, 0.975))

cat("\nCI Bootstrap 95% untuk MPI:\n")
for (nm in c("Nasional","Perkotaan","Perdesaan")) {
  mpi_val <- list(Nasional=MPI_w, Perkotaan=mpi_urb$MPI, Perdesaan=mpi_rur$MPI)[[nm]]
  ci      <- list(Nasional=ci_mpi_nas, Perkotaan=ci_mpi_urb, Perdesaan=ci_mpi_rur)[[nm]]
  cat(sprintf("  %-12s  MPI = %.4f  CI95%% [%.4f, %.4f]\n",
              nm, mpi_val, ci[1], ci[2]))
}

# =============================================================================
# SIMPAN HASIL
# =============================================================================
tabelA1 <- data.frame(
  wilayah    = c("Nasional","Perkotaan","Perdesaan"),
  H          = c(ci_nas$est, ci_urb$est, ci_rur$est) * 100,
  H_CI_lower = c(ci_nas$lower, ci_urb$lower, ci_rur$lower) * 100,
  H_CI_upper = c(ci_nas$upper, ci_urb$upper, ci_rur$upper) * 100,
  MPI        = c(MPI_w, mpi_urb$MPI, mpi_rur$MPI),
  MPI_boot_lower = c(ci_mpi_nas[1], ci_mpi_urb[1], ci_mpi_rur[1]),
  MPI_boot_upper = c(ci_mpi_nas[2], ci_mpi_urb[2], ci_mpi_rur[2])
)

tabelA2 <- data.frame(
  statistik = c("H_Perkotaan","H_Perdesaan","Selisih (Rur-Urb)",
                "CI95_lower","CI95_upper","Z_stat","P_value"),
  nilai     = c(ci_urb$est*100, ci_rur$est*100, diff*100,
                ci_diff_lo*100, ci_diff_hi*100, z_stat, p_value)
)

write.csv(tabelA1, "output/tables/tabelA1_confidence_interval.csv", row.names=FALSE)
write.csv(tabelA2, "output/tables/tabelA2_ztest.csv",               row.names=FALSE)

cat("\nTabel tersimpan: output/tables/tabelA1_confidence_interval.csv\n")
cat("Tabel tersimpan: output/tables/tabelA2_ztest.csv\n")
