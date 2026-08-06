# =============================================================================
#  Source Data -- figure reproduction script
#
#  Reads "Source_Data.xlsx" and regenerates every graph panel of Figures 2, 3
#  and 4, and of the Supplementary Figures whose underlying data are included.
#  Each panel is drawn from the workbook sheet of the same name; no other
#  input is required.
#
#  The workbook is de-identified: it contains no participant identifiers, age,
#  sex or scan date, and rows are randomly ordered within
#  each sheet. Panels are therefore reproduced from the same values that are
#  plotted in the figures, but individual points cannot be traced to a
#  participant or linked across panels.
#
#  Usage:  Rscript Source_Data_figures.R [path/to/Source_Data.xlsx]
#  Output: ./Source_Data_figures/<panel>.pdf
#
#  Requires: readxl, ggplot2, dplyr, tidyr
# =============================================================================

suppressPackageStartupMessages({
  library(readxl); library(ggplot2); library(dplyr); library(tidyr)
})

args     <- commandArgs(trailingOnly = TRUE)
XLSX     <- if (length(args) >= 1) args[1] else "Source_Data.xlsx"
OUT_DIR  <- "Source_Data_figures"
if (!file.exists(XLSX)) stop("Cannot find workbook: ", XLSX)
dir.create(OUT_DIR, showWarnings = FALSE)

# ---- shared settings --------------------------------------------------------

COL_CLUSTER <- c("Sign-trackers" = "#1f77b4",
                 "Goal-trackers" = "#ff7f0e",
                 "Intermediate"  = "#999999",
                 "Misclassified" = "#999999",
                 "ST"            = "#1f77b4",
                 "GT"            = "#ff7f0e")

ROI_ORDER <- c("VStr.R", "VStr.L", "Thal", "SMA", "Motor.L", "AntInsula.R",
               "AntInsula.L", "LatOccipital.R", "Motor.R", "LatOccipital.L",
               "MFG.R", "MFG.L", "vmPFC", "PCC", "SPL.R", "IFG.R", "SPL.L")

# theme_pubclean()-like theme, so that ggpubr is not required
theme_source <- function(base_size = 14) {
  theme_bw(base_size = base_size) +
    theme(panel.border      = element_blank(),
          panel.grid.minor  = element_blank(),
          panel.grid.major.x = element_blank(),
          panel.grid.major.y = element_line(colour = "grey85", linetype = "dashed"),
          axis.line         = element_line(colour = "black"),
          legend.position   = "top",
          legend.key        = element_blank(),
          strip.background  = element_blank(),
          strip.placement   = "outside",
          strip.text        = element_text(size = base_size, face = "bold"))
}

save_panel <- function(plot, name, width, height) {
  ggsave(file.path(OUT_DIR, paste0(name, ".pdf")), plot,
         width = width, height = height, dpi = 330)
  message("  written: ", name, ".pdf")
}

read_panel <- function(sheet) {
  d <- readxl::read_excel(XLSX, sheet = sheet)
  names(d) <- trimws(names(d))
  as.data.frame(d)
}

# =============================================================================
#  1. BAR PANELS -- Figures 2a, 2c, 3a, 4a
#     mean standardized BOLD per ROI, error bars = 95% CI of the mean,
#     overlaid points = individual observations
# =============================================================================

