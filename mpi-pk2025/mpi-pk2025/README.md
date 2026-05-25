# Profil Kemiskinan Multidimensi Keluarga Indonesia
## Analisis Data Pendataan Keluarga 2025 (PK 2025)

[![R](https://img.shields.io/badge/R-4.6.0-blue)](https://www.r-project.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Method: Alkire-Foster](https://img.shields.io/badge/Method-Alkire--Foster-green)](https://ophi.org.uk)

---

## Deskripsi

Repositori ini berisi seluruh kode R, output, dan dokumentasi untuk studi:

> **"Profil Kemiskinan Multidimensi Keluarga Indonesia: Analisis Data Pendataan Keluarga 2025"**

Studi ini mengonstruksi **Multidimensional Poverty Index (MPI)** menggunakan kerangka
Alkire-Foster (AF) dual-cutoff berbasis data **Pendataan Keluarga 2025 (PK 2025)** BKKBN,
mencakup 989.610 keluarga di seluruh Indonesia.

---

## Temuan Utama

| Wilayah | H (%) | A (%) | MPI |
|---|---|---|---|
| **Nasional** | 26,1 | 41,1 | 0,1071 |
| Perkotaan | 19,1 | 39,5 | 0,0756 |
| Perdesaan | 37,1 | 42,3 | 0,1570 |

- MPI perdesaan **2,08x** lebih tinggi dari perkotaan
- Pendidikan KK (35,5%) dan JKN (26,1%) = **61,6%** dari total MPI
- Perbedaan urban-rural signifikan (Z = 142,47, p < 0,001)

---

## Struktur Repositori

```
mpi-pk2025/
├── README.md                    # Dokumentasi utama (file ini)
├── LICENSE                      # MIT License
├── .gitignore                   # File yang dikecualikan dari Git
├── SESSION_INFO.md              # Versi R dan package yang digunakan
│
├── R/                           # Script analisis (jalankan berurutan)
│   ├── 00_master.R              # Master script: jalankan semua sekaligus
│   ├── 01_load_data.R           # Load dan verifikasi data PK 2025
│   ├── 02_deprivasi_indicators.R # Konstruksi 8 indikator deprivasi
│   ├── 03_mpi_construction.R    # Hitung H, A, MPI (Alkire-Foster)
│   ├── 04_decomposition.R       # Dekomposisi wilayah & indikator
│   ├── 05_visualization.R       # 5 grafik untuk paper
│   ├── 06_statistical_tests.R   # CI, z-test, bootstrap
│   └── 07_robustness_check.R    # Sensitivitas cutoff k
│
├── output/
│   ├── tables/                  # Tabel hasil dalam format CSV
│   │   ├── tabel1_mpi_wilayah.csv
│   │   ├── tabel2_kontribusi_indikator.csv
│   │   ├── tabel3_deprivasi_Hj.csv
│   │   ├── tabelA1_confidence_interval.csv
│   │   ├── tabelA2_ztest.csv
│   │   └── tabelA3_robustness.csv
│   └── figures/                 # Grafik dalam format PNG (300 dpi)
│       ├── fig1_kontribusi_MPI.png
│       ├── fig2_HAM_wilayah.png
│       ├── fig3_deprivasi_Hj.png
│       ├── fig4_treemap_MPI.png
│       └── fig5_robustness.png
│
├── data/
│   └── README_data.md           # Panduan akses data PK 2025
│
└── docs/
    ├── codebook.md              # Kamus variabel PK 2025 yang digunakan
    └── mpi_framework.md         # Dokumentasi kerangka MPI
```

---

## Data

Data yang digunakan adalah:
```
Blok_PK_Pemutakhiran_PK-25_Probability_PD_BRIN.sav
```

**Data TIDAK disertakan** dalam repositori ini karena bersifat mikro dan memerlukan
izin akses dari BKKBN. Untuk mendapatkan data:

1. Hubungi BKKBN melalui: https://www.bkkbn.go.id
2. Ajukan permohonan data melalui mekanisme resmi
3. Letakkan file `.sav` di folder `data/raw/` setelah mendapat izin

Lihat `data/README_data.md` untuk detail lebih lanjut.

---

## Cara Menjalankan

### Prasyarat

```r
# Install packages yang diperlukan
install.packages(c("haven", "dplyr", "ggplot2", "tidyr",
                   "patchwork", "treemapify"))
```

### Jalankan Analisis

**Opsi 1 — Jalankan semua sekaligus:**
```r
source("R/00_master.R")
```

**Opsi 2 — Jalankan tahap demi tahap:**
```r
source("R/01_load_data.R")
source("R/02_deprivasi_indicators.R")
source("R/03_mpi_construction.R")
source("R/04_decomposition.R")
source("R/05_visualization.R")
source("R/06_statistical_tests.R")
source("R/07_robustness_check.R")
```

### Output

Setelah menjalankan semua script, folder `output/` akan berisi:
- 6 file CSV (tabel hasil)
- 5 file PNG (grafik, 300 dpi)

---

## Kerangka MPI

| Dimensi | Indikator | Variabel PK 2025 | Bobot |
|---|---|---|---|
| **Kesehatan** | Jaminan Kesehatan | `jns_asuransi` | 1/6 |
| | Ketahanan Pangan | `pk10` | 1/6 |
| **Pendidikan** | Pendidikan KK | `jenis_pendidikan` | 1/6 |
| | Ketahanan Ekonomi | `pk13` | 1/6 |
| **Standar Hidup** | Sumber Air Minum | `PK21_1` | 1/12 |
| | Sanitasi | `pk22` | 1/12 |
| | Kondisi Perumahan | `pk17_2`, `pk18_2`, `pk19_2` | 1/12 |
| | Kepemilikan Aset | `pk14` | 1/12 |

**Poverty cutoff:** k = 1/3 (standar Global MPI UNDP-OPHI)

---

## Referensi Metodologi

- Alkire, S., & Foster, J. (2011). Counting and multidimensional poverty measurement.
  *Journal of Public Economics*, 95(7-8), 476-487.
  https://doi.org/10.1016/j.jpubeco.2010.11.006

- Alkire, S., & Santos, M. E. (2014). Measuring acute poverty in the developing world.
  *World Development*, 59, 251-274.
  https://doi.org/10.1016/j.worlddev.2014.01.026

- UNDP & OPHI (2023). *2023 Global Multidimensional Poverty Index*.
  https://hdr.undp.org/content/2023-global-multidimensional-poverty-index-mpi

---

## Kutipan

Jika menggunakan kode ini dalam publikasi, harap sitasi:

```
[Nama Penulis] (2025). Profil Kemiskinan Multidimensi Keluarga Indonesia:
Analisis Data Pendataan Keluarga 2025. [Nama Jurnal/Institusi].
GitHub: https://github.com/[username]/mpi-pk2025
```

---

## Lisensi

Kode dalam repositori ini dilisensikan di bawah [MIT License](LICENSE).
Data PK 2025 adalah milik BKKBN dan tunduk pada ketentuan penggunaan BKKBN.

---

## Kontak

[Nama Penulis] — [email]  
[Institusi/Afiliasi]
