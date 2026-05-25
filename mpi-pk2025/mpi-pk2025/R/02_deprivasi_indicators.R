# =============================================================================
# 02_deprivasi_indicators.R
# Konstruksi 8 indikator deprivasi MPI
# =============================================================================
# Prasyarat: jalankan 01_load_data.R terlebih dahulu
# =============================================================================

library(dplyr)

cat("--- [02] Konstruksi Indikator Deprivasi ---\n")

df <- df |>
  mutate(

    # =========================================================================
    # DIMENSI KESEHATAN (bobot total = 1/3)
    # =========================================================================

    # 1. Jaminan Kesehatan — tidak punya JKN/asuransi apapun
    #    jns_asuransi: 1=BPJS-PBI, 2=BPJS-nonPBI, 3=Swasta, 4=Tidak punya
    d_jkn = as.integer(as.numeric(jns_asuransi) == 4),

    # 2. Ketahanan Pangan — tidak makan minimal 2x sehari
    #    pk10: 1=Ya, 2=Tidak
    d_pangan = as.integer(as.numeric(pk10) == 2),

    # =========================================================================
    # DIMENSI PENDIDIKAN (bobot total = 1/3)
    # =========================================================================

    # 3. Pendidikan Kepala Keluarga — tidak tamat SMP
    #    jenis_pendidikan: 1=Tdk/Blm Sekolah, 2=Tdk Tamat SD, 4=Tamat SD,
    #                      5=Tdk Tamat SMP → semua = deprivasi
    d_pendidikan = as.integer(as.numeric(jenis_pendidikan) %in% c(1, 2, 4, 5)),

    # 4. Ketahanan Ekonomi — tidak punya penghasilan sama sekali
    #    pk13: 1=Ya cukup, 2=Ya tdk cukup, 3=Tidak punya
    d_ekonomi = as.integer(as.numeric(pk13) == 3),

    # =========================================================================
    # DIMENSI STANDAR HIDUP (bobot total = 1/3)
    # =========================================================================

    # 5. Sumber Air Minum — menggunakan sumber tidak layak
    #    Layak: 1=kemasan, 2=isi ulang, 3=leding, 4=sumur bor,
    #           5=sumur terlindung, 7=mata air terlindung, 10=kran umum
    #    Tidak layak: 6=sumur tak terlindung, 8=mata air tak terlindung,
    #                 9=air permukaan, 11=PAH, 12=lainnya
    d_air = as.integer(as.numeric(PK21_1) %in% c(6, 7, 8, 9, 11, 12)),

    # 6. Sanitasi — tidak punya jamban layak
    #    pk22: 1=milik sendiri+septik+disedot, 2=milik sendiri+septik,
    #          3=MCK komunal+septik, 4=lainnya, 5=tidak ada
    d_sanitasi = as.integer(as.numeric(pk22) %in% c(4, 5)),

    # 7. Kondisi Perumahan — minimal 1 komponen rusak berat
    #    pk17_2 (atap), pk18_2 (dinding), pk19_2 (lantai):
    #    1=baik, 2=rusak ringan, 3=rusak berat
    d_perumahan = as.integer(
      as.numeric(pk17_2) == 3 |
      as.numeric(pk18_2) == 3 |
      as.numeric(pk19_2) == 3
    ),

    # 8. Kepemilikan Aset — tidak punya aset apapun
    #    pk14: 1=Ya, 2=Tidak
    d_aset = as.integer(as.numeric(pk14) == 2)
  )

# Update subset wilayah
df_urb <- df |> filter(as.numeric(klasifikasi_desa) == 1)
df_rur <- df |> filter(as.numeric(klasifikasi_desa) == 2)

# =============================================================================
# VERIFIKASI: Proporsi deprivasi per indikator
# =============================================================================
ind_vars  <- c("d_jkn", "d_pangan", "d_pendidikan", "d_ekonomi",
               "d_air", "d_sanitasi", "d_perumahan", "d_aset")
ind_label <- c(
  d_jkn        = "Jaminan Kesehatan",
  d_pangan     = "Ketahanan Pangan",
  d_pendidikan = "Pendidikan KK",
  d_ekonomi    = "Ketahanan Ekonomi",
  d_air        = "Sumber Air Minum",
  d_sanitasi   = "Sanitasi",
  d_perumahan  = "Kondisi Perumahan",
  d_aset       = "Kepemilikan Aset"
)

w_all <- df$Wfinal_kel
w_urb <- df_urb$Wfinal_kel
w_rur <- df_rur$Wfinal_kel

cat("\nProporsi deprivasi per indikator (berbobot):\n")
cat(sprintf("  %-22s  %9s  %9s  %9s\n", "Indikator", "Nasional", "Perkotaan", "Perdesaan"))
cat("  ", strrep("-", 55), "\n")
for (v in ind_vars) {
  pct_nas <- weighted.mean(df[[v]],     w_all) * 100
  pct_urb <- weighted.mean(df_urb[[v]], w_urb) * 100
  pct_rur <- weighted.mean(df_rur[[v]], w_rur) * 100
  cat(sprintf("  %-22s  %8.2f%%  %8.2f%%  %8.2f%%\n",
              ind_label[v], pct_nas, pct_urb, pct_rur))
}

cat("\nObjek diperbarui: df, df_urb, df_rur (+ 8 kolom d_*)\n")