bar_panel <- function(d, title, cluster_levels, y_limits = c(-1.5, 1.5)) {

  d <- d %>%
    mutate(cluster = factor(cluster, levels = cluster_levels),
           phase   = factor(phase, levels = c("Anticipation", "Outcome")),
           roi     = factor(roi, levels = ROI_ORDER)) %>%
    filter(!is.na(cluster), !is.na(roi))

  avg <- d %>%
    group_by(cluster, roi, phase) %>%
    summarise(BOLD_mean = mean(bold_signal, na.rm = TRUE),
              SEM       = sd(bold_signal, na.rm = TRUE) / sqrt(dplyr::n()),
              CI_95     = 1.96 * SEM,
              .groups   = "drop")

  ggplot() +
    geom_jitter(data = d,
                aes(x = roi, y = bold_signal, colour = cluster),
                position = position_jitterdodge(jitter.width = 0.15,
                                                dodge.width  = 0.9),
                alpha = 0.15, size = 1) +
    geom_bar(data = avg,
             aes(x = roi, y = BOLD_mean, fill = cluster),
             stat = "identity", position = position_dodge(width = 0.9),
             width = 0.9, colour = "black") +
    geom_errorbar(data = avg,
                  aes(x = roi, ymin = BOLD_mean - CI_95, ymax = BOLD_mean + CI_95,
                      group = cluster),
                  width = 0.2, colour = "black",
                  position = position_dodge(width = 0.9)) +
    facet_wrap(~ phase, ncol = 2, strip.position = "bottom", scales = "free_x") +
    scale_fill_manual(values = COL_CLUSTER, name = "Cluster") +
    scale_colour_manual(values = COL_CLUSTER, guide = "none") +
    scale_y_continuous(limits = y_limits, breaks = c(-1, -0.5, 0, 0.5, 1)) +
    labs(x = "ROIs", y = "BOLD signal (residual)", title = title) +
    theme_source(14) +
    theme(axis.text.x  = element_text(angle = 45, hjust = 1, size = 11, face = "bold"),
          axis.ticks.x = element_blank(),
          axis.title   = element_text(size = 14, face = "bold"),
          plot.title   = element_text(size = 18, face = "bold", hjust = 0.5))
}

message("Figure 2a ...")
save_panel(bar_panel(read_panel("Figure 2a"),
                     "Discovery cohort",
                     c("Sign-trackers", "Intermediate", "Goal-trackers")),
           "Figure_2a", 16, 9)

message("Figure 2c ...")
save_panel(bar_panel(read_panel("Figure 2c"),
                     "Replication cohort",
                     c("Sign-trackers", "Misclassified", "Goal-trackers")),
           "Figure_2c", 16, 9)

message("Figure 3a ...")
f3a <- read_panel("Figure 3a")
for (coh in c("Single-dose", "Repeated-dose")) {
  save_panel(bar_panel(dplyr::filter(f3a, cohort == coh),
                       paste0(coh, " cohort"),
                       c("Sign-trackers", "Goal-trackers")),
             paste0("Figure_3a_", gsub("-", "_", coh)), 16, 9)
}

message("Figure 4a ...")
save_panel(bar_panel(read_panel("Figure 4a"),
                     "Clinical cohort",
                     c("Sign-trackers", "Goal-trackers")),
           "Figure_4a", 16, 9)

# =============================================================================
#  2. Figure 2e -- forest plot of neuropsychological effect sizes
#     point = effect size r signed so that positive means ST > GT
#     error bar = +/- SE, SE = sqrt((1 - r^2) / (N_total - 2))
#     asterisk = pFDR < 0.05
# =============================================================================

message("Figure 2e ...")
f2e <- read_panel("Figure 2e")

forest <- f2e %>%
  mutate(task = trimws(task), measure = trimws(measure),
         label = paste0(task, ": ", measure)) %>%
  group_by(cohort, domain, task, measure, label) %>%
  summarise(r         = dplyr::first(effect_size_r),
            p_FDR     = dplyr::first(p_FDR),
            N_total   = sum(n),
            direction = direction[cluster == "Sign-trackers"][1],
            .groups   = "drop") %>%
  mutate(signed_r  = r * ifelse(direction == "ST>GT", 1, -1),
         SE        = sqrt((1 - r^2) / (N_total - 2)),
         xmin      = signed_r - SE,
         xmax      = signed_r + SE,
         sig       = ifelse(p_FDR < 0.05, "*", ""))

task_order <- c("PALP", "SWM", "CGT", "TCI-R", "SURPS", "CPT-AX", "WCST", "TCI")
forest <- forest %>%
  mutate(task = factor(task, levels = task_order)) %>%
  arrange(cohort, task, measure) %>%
  mutate(label = factor(label, levels = rev(unique(label))))

