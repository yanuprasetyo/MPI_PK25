# =============================================================================
# 04_decomposition.R
# Dekomposisi MPI: kontribusi indikator & deprivasi mentah per wilayah
# =============================================================================
# Prasyarat: jalankan 01, 02, 03 terlebih dahulu
# =============================================================================

library(dplyr)

cat("--- [04] Dekomposisi MPI ---\n")

w_all <- df$Wfinal_kel
w_urb <- df_urb$Wfinal_kel
w_rur <- df_rur$Wfinal_kel

# =============================================================================
# FUNGSI DEKOMPOSISI
# Kontribusi indikator j = (bobot_j * H_j_censored) / MPI
# H_j_censored = proporsi KK yang MISKIN MPI DAN deprivasi pada j
# =============================================================================
hitung_kontribusi <- function(data, w, mpi_ref) {
  sapply(ind_vars, function(v) {
    h_cens <- weighted.mean(data[[v]] * data$miskin_mpi, w)
    bobot[[v]] * h_cens / mpi_ref * 100
  })
}

hitung_Hj <- function(data, w) {
  sapply(ind_vars, function(v) weighted.mean(data[[v]], w) * 100)
}

# =============================================================================
# KONTRIBUSI INDIKATOR
# =============================================================================
kontr_nas <- hitung_kontribusi(df,     w_all, MPI_w)
kontr_urb <- hitung_kontribusi(df_urb, w_urb, mpi_urb$MPI)
kontr_rur <- hitung_kontribusi(df_rur, w_rur, mpi_rur$MPI)

# =============================================================================
# HEADCOUNT RATIO MENTAH (H_j)
# =============================================================================
Hj_nas <- hitung_Hj(df,     w_all)
Hj_urb <- hitung_Hj(df_urb, w_urb)
Hj_rur <- hitung_Hj(df_rur, w_rur)

# =============================================================================
# TAMPILKAN HASIL
# =============================================================================
cat("\nKontribusi Indikator terhadap MPI (%):\n")
cat(sprintf("  %-22s  %9s  %9s  %9s\n", "Indikator", "Nasional", "Perkotaan", "Perdesaan"))
cat("  ", strrep("-", 55), "\n")
for (v in ind_vars) {
  cat(sprintf("  %-22s  %8.2f%%  %8.2f%%  %8.2f%%\n",
              ind_label[v], kontr_nas[v], kontr_urb[v], kontr_rur[v]))
}
cat(sprintf("  %-22s  %8.2f%%  %8.2f%%  %8.2f%%\n",
            "TOTAL", sum(kontr_nas), sum(kontr_urb), sum(kontr_rur)))

cat("\nTingkat Deprivasi Mentah H_j (%):\n")
cat(sprintf("  %-22s  %9s  %9s  %9s  %9s\n",
            "Indikator", "Nasional", "Perkotaan", "Perdesaan", "Gap (R-U)"))
cat("  ", strrep("-", 65), "\n")
for (v in ind_vars) {
  cat(sprintf("  %-22s  %8.2f%%  %8.2f%%  %8.2f%%  %+8.2f pp\n",
              ind_label[v], Hj_nas[v], Hj_urb[v], Hj_rur[v],
              Hj_rur[v] - Hj_urb[v]))
}

# =============================================================================
# SIMPAN TABEL
# =============================================================================
tabel2 <- data.frame(
  indikator       = ind_vars,
  label           = ind_label[ind_vars],
  bobot           = bobot[ind_vars],
  kontr_nasional  = kontr_nas[ind_vars],
  kontr_perkotaan = kontr_urb[ind_vars],
  kontr_perdesaan = kontr_rur[ind_vars]
)

tabel3 <- data.frame(
  indikator    = ind_vars,
  label        = ind_label[ind_vars],
  Hj_nasional  = Hj_nas[ind_vars],
  Hj_perkotaan = Hj_urb[ind_vars],
  Hj_perdesaan = Hj_rur[ind_vars],
  gap_rur_urb  = Hj_rur[ind_vars] - Hj_urb[ind_vars]
)

write.csv(tabel2, "output/tables/tabel2_kontribusi_indikator.csv", row.names = FALSE)
write.csv(tabel3, "output/tables/tabel3_deprivasi_Hj.csv",         row.names = FALSE)
cat("\nTabel tersimpan: output/tables/tabel2_kontribusi_indikator.csv\n")
cat("Tabel tersimpan: output/tables/tabel3_deprivasi_Hj.csv\n")
