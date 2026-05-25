# =============================================================================
# 03_mpi_construction.R
# Konstruksi MPI: weighted deprivation score, H, A, MPI
# Metode: Alkire-Foster dual-cutoff (k = 1/3)
# =============================================================================
# Prasyarat: jalankan 01 dan 02 terlebih dahulu
# =============================================================================

library(dplyr)

cat("--- [03] Konstruksi MPI (Alkire-Foster, k=1/3) ---\n")

# =============================================================================
# BOBOT INDIKATOR
# Dimensi masing-masing 1/3:
#   Kesehatan   : d_jkn (1/6) + d_pangan (1/6)
#   Pendidikan  : d_pendidikan (1/6) + d_ekonomi (1/6)
#   Standar Hidup: d_air + d_sanitasi + d_perumahan + d_aset (masing2 1/12)
# =============================================================================
bobot <- c(
  d_jkn        = 1/6,
  d_pangan     = 1/6,
  d_pendidikan = 1/6,
  d_ekonomi    = 1/6,
  d_air        = 1/12,
  d_sanitasi   = 1/12,
  d_perumahan  = 1/12,
  d_aset       = 1/12
)

K <- 1/3   # poverty cutoff

# =============================================================================
# HITUNG SKOR DEPRIVASI (c_score) DAN STATUS MISKIN
# =============================================================================
df <- df |>
  mutate(
    c_score    = (d_jkn + d_pangan)      * (1/6) +
                 (d_pendidikan + d_ekonomi) * (1/6) +
                 (d_air + d_sanitasi + d_perumahan + d_aset) * (1/12),
    miskin_mpi = as.integer(c_score >= K)
  )

df_urb <- df |> filter(as.numeric(klasifikasi_desa) == 1)
df_rur <- df |> filter(as.numeric(klasifikasi_desa) == 2)

# =============================================================================
# HITUNG H, A, MPI — BERBOBOT
# =============================================================================
hitung_mpi <- function(data, w_col = "Wfinal_kel") {
  w   <- data[[w_col]]
  H   <- weighted.mean(data$miskin_mpi, w)
  A   <- weighted.mean(data$c_score[data$miskin_mpi == 1],
                       w[data$miskin_mpi == 1])
  MPI <- H * A
  list(H = H, A = A, MPI = MPI,
       n = nrow(data),
       n_miskin = sum(data$miskin_mpi))
}

mpi_nas <- hitung_mpi(df)
mpi_urb <- hitung_mpi(df_urb)
mpi_rur <- hitung_mpi(df_rur)

# Simpan ke variabel global untuk digunakan script lain
H_w   <- mpi_nas$H
A_w   <- mpi_nas$A
MPI_w <- mpi_nas$MPI

# =============================================================================
# TAMPILKAN HASIL
# =============================================================================
cat("\nHasil MPI (berbobot, k = 1/3):\n")
cat(sprintf("  %-12s  %8s  %8s  %8s  %10s\n",
            "Wilayah", "N KK", "H (%)", "A (%)", "MPI"))
cat("  ", strrep("-", 55), "\n")
for (nm in c("Nasional", "Perkotaan", "Perdesaan")) {
  m <- list(Nasional=mpi_nas, Perkotaan=mpi_urb, Perdesaan=mpi_rur)[[nm]]
  cat(sprintf("  %-12s  %8s  %7.2f%%  %7.2f%%  %10.4f\n",
              nm,
              format(m$n, big.mark=","),
              m$H * 100, m$A * 100, m$MPI))
}

cat(sprintf("\n  Distribusi c_score: min=%.4f, mean=%.4f, max=%.4f\n",
            min(df$c_score),
            weighted.mean(df$c_score, df$Wfinal_kel),
            max(df$c_score)))

# =============================================================================
# SIMPAN TABEL 1
# =============================================================================
tabel1 <- data.frame(
  wilayah  = c("Nasional", "Perkotaan", "Perdesaan"),
  n_kk     = c(mpi_nas$n, mpi_urb$n, mpi_rur$n),
  n_miskin = c(mpi_nas$n_miskin, mpi_urb$n_miskin, mpi_rur$n_miskin),
  H_pct    = c(mpi_nas$H, mpi_urb$H, mpi_rur$H) * 100,
  A_pct    = c(mpi_nas$A, mpi_urb$A, mpi_rur$A) * 100,
  MPI      = c(mpi_nas$MPI, mpi_urb$MPI, mpi_rur$MPI)
)

dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
write.csv(tabel1, "output/tables/tabel1_mpi_wilayah.csv", row.names = FALSE)
cat("\nTabel tersimpan: output/tables/tabel1_mpi_wilayah.csv\n")
cat("Objek tersedia: H_w, A_w, MPI_w, mpi_nas, mpi_urb, mpi_rur\n")