p2e <- ggplot(forest, aes(x = signed_r, y = label)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey60") +
  geom_errorbar(aes(xmin = xmin, xmax = xmax), width = 0, linewidth = 0.8) +
  geom_point(size = 2.6) +
  geom_text(aes(label = sig, x = xmax + 0.02), vjust = 0.77, size = 6) +
  facet_wrap(~ cohort, scales = "free_y") +
  labs(x = "Effect size (r)\n[Positive = ST > GT]", y = NULL) +
  theme_source(13) +
  theme(axis.text.y      = element_text(size = 9, colour = "black", face = "bold"),
        axis.line.y      = element_blank(),
        axis.ticks.y     = element_blank(),
        panel.grid.major.y = element_line(colour = "grey92", linewidth = 0.3),
        strip.placement  = "inside",
        legend.position  = "none")
save_panel(p2e, "Figure_2e", 14, 10)

# =============================================================================
#  3. Figures 3b / 3c -- placebo vs drug, ventral striatum
#     grey lines = individual participants, coloured lines = cluster means
# =============================================================================

slope_panel <- function(d, title) {
  d <- d %>%
    mutate(cluster   = factor(cluster, levels = c("Sign-trackers", "Goal-trackers")),
           condition = factor(condition, levels = c("Placebo", "Drug")))

  ggplot(d, aes(x = condition, y = value, group = cluster)) +
    geom_line(aes(group = participant), colour = "gray80",
              linewidth = 0.5, alpha = 0.6) +
    geom_point(aes(colour = cluster, shape = cluster),
               position = position_jitter(width = 0.1, height = 0),
               alpha = 0.6, size = 3) +
    stat_summary(fun = mean, geom = "point", size = 3.5, aes(shape = cluster)) +
    stat_summary(fun = mean, geom = "line",
                 aes(linetype = cluster, colour = cluster), linewidth = 1.4) +
    scale_colour_manual(values = COL_CLUSTER, name = "Cluster") +
    scale_shape_manual(values = c("Sign-trackers" = 16, "Goal-trackers" = 1),
                       name = "Cluster") +
    scale_linetype_manual(values = c("Sign-trackers" = "solid",
                                     "Goal-trackers" = "longdash"),
                          name = "Cluster") +
    labs(title = title, x = "Drug", y = "BOLD change") +
    theme_source(15) +
    theme(axis.text  = element_text(size = 15, face = "bold"),
          axis.title = element_text(size = 15, face = "bold"),
          plot.title = element_text(size = 15, face = "bold", hjust = 0.5))
}

for (panel in c("Figure 3b", "Figure 3c")) {
  message(panel, " ...")
  d <- read_panel(panel)
  for (dp in c("Haloperidol/Risperidone", "Amisulpride", "Aripiprazole")) {
    save_panel(slope_panel(dplyr::filter(d, drug_panel == dp), dp),
               paste0(gsub(" ", "_", panel), "_", gsub("/", "_", dp)), 6, 6)
  }
}

# =============================================================================
#  4. Figure 4c -- ventral striatal BOLD, patients vs neurotypical controls
#     box: centre = median, bounds = 25th/75th percentile,
#     whiskers = most extreme value within 1.5 x IQR of the bounds
# =============================================================================

message("Figure 4c ...")
f4c <- read_panel("Figure 4c") %>%
  mutate(cluster = factor(cluster, levels = c("Sign-trackers", "Goal-trackers")),
         group   = factor(group, levels = c("Neurotypical controls", "Patients"),
                          labels = c("NC", "PZ")))

p4c <- ggplot(f4c, aes(x = group, y = vStr_anticipation_bold, fill = cluster)) +
  geom_boxplot(outlier.shape = 1, width = 0.6) +
  geom_jitter(width = 0.12, height = 0, size = 1.2, alpha = 0.5, shape = 1) +
  facet_wrap(~ cluster) +
  scale_fill_manual(values = COL_CLUSTER, name = "Cluster") +
  labs(x = NULL, y = "vStr BOLD (anticipation)") +
  theme_source(14) +
  theme(axis.text = element_text(size = 13, face = "bold"))
save_panel(p4c, "Figure_4c", 8, 6)

# =============================================================================
#  5. Figures 4d / 4e / 4g -- residualised scatterplots
#     line = ordinary least-squares fit, band = 95% CI of the fit
#     values are residuals after regression on age and sex
# =============================================================================

scatter_panel <- function(d, xcol, ycol, xlab, ylab) {
  d$.x <- d[[xcol]]; d$.y <- d[[ycol]]
  d$cluster <- factor(d$cluster, levels = c("Sign-trackers", "Goal-trackers"))
  r <- cor(d$.x, d$.y)
  ggplot(d, aes(x = .x, y = .y)) +
    geom_smooth(method = "lm", formula = y ~ x, colour = "black",
                fill = "grey80", level = 0.95) +
    geom_point(aes(colour = cluster), size = 3, alpha = 0.9) +
    scale_colour_manual(values = COL_CLUSTER, name = "Cluster") +
    labs(x = xlab, y = ylab,
         subtitle = sprintf("r = %.3f, n = %d", r, nrow(d))) +
    theme_source(14) +
    theme(axis.title = element_text(size = 13, face = "bold"))
}

message("Figure 4d ...")
save_panel(scatter_panel(read_panel("Figure 4d"),
                         "D2_affinity_index_residual", "vStr_anticipation_bold_residual",
                         "D2 affinity index (residual)", "vStr BOLD (residual)"),
           "Figure_4d", 6.5, 6)

message("Figure 4e ...")
save_panel(scatter_panel(read_panel("Figure 4e"),
                         "PANSS_negative_residual", "vStr_anticipation_bold_residual",
                         "PANSS negative (residual)", "vStr BOLD (residual)"),
           "Figure_4e", 6.5, 6)

message("Figure 4g ...")
save_panel(scatter_panel(read_panel("Figure 4g"),
                         "D2_affinity_index_residual", "PANSS_negative_residual",
                         "D2 affinity index (residual)", "PANSS negative (residual)"),
           "Figure_4g", 6.5, 6)

# =============================================================================
#  6. Figure 4f -- PANSS negative scale by cluster
# =============================================================================

message("Figure 4f ...")
f4f <- read_panel("Figure 4f") %>%
  mutate(cluster = factor(cluster, levels = c("Sign-trackers", "Goal-trackers")))

p4f <- ggplot(f4f, aes(x = cluster, y = PANSS_negative_total, fill = cluster)) +
  geom_boxplot(outlier.shape = 1, width = 0.5) +
  geom_jitter(width = 0.1, height = 0, size = 1.6, alpha = 0.6, shape = 1) +
  scale_fill_manual(values = COL_CLUSTER, guide = "none") +
  labs(x = NULL, y = "PANSS Negative Scale") +
  theme_source(14) +
  theme(axis.text = element_text(size = 13, face = "bold"))
save_panel(p4f, "Figure_4f", 5.5, 6)

# =============================================================================
#  7. Supplementary Fig. 3 -- statistical evidence for categorical separation
#     a, BIC of Gaussian mixture models with one to five components
#     b, density of PC1 with the two Gaussian components and their mixture
#     c, Mahalanobis distance against the permutation null
# =============================================================================

message("Supplementary Fig. 3a ...")
s3a <- read_panel("Supplementary Fig 3a")
best <- s3a[which.min(s3a$BIC), ]

ps3a <- ggplot(s3a, aes(x = n_components, y = BIC)) +
  geom_line(linewidth = 0.9, colour = "grey30") +
  geom_point(size = 3, colour = "grey30") +
  geom_point(data = best, size = 7, shape = 21, stroke = 1.4,
             colour = "red", fill = NA) +
  scale_x_continuous(breaks = s3a$n_components) +
  labs(title = "GMM model selection",
       x = "Number of components (k)", y = "BIC") +
  theme_source(13) +
  theme(plot.title = element_text(size = 14, face = "bold", hjust = 0.5),
        axis.title = element_text(size = 12, face = "bold"))
save_panel(ps3a, "Supplementary_Fig_3a", 6, 5.5)

message("Supplementary Fig. 3b ...")
s3b <- read_panel("Supplementary Fig 3b") %>%
  mutate(cluster = factor(cluster, levels = c("Sign-trackers", "Goal-trackers")))

# Gaussian decomposition: each component is the normal density of one cluster,
# weighted by its mixing proportion; the mixture is their sum.
comp <- s3b %>%
  group_by(cluster) %>%
  summarise(w = dplyr::n() / nrow(s3b), mu = mean(PC1), sd = sd(PC1), .groups = "drop")
grid <- seq(min(s3b$PC1) - 0.5, max(s3b$PC1) + 0.5, length.out = 500)
dens <- do.call(rbind, lapply(seq_len(nrow(comp)), function(i)
  data.frame(PC1 = grid, cluster = comp$cluster[i],
             density = comp$w[i] * dnorm(grid, comp$mu[i], comp$sd[i]))))
mixture <- data.frame(PC1 = grid,
                      density = rowSums(sapply(seq_len(nrow(comp)), function(i)
                        comp$w[i] * dnorm(grid, comp$mu[i], comp$sd[i]))))

ashman_d <- sqrt(2) * abs(diff(comp$mu)) / sqrt(sum(comp$sd^2))

ps3b <- ggplot() +
  geom_histogram(data = s3b, aes(x = PC1, y = after_stat(density)),
                 bins = 40, fill = "grey75", colour = "white", linewidth = 0.2) +
  geom_line(data = mixture, aes(x = PC1, y = density),
            colour = "grey40", linetype = "dashed", linewidth = 0.9) +
  geom_line(data = dens, aes(x = PC1, y = density, colour = cluster),
            linewidth = 1.1) +
  scale_colour_manual(values = c("Sign-trackers" = "#2166AC",
                                 "Goal-trackers" = "#E08214"), name = "Component") +
  labs(title = "Gaussian decomposition",
       subtitle = sprintf("Ashman's D = %.2f", ashman_d),
       x = "PC1", y = "Density") +
  theme_source(13) +
  theme(plot.title = element_text(size = 14, face = "bold", hjust = 0.5),
        axis.title = element_text(size = 12, face = "bold"))
save_panel(ps3b, "Supplementary_Fig_3b", 6.5, 5.5)

message("Supplementary Fig. 3c ...")
s3c  <- read_panel("Supplementary Fig 3c")
null <- dplyr::filter(s3c, source == "Permuted labels")$mahalanobis_distance
obs  <- dplyr::filter(s3c, source == "Observed")$mahalanobis_distance

ps3c <- ggplot(data.frame(d = null), aes(x = d)) +
  geom_histogram(bins = 40, fill = "grey75", colour = "white", linewidth = 0.2) +
  geom_vline(xintercept = obs, colour = "red", linewidth = 1.1) +
  annotate("text", x = obs, y = Inf, label = sprintf("  observed D = %.2f", obs),
           hjust = 1.05, vjust = 2, colour = "red", size = 4.2) +
  labs(title = "Multivariate distance",
       subtitle = sprintf("null across %d label permutations; p < 0.001", length(null)),
       x = "Mahalanobis distance", y = "Count") +
  theme_source(13) +
  theme(plot.title = element_text(size = 14, face = "bold", hjust = 0.5),
        axis.title = element_text(size = 12, face = "bold"))
save_panel(ps3c, "Supplementary_Fig_3c", 6.5, 5.5)

# =============================================================================
#  8. Supplementary Fig. 5 -- leave-site-out validation
#     black, overall accuracy in the held-out site
#     grey, replicability (the mean of sensitivity and specificity)
#     dashed lines, the corresponding means across the eight sites
# =============================================================================

message("Supplementary Fig. 5 ...")
s5 <- read_panel("Supplementary Fig 5") %>%
  select(site, `Overall Accuracy` = overall_accuracy_pct,
         Replicability = replicability_pct) %>%
  pivot_longer(-site, names_to = "Metric", values_to = "Value") %>%
  mutate(Metric = factor(Metric, levels = c("Replicability", "Overall Accuracy")))

s5_means <- s5 %>% group_by(Metric) %>% summarise(m = mean(Value), .groups = "drop")

ps5 <- ggplot(s5, aes(x = site, y = Value, group = Metric, colour = Metric)) +
  geom_hline(data = s5_means, aes(yintercept = m, colour = Metric),
             linetype = "dashed", linewidth = 0.9, show.legend = FALSE) +
  geom_line(linewidth = 1) +
  geom_point(size = 3) +
  scale_colour_manual(values = c("Overall Accuracy" = "black",
                                 "Replicability"    = "darkgrey"),
                      name = "Metric") +
  scale_y_continuous(limits = c(0, 100)) +
  annotate("text", x = 4.5, y = 42, hjust = 0, size = 4.5, colour = "black",
           label = sprintf("Mean Overall Accuracy: %.1f %%",
                           s5_means$m[s5_means$Metric == "Overall Accuracy"])) +
  annotate("text", x = 4.5, y = 34, hjust = 0, size = 4.5, colour = "darkgrey",
           label = sprintf("Mean Replicability: %.1f %%",
                           s5_means$m[s5_means$Metric == "Replicability"])) +
  labs(title = "Leave-Site-Out Validation", x = "Site", y = "Value (%)") +
  theme_source(14) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 12),
        axis.title  = element_text(size = 13, face = "bold"),
        plot.title  = element_text(size = 15, face = "bold", hjust = 0.5))
