# Session Information

Analisis dilakukan menggunakan R versi 4.6.0 (2026-04-24 ucrt) di platform
x86_64-w64-mingw32/x64 (Windows).

## Package yang Digunakan

| Package     | Versi  | Fungsi                                    |
|-------------|--------|-------------------------------------------|
| haven       | ≥2.5.0 | Membaca file .sav (SPSS)                  |
| dplyr       | ≥1.1.0 | Manipulasi data                           |
| ggplot2     | ≥3.4.0 | Visualisasi grafik                        |
| tidyr       | ≥1.3.0 | Reshape data (pivot_longer)               |
| patchwork   | ≥1.1.0 | Menggabungkan beberapa panel grafik       |
| treemapify  | ≥2.5.6 | Treemap visualization                     |

## Instalasi

```r
install.packages(c("haven", "dplyr", "ggplot2",
                   "tidyr", "patchwork", "treemapify"))
```

## Reproducibility

Seluruh analisis bersifat deterministik kecuali bootstrap CI di script 06
yang menggunakan `set.seed(42)` untuk reprodusibilitas.

## Waktu Komputasi (Perkiraan)

| Script | Waktu |
|--------|-------|
| 01_load_data.R          | ~30 detik (tergantung spesifikasi PC) |
| 02_deprivasi_indicators.R | ~5 detik |
| 03_mpi_construction.R   | ~5 detik |
| 04_decomposition.R      | ~5 detik |
| 05_visualization.R      | ~30 detik |
| 06_statistical_tests.R  | ~5–10 menit (bootstrap B=500) |
| 07_robustness_check.R   | ~2–3 menit |
