# Kamus Variabel (Codebook) — PK 2025

Dokumen ini mendeskripsikan variabel PK 2025 yang digunakan dalam konstruksi MPI.
Sumber: Blok Pemutakhiran PK-25 Probability_PD_BRIN (BKKBN, 2025).

---

## Variabel Identifikasi

| Variabel | Label | Keterangan |
|---|---|---|
| `no_kk` | Kode Keluarga Indonesia | ID unik per keluarga |
| `klasifikasi_desa` | Klasifikasi desa/kelurahan | 1=Perkotaan, 2=Perdesaan |
| `kode_provinsi` | Kode provinsi | 2 digit BPS |
| `kode_kabupaten` | Kode kabupaten/kota | 4 digit BPS |

## Variabel Bobot

| Variabel | Label | Keterangan |
|---|---|---|
| `Wfinal_kel` | Bobot keluarga | Bobot final untuk estimasi populasi (min=3,39; max=1.416,50) |

---

## Variabel Indikator MPI

### Dimensi Kesehatan

#### jns_asuransi — Kepesertaan JKN/Asuransi Kesehatan

| Nilai | Label |
|---|---|
| 1 | BPJS-PBI / Jamkesmas / Jamkesda |
| 2 | BPJS Non-PBI |
| 3 | Asuransi swasta |
| 4 | Tidak memiliki |

**Cutoff deprivasi:** nilai = 4
**Kode indikator:** `d_jkn`

---

#### pk10 — Frekuensi Makan

| Nilai | Label |
|---|---|
| 1 | Ya (makan ≥2x sehari) |
| 2 | Tidak |

**Cutoff deprivasi:** nilai = 2
**Kode indikator:** `d_pangan`

---

### Dimensi Pendidikan

#### jenis_pendidikan — Tingkat Pendidikan Kepala Keluarga

| Nilai | Label | Deprivasi? |
|---|---|---|
| 1 | Tidak/Belum Sekolah | Ya |
| 2 | Tidak Tamat SD/sederajat | Ya |
| 3 | Masih SD/sederajat | Tidak* |
| 4 | Tamat SD/sederajat | Ya |
| 5 | Tidak Tamat SMP/sederajat | Ya |
| 6 | Masih SMP/sederajat | Tidak* |
| 7 | Tamat SMP/sederajat | Tidak |
| 8 | Tidak Tamat SMA/sederajat | Tidak |
| 9 | Masih SMA/sederajat | Tidak |
| 10 | Tamat SMA/sederajat | Tidak |
| 11 | Masih PT/Akademi | Tidak |
| 12 | Tamat PT/Akademi | Tidak |
| 13 | PAUD | Tidak* |

*Kategori "Masih sekolah" dan "PAUD" tidak tergolong deprivasi karena bersifat sementara.

**Cutoff deprivasi:** nilai ∈ {1, 2, 4, 5}
**Kode indikator:** `d_pendidikan`

---

#### pk13 — Sumber Penghasilan dan Kecukupan

| Nilai | Label |
|---|---|
| 1 | Ya, dan cukup memenuhi kebutuhan pokok |
| 2 | Ya, namun tidak cukup memenuhi |
| 3 | Tidak memiliki sumber penghasilan |

**Cutoff deprivasi:** nilai = 3
**Kode indikator:** `d_ekonomi`

---

### Dimensi Standar Hidup

#### PK21_1 — Sumber Air Minum Utama

| Nilai | Label | Layak? |
|---|---|---|
| 1 | Air kemasan bermerek | Ya |
| 2 | Air isi ulang | Ya |
| 3 | Leding/PAM | Ya |
| 4 | Sumur bor/pompa | Ya |
| 5 | Sumur terlindung | Ya |
| 6 | Sumur tak terlindung | **Tidak** |
| 7 | Mata air terlindung | Ya |
| 8 | Mata air tak terlindung | **Tidak** |
| 9 | Air permukaan (sungai/danau/dll) | **Tidak** |
| 10 | Kran umum/hidran | Ya |
| 11 | Penampungan Air Hujan (PAH) | **Tidak** |
| 12 | Lainnya | **Tidak** |

**Cutoff deprivasi:** nilai ∈ {6, 8, 9, 11, 12}
**Kode indikator:** `d_air`

---

#### pk22 — Fasilitas Tempat Buang Air Besar

| Nilai | Label | Layak? |
|---|---|---|
| 1 | Milik sendiri, leher angsa, septik/IPAL, disedot berkala | Ya |
| 2 | Milik sendiri, leher angsa, septik/IPAL | Ya |
| 3 | MCK komunal, leher angsa, septik/IPAL | Ya |
| 4 | Lainnya | **Tidak** |
| 5 | Tidak ada | **Tidak** |

**Cutoff deprivasi:** nilai ∈ {4, 5}
**Kode indikator:** `d_sanitasi`

---

#### pk17_2, pk18_2, pk19_2 — Kondisi Komponen Bangunan

Masing-masing variabel (atap, dinding, lantai):

| Nilai | Label |
|---|---|
| 1 | Baik |
| 2 | Rusak ringan |
| 3 | Rusak berat |

**Cutoff deprivasi:** pk17_2=3 ATAU pk18_2=3 ATAU pk19_2=3
**Kode indikator:** `d_perumahan`

---

#### pk14 — Kepemilikan Aset

| Nilai | Label |
|---|---|
| 1 | Ya (memiliki minimal 1 jenis aset) |
| 2 | Tidak |

Jenis aset yang dicakup: tabungan, AC, TV layar datar, kulkas, komputer/laptop,
sepeda motor, mobil, kapal/perahu, emas (≥10 gram), hewan ternak, lahan,
rumah di tempat lain.

**Cutoff deprivasi:** nilai = 2
**Kode indikator:** `d_aset`

---

## Variabel yang Dikonstruksi

| Variabel | Tipe | Keterangan |
|---|---|---|
| `d_jkn` | Binary (0/1) | 1 = deprivasi jaminan kesehatan |
| `d_pangan` | Binary (0/1) | 1 = deprivasi ketahanan pangan |
| `d_pendidikan` | Binary (0/1) | 1 = deprivasi pendidikan KK |
| `d_ekonomi` | Binary (0/1) | 1 = deprivasi ketahanan ekonomi |
| `d_air` | Binary (0/1) | 1 = deprivasi sumber air minum |
| `d_sanitasi` | Binary (0/1) | 1 = deprivasi sanitasi |
| `d_perumahan` | Binary (0/1) | 1 = deprivasi kondisi perumahan |
| `d_aset` | Binary (0/1) | 1 = deprivasi kepemilikan aset |
| `c_score` | Kontinu [0,1] | Skor deprivasi berbobot (Alkire-Foster) |
| `miskin_mpi` | Binary (0/1) | 1 = miskin multidimensi (c_score ≥ 1/3) |