save_panel(ps5, "Supplementary_Fig_5", 6.5, 7)

# =============================================================================
#  9. Supplementary Fig. 6 -- profiling under the k = 2 and k = 3 labelings
#     as Figure 2e, with the two labelings dodged within each measure
# =============================================================================

message("Supplementary Fig. 6 ...")
s6 <- read_panel("Supplementary Fig 6") %>%
  mutate(task = trimws(task), measure = trimws(measure),
         label = paste0(task, ": ", measure)) %>%
  group_by(analysis, cohort, task, measure, label) %>%
  summarise(r         = dplyr::first(effect_size_r),
            p_FDR     = dplyr::first(p_FDR),
            N_total   = sum(n),
            direction = direction[cluster == "Sign-trackers"][1],
            .groups   = "drop") %>%
  mutate(signed_r = r * ifelse(direction == "ST>GT", 1, -1),
         SE       = sqrt((1 - r^2) / (N_total - 2)),
         xmin     = signed_r - SE,
         xmax     = signed_r + SE,
         sig      = ifelse(p_FDR < 0.05, "*", ""),
         analysis = factor(analysis, levels = c("K2", "K3drop")))

s6 <- s6 %>%
  mutate(task = factor(task, levels = task_order)) %>%
  arrange(cohort, task, measure) %>%
  mutate(label = factor(label, levels = rev(unique(label))))

