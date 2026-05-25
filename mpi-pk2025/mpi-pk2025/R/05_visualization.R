# =============================================================================
# 05_visualization.R
# Lima grafik untuk paper: kontribusi, H-A-MPI, H_j, treemap, robustness
# =============================================================================
# Prasyarat: jalankan 01–04 terlebih dahulu
# =============================================================================

library(ggplot2)
library(tidyr)
library(dplyr)
library(patchwork)
library(treemapify)

dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

cat("--- [05] Visualisasi ---\n")

# Palet warna konsisten
COL <- c(Nasional  = "#534AB7",
         Perkotaan = "#1D9E75",
         Perdesaan = "#D85A30")

CAPTION_BASE <- "Sumber: PK 2025, BKKBN. Metode: Alkire-Foster (k=1/3). Berbobot Wfinal_kel."

# Urutan indikator (ascending kontribusi nasional)
urutan <- tabel2$indikator[order(tabel2$kontr_nasional)]

# =============================================================================
# GAMBAR 1 — Kontribusi Indikator terhadap MPI
# =============================================================================
cat("  Membuat Gambar 1...\n")

fig1_data <- tabel2 |>
  mutate(label = factor(ind_label[indikator], levels = ind_label[urutan])) |>
  select(label, Nasional=kontr_nasional, Perkotaan=kontr_perkotaan,
         Perdesaan=kontr_perdesaan) |>
  pivot_longer(-label, names_to="wilayah", values_to="nilai") |>
  mutate(wilayah = factor(wilayah, levels=c("Nasional","Perkotaan","Perdesaan")))

fig1 <- ggplot(fig1_data, aes(x=nilai, y=label, fill=wilayah)) +
  geom_col(position=position_dodge(0.75), width=0.65,
           color="white", linewidth=0.3) +
  geom_text(aes(label=sprintf("%.1f%%", nilai)),
            position=position_dodge(0.75), hjust=-0.1, size=3) +
  scale_fill_manual(values=COL) +
  scale_x_continuous(limits=c(0,48), labels=function(x) paste0(x,"%")) +
  labs(title="Kontribusi Indikator terhadap MPI Keluarga Indonesia (PK 2025)",
       subtitle=sprintf("MPI Nasional = %.4f  |  H = %.1f%%  |  A = %.1f%%",
                        MPI_w, H_w*100, A_w*100),
       x="Kontribusi terhadap MPI (%)", y=NULL, fill="Wilayah",
       caption=CAPTION_BASE) +
  theme_minimal(base_size=12) +
  theme(legend.position="top",
        plot.title=element_text(face="bold", size=13),
        plot.subtitle=element_text(color="grey40", size=10),
        plot.caption=element_text(color="grey50", size=8),
        panel.grid.major.y=element_blank(),
        panel.grid.minor=element_blank())

ggsave("output/figures/fig1_kontribusi_MPI.png", fig1,
       width=11, height=6, dpi=300, bg="white")

# =============================================================================
# GAMBAR 2 — Panel H, A, MPI: Perkotaan vs Perdesaan
# =============================================================================
cat("  Membuat Gambar 2...\n")

fig2_data <- data.frame(
  wilayah = c("Perkotaan","Perdesaan"),
  H   = c(mpi_urb$H, mpi_rur$H) * 100,
  A   = c(mpi_urb$A, mpi_rur$A) * 100,
  MPI = c(mpi_urb$MPI, mpi_rur$MPI)
) |>
  pivot_longer(-wilayah, names_to="metrik", values_to="nilai") |>
  mutate(
    metrik = factor(metrik, levels=c("H","A","MPI")),
    label_v = case_when(metrik=="MPI" ~ sprintf("%.4f", nilai),
                        TRUE          ~ sprintf("%.1f%%", nilai)),
    metrik_label = factor(metrik, levels=c("H","A","MPI"),
      labels=c("H — Incidence\n(% KK miskin multidimensi)",
               "A — Intensity\n(rata-rata deprivasi)",
               "MPI = H \u00d7 A\n(indeks gabungan)"))
  )

fig2 <- ggplot(fig2_data, aes(x=wilayah, y=nilai, fill=wilayah)) +
  geom_col(width=0.5, color="white", linewidth=0.3) +
  geom_text(aes(label=label_v), vjust=-0.5, size=4, fontface="bold") +
  facet_wrap(~metrik_label, scales="free_y") +
  scale_fill_manual(values=COL[c("Perkotaan","Perdesaan")]) +
  scale_y_continuous(expand=expansion(mult=c(0,0.18))) +
  labs(title="Komponen MPI Keluarga Indonesia: Perkotaan vs Perdesaan (PK 2025)",
       subtitle=sprintf("Nasional: MPI = %.4f  |  H = %.1f%%  |  A = %.1f%%",
                        MPI_w, H_w*100, A_w*100),
       x=NULL, y=NULL, caption=CAPTION_BASE) +
  theme_minimal(base_size=12) +
  theme(legend.position="none",
        plot.title=element_text(face="bold", size=13),
        plot.subtitle=element_text(color="grey40", size=10),
        plot.caption=element_text(color="grey50", size=8),
        strip.text=element_text(face="bold", size=10),
        panel.grid.major.x=element_blank(),
        panel.grid.minor=element_blank(),
        axis.text.y=element_blank())

ggsave("output/figures/fig2_HAM_wilayah.png", fig2,
       width=10, height=5, dpi=300, bg="white")

