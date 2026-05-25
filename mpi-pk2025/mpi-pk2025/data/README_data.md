# Panduan Akses Data PK 2025

## Nama File

```
Blok_PK_Pemutakhiran_PK-25_Probability_PD_BRIN.sav
```

## Spesifikasi Data

| Atribut | Nilai |
|---|---|
| Format | SPSS (.sav) |
| Ukuran | ~500 MB |
| Jumlah baris | 989.610 keluarga |
| Jumlah kolom | 136 variabel |
| Unit analisis | Keluarga (sudah level KK) |
| Tahun | 2025 |
| Sumber | BKKBN |

## Cara Mendapatkan Data

Data PK 2025 bersifat mikro dan memerlukan izin akses resmi dari BKKBN.

1. Kunjungi: https://www.bkkbn.go.id
2. Hubungi Pusat Data dan Informasi (Pusdatin) BKKBN
3. Ajukan permohonan data dengan menyertakan:
   - Proposal penelitian
   - Surat keterangan dari institusi
   - Rencana penggunaan data

## Setelah Mendapatkan Data

Letakkan file di folder berikut:
```
mpi-pk2025/
└── data/
    └── raw/
        └── Blok_PK_Pemutakhiran_PK-25_Probability_PD_BRIN.sav
```

Kemudian jalankan:
```r
source("R/00_master.R")
```

## Catatan Penting

- File `.sav` **TIDAK** boleh diunggah ke GitHub (sudah dikecualikan di `.gitignore`)
- Data hanya boleh digunakan sesuai ketentuan yang ditetapkan BKKBN
- Hapus file data setelah penelitian selesai jika diminta BKKBN
