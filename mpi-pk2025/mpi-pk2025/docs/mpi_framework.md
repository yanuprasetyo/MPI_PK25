# Kerangka MPI — Dokumentasi Metodologi

## 1. Metode Alkire-Foster (AF)

Studi ini menggunakan metode dual-cutoff Alkire dan Foster (2011) untuk mengonstruksi MPI.
Metode ini dipilih karena: (1) menjadi standar pengukuran kemiskinan multidimensi
internasional (Global MPI UNDP-OPHI); (2) bersifat aditif sehingga dapat didekomposisi;
dan (3) memenuhi serangkaian aksioma kemiskinan yang diinginkan.

## 2. Langkah Konstruksi

### Langkah 1: Definisi Deprivasi (First Cutoff — z_j)

Untuk setiap indikator j, ditetapkan cutoff z_j. Keluarga i dinyatakan deprivasi
pada indikator j jika y_ij < z_j:

```
g_ij = 1  jika y_ij < z_j  (deprivasi)
g_ij = 0  jika y_ij >= z_j (tidak deprivasi)
```

### Langkah 2: Skor Deprivasi Berbobot (c_score)

Skor deprivasi berbobot dihitung sebagai:

```
c_i = Σ_j (w_j × g_ij)
```

di mana w_j adalah bobot indikator j (Σ w_j = 1).

Dalam studi ini:
- w_j = 1/6 untuk indikator dalam dimensi kesehatan dan pendidikan
- w_j = 1/12 untuk indikator dalam dimensi standar hidup

### Langkah 3: Identifikasi Kemiskinan (Second Cutoff — k)

Keluarga i diklasifikasikan sebagai miskin multidimensi jika:

```
ρ_k(y_i; z) = 1  jika c_i >= k
ρ_k(y_i; z) = 0  jika c_i < k
```

Studi ini menggunakan k = 1/3 (33,3%).

### Langkah 4: Censored Deprivation Score

```
c_i(k) = c_i × ρ_k(y_i; z)
```

### Langkah 5: Agregasi MPI

**Incidence (H):** Proporsi keluarga miskin multidimensi
```
H = (1/n) Σ_i ρ_k(y_i; z)
```

**Intensity (A):** Rata-rata skor deprivasi berbobot keluarga miskin
```
A = Σ_i c_i(k) / Σ_i ρ_k(y_i; z)
```

**MPI:**
```
MPI = H × A = (1/n) Σ_i c_i(k)
```

## 3. Dekomposisi

**Dekomposisi per indikator:**
```
MPI = Σ_j Kontribusi_j
Kontribusi_j = w_j × H_j^c
```

di mana H_j^c (censored headcount) adalah:
```
H_j^c = (1/n) Σ_i ρ_k(y_i; z) × g_ij
```

**Persentase kontribusi:**
```
% Kontribusi_j = Kontribusi_j / MPI × 100
```

## 4. Bobot Indikator

```
Dimensi          Indikator           Bobot
─────────────────────────────────────────────
Kesehatan (1/3)  Jaminan Kesehatan   1/6
                 Ketahanan Pangan    1/6

Pendidikan (1/3) Pendidikan KK       1/6
                 Ketahanan Ekonomi   1/6

Standar Hidup    Sumber Air          1/12
(1/3)            Sanitasi            1/12
                 Kondisi Perumahan   1/12
                 Kepemilikan Aset    1/12
─────────────────────────────────────────────
Total                                1
```

## 5. Uji Statistik

### Confidence Interval untuk H
Menggunakan metode Wald dengan effective sample size (Kish, 1965):
```
n_eff = (Σ w_i)² / Σ w_i²
SE(H) = sqrt(H × (1-H) / n_eff)
CI_95% = H ± 1.96 × SE(H)
```

### CI untuk MPI
Bootstrap non-parametrik (B=500, seed=42):
```
CI_95% = [Q(2.5%), Q(97.5%)] dari distribusi bootstrap MPI
```

### Two-proportion Z-test
```
H0: H_perkotaan = H_perdesaan
Z = (H_rur - H_urb) / SE_diff
SE_diff = sqrt(SE(H_urb)² + SE(H_rur)²)
```

## 6. Referensi

- Alkire, S., & Foster, J. (2011). Counting and multidimensional poverty
  measurement. Journal of Public Economics, 95(7-8), 476-487.
  https://doi.org/10.1016/j.jpubeco.2010.11.006

- Kish, L. (1965). Survey Sampling. Wiley.

- UNDP & OPHI (2023). 2023 Global Multidimensional Poverty Index.
  https://hdr.undp.org/content/2023-global-multidimensional-poverty-index-mpi