# =============================================================================
# GAMBAR 3 — Tingkat Deprivasi Mentah H_j
# =============================================================================
cat("  Membuat Gambar 3...\n")

urutan_Hj <- tabel3$indikator[order(tabel3$Hj_nasional)]

fig3_data <- tabel3 |>
  mutate(label = factor(ind_label[indikator], levels=ind_label[urutan_Hj])) |>
  select(label, Nasional=Hj_nasional, Perkotaan=Hj_perkotaan,
         Perdesaan=Hj_perdesaan) |>
  pivot_longer(-label, names_to="wilayah", values_to="pct") |>
  mutate(wilayah = factor(wilayah, levels=c("Nasional","Perkotaan","Perdesaan")))

fig3 <- ggplot(fig3_data, aes(x=pct, y=label, fill=wilayah)) +
  geom_col(position=position_dodge(0.75), width=0.65,
           color="white", linewidth=0.3) +
  geom_text(aes(label=sprintf("%.1f%%", pct)),
            position=position_dodge(0.75), hjust=-0.1, size=2.9) +
  geom_vline(xintercept=33.3, linetype="dashed",
             color="grey50", linewidth=0.5) +
  annotate("text", x=34, y=0.55, label="cutoff k = 33%",
           size=2.8, color="grey50", hjust=0) +
  scale_fill_manual(values=COL) +
  scale_x_continuous(limits=c(0,70), labels=function(x) paste0(x,"%")) +
  labs(title="Tingkat Deprivasi per Indikator (H_j) \u2014 PK 2025",
       subtitle="Proporsi keluarga yang mengalami deprivasi di tiap indikator",
       x="% keluarga deprivasi", y=NULL, fill="Wilayah",
       caption=paste0(CAPTION_BASE,
                      "\nGaris putus-putus = cutoff MPI (k = 33%)")) +
  theme_minimal(base_size=12) +
  theme(legend.position="top",
        plot.title=element_text(face="bold", size=13),
        plot.subtitle=element_text(color="grey40", size=10),
        plot.caption=element_text(color="grey50", size=8),
        panel.grid.major.y=element_blank(),
        panel.grid.minor=element_blank())

ggsave("output/figures/fig3_deprivasi_Hj.png", fig3,
       width=11, height=6, dpi=300, bg="white")

# =============================================================================
# GAMBAR 4 — Treemap Kontribusi Dimensi
# =============================================================================
cat("  Membuat Gambar 4...\n")

treemap_data <- tabel2 |>
  mutate(
    dimensi = case_when(
      indikator %in% c("d_jkn","d_pangan")     ~ "Kesehatan",
      indikator %in% c("d_pendidikan","d_ekonomi") ~ "Pendidikan",
      TRUE                                      ~ "Standar Hidup"
    ),
    label_plot = sprintf("%s\n%.1f%%", ind_label[indikator], kontr_nasional)
  ) |>
  group_by(dimensi) |>
  mutate(total_dimensi = sum(kontr_nasional)) |>
  ungroup()

warna_dimensi <- c("Kesehatan"     = "#1D9E75",
                   "Pendidikan"    = "#534AB7",
                   "Standar Hidup" = "#D85A30")

fig4 <- ggplot(treemap_data,
               aes(area=kontr_nasional, fill=dimensi,
                   label=label_plot, subgroup=dimensi)) +
  geom_treemap(color="white", linewidth=2) +
  geom_treemap_subgroup_border(color="white", linewidth=5) +
  geom_treemap_text(color="white", fontface="bold", size=11,
                    place="centre", reflow=TRUE,
                    padding.x=unit(3,"mm"), padding.y=unit(3,"mm")) +
  scale_fill_manual(values=warna_dimensi,
    labels=c(
      "Kesehatan"     = sprintf("Kesehatan (%.1f%%)",
                          sum(treemap_data$kontr_nasional[treemap_data$dimensi=="Kesehatan"])),
      "Pendidikan"    = sprintf("Pendidikan (%.1f%%)",
                          sum(treemap_data$kontr_nasional[treemap_data$dimensi=="Pendidikan"])),
      "Standar Hidup" = sprintf("Standar Hidup (%.1f%%)",
                          sum(treemap_data$kontr_nasional[treemap_data$dimensi=="Standar Hidup"]))
    )) +
  labs(title="Kontribusi Dimensi dan Indikator terhadap MPI (PK 2025)",
       subtitle=sprintf("MPI Nasional = %.4f  |  H = %.1f%%  |  A = %.1f%%",
                        MPI_w, H_w*100, A_w*100),
       caption=paste0(CAPTION_BASE,
                      "\nLuas kotak proporsional terhadap kontribusi indikator."),
       fill="Dimensi") +
  theme_minimal(base_size=12) +
  theme(legend.position="right",
        legend.title=element_text(face="bold", size=10),
        legend.text=element_text(size=10),
        legend.key.size=unit(1,"cm"),
        plot.title=element_text(face="bold", size=13),
        plot.subtitle=element_text(color="grey40", size=10),
        plot.caption=element_text(color="grey50", size=8))

ggsave("output/figures/fig4_treemap_MPI.png", fig4,
       width=11, height=6, dpi=300, bg="white")

cat("  4 grafik tersimpan di output/figures/\n")
cat("  (Grafik 5 — robustness — dihasilkan oleh 07_robustness_check.R)\n")
