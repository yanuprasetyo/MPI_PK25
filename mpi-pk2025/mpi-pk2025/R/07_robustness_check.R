# =============================================================================
# 07_robustness_check.R
# Robustness check: sensitivitas MPI terhadap pilihan cutoff k
# k diuji: 0.20, 0.25, 0.33 (baseline), 0.40, 0.50
# =============================================================================
# Prasyarat: jalankan 01–04 terlebih dahulu
# =============================================================================

library(dplyr)
library(ggplot2)
library(tidyr)

cat("--- [07] Robustness Check ---\n")

cutoffs     <- c(0.20, 0.25, 0.33, 0.40, 0.50)
hasil_robust <- data.frame()

for (k in cutoffs) {

  df_k <- df |> mutate(miskin_k = as.integer(c_score >= k))

  # Nasional
  H_nas   <- weighted.mean(df_k$miskin_k, df$Wfinal_kel)
  A_nas   <- weighted.mean(df_k$c_score[df_k$miskin_k==1],
                           df$Wfinal_kel[df_k$miskin_k==1])

  # Perkotaan
  dk_urb  <- df_k |> filter(as.numeric(klasifikasi_desa)==1)
  H_urb   <- weighted.mean(dk_urb$miskin_k, dk_urb$Wfinal_kel)
  A_urb   <- weighted.mean(dk_urb$c_score[dk_urb$miskin_k==1],
                           dk_urb$Wfinal_kel[dk_urb$miskin_k==1])

  # Perdesaan
  dk_rur  <- df_k |> filter(as.numeric(klasifikasi_desa)==2)
  H_rur   <- weighted.mean(dk_rur$miskin_k, dk_rur$Wfinal_kel)
  A_rur   <- weighted.mean(dk_rur$c_score[dk_rur$miskin_k==1],
                           dk_rur$Wfinal_kel[dk_rur$miskin_k==1])

  hasil_robust <- rbind(hasil_robust, data.frame(
    k        = k,
    k_label  = paste0("k=", round(k*100), "%"),
    H_nas    = H_nas,
    A_nas    = A_nas,
    MPI_nas  = H_nas * A_nas,
    H_urb    = H_urb,
    A_urb    = A_urb,
    MPI_urb  = H_urb * A_urb,
    H_rur    = H_rur,
    A_rur    = A_rur,
    MPI_rur  = H_rur * A_rur,
    rasio_H  = H_rur / H_urb,
    rasio_MPI= (H_rur * A_rur) / (H_urb * A_urb)
  ))
}

# =============================================================================
# TAMPILKAN HASIL
# =============================================================================
cat("\nSensitivitas MPI terhadap cutoff k:\n")
cat(sprintf("  %-8s  %7s  %7s  %8s  %7s  %7s  %8s  %8s\n",
            "k", "H_Nas%", "A_Nas%", "MPI_Nas",
            "H_Urb%", "H_Rur%", "Rasio_H", "Rasio_MPI"))
cat("  ", strrep("-", 70), "\n")
for (i in 1:nrow(hasil_robust)) {
  r      <- hasil_robust[i,]
  marker <- ifelse(r$k == 0.33, " *baseline*", "")
  cat(sprintf("  %-8s  %6.2f%%  %6.2f%%  %8.4f  %6.2f%%  %6.2f%%  %7.2fx  %8.2fx%s\n",
              r$k_label,
              r$H_nas*100, r$A_nas*100, r$MPI_nas,
              r$H_urb*100, r$H_rur*100,
              r$rasio_H, r$rasio_MPI, marker))
}

cat("\nCatatan: k=20% dan k=25% identik karena c_score bersifat diskret\n")
cat("         (kelipatan 1/12). Tidak ada KK dengan c_score antara 0,167 dan 0,250.\n")

# =============================================================================
# GAMBAR 5 — Robustness Check
# =============================================================================
fig5_data <- hasil_robust |>
  select(k_label, Nasional=MPI_nas, Perkotaan=MPI_urb, Perdesaan=MPI_rur) |>
  pivot_longer(-k_label, names_to="wilayah", values_to="MPI") |>
  mutate(
    wilayah = factor(wilayah, levels=c("Nasional","Perkotaan","Perdesaan")),
    k_label = factor(k_label, levels=hasil_robust$k_label),
    baseline= k_label == "k=33%"
  )

COL <- c(Nasional="#534AB7", Perkotaan="#1D9E75", Perdesaan="#D85A30")

fig5 <- ggplot(fig5_data, aes(x=k_label, y=MPI, group=wilayah, color=wilayah)) +
  geom_line(linewidth=1.2) +
  geom_point(aes(size=baseline), show.legend=FALSE) +
  scale_size_manual(values=c("TRUE"=4, "FALSE"=2.5)) +
  geom_vline(xintercept=3, linetype="dashed", color="grey50", linewidth=0.6) +
  annotate("text", x=3.15, y=0.135, label="Baseline\n(k=33%)",
           size=3, color="grey40", hjust=0) +
  scale_color_manual(values=COL) +
  scale_y_continuous(limits=c(0, 0.18),
                     labels=function(x) sprintf("%.3f", x)) +
  labs(
    title   ="Robustness Check: Sensitivitas MPI terhadap Pilihan Cutoff k",
    subtitle="Pola disparitas perkotaan-perdesaan konsisten di seluruh nilai k",
    x       ="Poverty cutoff (k)",
    y       ="Nilai MPI",
    color   ="Wilayah",
    caption ="Sumber: PK 2025, BKKBN. Titik besar = cutoff baseline (k=1/3). Berbobot Wfinal_kel."
  ) +
  theme_minimal(base_size=12) +
  theme(legend.position="top",
        plot.title=element_text(face="bold", size=13),
        plot.subtitle=element_text(color="grey40", size=10),
        plot.caption=element_text(color="grey50", size=8),
        panel.grid.minor=element_blank())

ggsave("output/figures/fig5_robustness.png", fig5,
       width=9, height=5, dpi=300, bg="white")

# =============================================================================
# SIMPAN TABEL
# =============================================================================
write.csv(hasil_robust, "output/tables/tabelA3_robustness.csv", row.names=FALSE)
cat("\nTabel tersimpan: output/tables/tabelA3_robustness.csv\n")
cat("Grafik tersimpan: output/figures/fig5_robustness.png\n")