dodge_w <- 0.7
ps6 <- ggplot(s6, aes(x = signed_r, y = label, colour = analysis)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey60") +
  geom_errorbar(aes(xmin = xmin, xmax = xmax, group = analysis),
                position = position_dodge(width = dodge_w),
                width = 0, linewidth = 0.8) +
  geom_point(aes(group = analysis), size = 2.4,
             position = position_dodge(width = dodge_w)) +
  geom_text(aes(label = sig, x = xmax + 0.02, group = analysis),
            position = position_dodge(width = dodge_w),
            vjust = 0.77, size = 6, colour = "black", show.legend = FALSE) +
  scale_colour_manual(values = c("K2" = "grey55", "K3drop" = "black"),
                      name = "Analysis") +
  facet_wrap(~ cohort, scales = "free_y") +
  labs(x = "Effect size (r)\n[Positive = ST > GT]", y = NULL) +
  theme_source(13) +
  theme(axis.text.y        = element_text(size = 9, colour = "black", face = "bold"),
        axis.line.y        = element_blank(),
        axis.ticks.y       = element_blank(),
        panel.grid.major.y = element_line(colour = "grey92", linewidth = 0.3),
        strip.placement    = "inside")
save_panel(ps6, "Supplementary_Fig_6", 14, 10)

# =============================================================================
#  10. Supplementary Fig. 8 -- trial-by-trial ventral striatal response
#     faint points = trial-level beta estimates
#     line = linear fit, band = 95% confidence interval
# =============================================================================

message("Supplementary Fig. 8 ...")
s8 <- read_panel("Supplementary Fig 8") %>%
  mutate(cluster   = factor(cluster, levels = c("Sign-trackers", "Goal-trackers")),
         condition = factor(condition, levels = c("No Reward", "Reward")))

ps8 <- ggplot(s8, aes(x = trial, y = vStr_bold, colour = cluster, fill = cluster)) +
  geom_point(alpha = 0.05, size = 0.7) +
  stat_smooth(method = "lm", formula = y ~ x, se = TRUE, level = 0.95,
              linewidth = 1, alpha = 0.4) +
  facet_wrap(~ condition) +
  scale_colour_manual(values = COL_CLUSTER, name = "Cluster") +
  scale_fill_manual(values = COL_CLUSTER, name = "Cluster") +
  labs(title = "Ventral Striatum: Trial-by-trial Analysis",
       x = "Trial number", y = "BOLD signal") +
  theme_source(14) +
  theme(axis.title = element_text(size = 13, face = "bold"),
        plot.title = element_text(size = 15, face = "bold", hjust = 0.5))
save_panel(ps8, "Supplementary_Fig_8", 8, 6)

message("\nDone. Panels written to ./", OUT_DIR, "/")
