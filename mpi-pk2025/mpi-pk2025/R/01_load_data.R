# =============================================================================
# 01_load_data.R
# Load data PK 2025 dan verifikasi variabel MPI
# =============================================================================

library(haven)
library(dplyr)

cat("--- [01] Load dan Verifikasi Data ---\n")

# =============================================================================
# SESUAIKAN PATH INI dengan lokasi file .sav di komputer Anda
# =============================================================================
DATA_PATH <- "data/raw/Blok_PK_Pemutakhiran_PK-25_Probability_PD_BRIN.sav"

if (!file.exists(DATA_PATH)) {
  stop(paste(
    "File data tidak ditemukan di:", DATA_PATH,
    "\nSilakan letakkan file .sav di folder data/raw/",
    "\nLihat data/README_data.md untuk panduan akses data."
  ))
}

# Load data
cat("Membaca data PK 2025...\n")
df_raw <- read_sav(DATA_PATH)
cat(sprintf("Data berhasil dimuat: %s baris, %s kolom\n",
            format(nrow(df_raw), big.mark=","),
            ncol(df_raw)))

# Assign ke objek kerja
df <- df_raw

# =============================================================================
# CEK VARIABEL MPI
# =============================================================================
mpi_vars <- c("jns_asuransi", "pk10", "jenis_pendidikan", "pk13",
              "PK21_1", "pk22", "pk17_2", "pk18_2", "pk19_2",
              "pk14", "klasifikasi_desa", "Wfinal_kel")

cat("\nVerifikasi variabel MPI:\n")
all_ok <- TRUE
for (v in mpi_vars) {
  ada   <- v %in% names(df)
  n_miss <- if (ada) sum(is.na(df[[v]])) else NA
  status <- if (!ada) "TIDAK ADA" else if (n_miss > 0) paste("MISSING:", n_miss) else "OK"
  cat(sprintf("  %-22s %s\n", v, status))
  if (!ada || (!is.na(n_miss) && n_miss > 0)) all_ok <- FALSE
}

if (!all_ok) stop("Ada variabel bermasalah. Periksa data sebelum melanjutkan.")
cat("\nSemua variabel OK. Siap untuk analisis.\n")

# =============================================================================
# CEK STRUKTUR DATA
# =============================================================================
cat("\nStruktur data:\n")
cat(sprintf("  Total KK              : %s\n", format(nrow(df), big.mark=",")))
cat(sprintf("  KK unik (no_kk)       : %s\n", format(n_distinct(df$no_kk), big.mark=",")))
cat(sprintf("  Semua baris = KK      : %s\n", all(df$sts_hubungan == 1)))

# Distribusi wilayah
urb <- sum(as.numeric(df$klasifikasi_desa) == 1)
rur <- sum(as.numeric(df$klasifikasi_desa) == 2)
cat(sprintf("  Perkotaan             : %s (%.1f%%)\n", format(urb, big.mark=","), urb/nrow(df)*100))
cat(sprintf("  Perdesaan             : %s (%.1f%%)\n", format(rur, big.mark=","), rur/nrow(df)*100))
cat(sprintf("  Bobot (Wfinal_kel)    : %.2f — %.2f\n", min(df$Wfinal_kel), max(df$Wfinal_kel)))

# Subset wilayah (digunakan di script selanjutnya)
df_urb <- df |> filter(as.numeric(klasifikasi_desa) == 1)
df_rur <- df |> filter(as.numeric(klasifikasi_desa) == 2)

cat("\nObjek tersedia: df, df_urb, df_rur\n")
