# =============================================================================
# 00_master.R
# Profil Kemiskinan Multidimensi Keluarga Indonesia — PK 2025
# Master script: jalankan semua tahap secara berurutan
# =============================================================================
# Penggunaan:
#   source("R/00_master.R")
# =============================================================================

cat("========================================================\n")
cat("  MPI PK 2025 — Master Script\n")
cat("  Mulai:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
cat("========================================================\n\n")

# Pastikan working directory benar
# setwd("path/ke/mpi-pk2025")

# Cek package yang diperlukan
required_packages <- c("haven", "dplyr", "ggplot2",
                       "tidyr", "patchwork", "treemapify")

missing <- required_packages[!required_packages %in% installed.packages()[,"Package"]]
if (length(missing) > 0) {
  cat("Installing missing packages:", paste(missing, collapse=", "), "\n")
  install.packages(missing)
}

# Jalankan semua tahap
scripts <- c(
  "R/01_load_data.R",
  "R/02_deprivasi_indicators.R",
  "R/03_mpi_construction.R",
  "R/04_decomposition.R",
  "R/05_visualization.R",
  "R/06_statistical_tests.R",
  "R/07_robustness_check.R"
)

for (s in scripts) {
  cat("\n>>> Menjalankan:", s, "\n")
  source(s)
  cat("<<< Selesai:", s, "\n")
}

cat("\n========================================================\n")
cat("  Semua tahap selesai!\n")
cat("  Selesai:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
cat("  Output tersimpan di: output/tables/ dan output/figures/\n")
cat("========================================================\n")
