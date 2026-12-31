# ==============================================================================
# Stage 4: Exploratory Data Analysis (EDA) - Southeastern Turkiye (1981-2025)
# Standalone script | New timestamped folder | Academic English PNGs & Excel
# ==============================================================================

options(stringsAsFactors = FALSE)
try(Sys.setlocale("LC_ALL", "English_United States.UTF-8"), silent = TRUE)

pkgs <- c("dplyr", "tidyr", "lubridate", "readr", "ggplot2", "corrplot", "openxlsx", "patchwork")
missing <- pkgs[!pkgs %in% installed.packages()[, "Package"]]
if (length(missing) > 0) install.packages(missing)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(readr)
  library(ggplot2)
  library(corrplot)
  library(openxlsx)
  library(patchwork)
})

# Fix possible S3/namespace masking of ggplot2::margin
gg_margin <- getFromNamespace("margin", "ggplot2")

# --- 1. Locate latest cleaned dataset & create new Stage 4 output folder ---
candidates <- list.dirs(getwd(), recursive = FALSE, full.names = TRUE)
rf_dirs <- candidates[grepl("^RF_T2M_SE_Turkiye_", basename(candidates))]
stopifnot(length(rf_dirs) > 0)
project_root <- sort(rf_dirs, decreasing = TRUE)[1]

clean_panel_path <- file.path(project_root, "data", "clean", "all_provinces_clean_1981_2025.csv")
stopifnot(file.exists(clean_panel_path))

run_tag <- format(Sys.time(), "%Y%m%d_%H%M%S")
stage4_out_dir <- file.path(getwd(), paste0("Stage4_EDA_Report_", run_tag))
fig_dir <- file.path(stage4_out_dir, "figures")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

eda_df <- read_csv(clean_panel_path, show_col_types = FALSE) %>%
  mutate(
    date = as.Date(date),
    month = month(date),
    month_lbl = factor(month.abb[month], levels = month.abb),
    season = case_when(
      month %in% c(12, 1, 2) ~ "Winter",
      month %in% c(3, 4, 5)  ~ "Spring",
      month %in% c(6, 7, 8)  ~ "Summer",
      TRUE                   ~ "Autumn"
    ),
    season = factor(season, levels = c("Winter", "Spring", "Summer", "Autumn"))
  )

vars_num <- c("T2M", "T2M_MAX", "T2M_MIN", "RH2M", "PRECTOTCORR", "WS10M")

# --- 2. Descriptive Statistics Tables ----------------------------------------
desc_province <- eda_df %>%
  pivot_longer(cols = all_of(vars_num), names_to = "variable", values_to = "value") %>%
  group_by(province, variable) %>%
  summarise(
    n_valid = sum(!is.na(value)),
    mean    = mean(value, na.rm = TRUE),
    sd      = sd(value, na.rm = TRUE),
    median  = median(value, na.rm = TRUE),
    iqr     = IQR(value, na.rm = TRUE),
    q25     = quantile(value, 0.25, na.rm = TRUE),
    q75     = quantile(value, 0.75, na.rm = TRUE),
    min     = min(value, na.rm = TRUE),
    max     = max(value, na.rm = TRUE),
    .groups = "drop"
  )

desc_monthly_t2m <- eda_df %>%
  group_by(province, month, month_lbl) %>%
  summarise(
    mean_T2M     = mean(T2M, na.rm = TRUE),
    sd_T2M       = sd(T2M, na.rm = TRUE),
    mean_T2M_MAX = mean(T2M_MAX, na.rm = TRUE),
    mean_T2M_MIN = mean(T2M_MIN, na.rm = TRUE),
    .groups = "drop"
  )

desc_seasonal_t2m <- eda_df %>%
  group_by(province, season) %>%
  summarise(
    mean_T2M     = mean(T2M, na.rm = TRUE),
    sd_T2M       = sd(T2M, na.rm = TRUE),
    median_T2M   = median(T2M, na.rm = TRUE),
    iqr_T2M      = IQR(T2M, na.rm = TRUE),
    mean_T2M_MAX = mean(T2M_MAX, na.rm = TRUE),
    mean_T2M_MIN = mean(T2M_MIN, na.rm = TRUE),
    .groups = "drop"
  )

cor_regional_pearson  <- cor(eda_df[, vars_num], use = "pairwise.complete.obs", method = "pearson")
cor_regional_spearman <- cor(eda_df[, vars_num], use = "pairwise.complete.obs", method = "spearman")

cor_by_province <- eda_df %>%
  group_by(province) %>%
  group_modify(~ {
    m <- cor(.x[, vars_num], use = "pairwise.complete.obs", method = "pearson")
    as.data.frame(as.table(m)) %>%
      rename(var1 = Var1, var2 = Var2, pearson_r = Freq)
  }) %>%
  ungroup()

# --- 3. Academic Publication Theme -------------------------------------------
theme_academic <- function(base_size = 11) {
  ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", size = base_size + 2, hjust = 0),
      plot.subtitle = ggplot2::element_text(size = base_size - 1, color = "grey30", hjust = 0),
      plot.caption = ggplot2::element_text(size = base_size - 2.5, color = "grey40", hjust = 1),
      axis.title = ggplot2::element_text(face = "bold", color = "grey15"),
      axis.text = ggplot2::element_text(color = "grey20"),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(color = "grey88", linewidth = 0.35),
      strip.background = ggplot2::element_rect(fill = "grey95", color = "grey50"),
      strip.text = ggplot2::element_text(face = "bold", color = "grey15"),
      legend.position = "top",
      legend.title = ggplot2::element_text(face = "bold", size = base_size - 1),
      plot.margin = gg_margin(t = 10, r = 14, b = 10, l = 10, unit = "pt")
    )
}

# --- 4. Figures (English, 300 DPI PNG) ---------------------------------------
temp_long <- eda_df %>%
  select(province, T2M, T2M_MAX, T2M_MIN) %>%
  pivot_longer(cols = c(T2M_MIN, T2M, T2M_MAX), names_to = "metric", values_to = "temp_c") %>%
  mutate(metric = factor(metric, levels = c("T2M_MIN", "T2M", "T2M_MAX")))

p_dist <- ggplot(temp_long, aes(x = reorder(province, temp_c, median, na.rm = TRUE), y = temp_c, fill = metric)) +
  geom_boxplot(outlier.size = 0.35, linewidth = 0.35, alpha = 0.9) +
  coord_flip() +
  scale_fill_manual(
    values = c("T2M_MIN" = "#3182bd", "T2M" = "#31a354", "T2M_MAX" = "#de2d26"),
    name = "Temperature Metric"
  ) +
  labs(
    title = "Daily Temperature Distributions Across Southeastern Turkiye",
    subtitle = "Comparison of T2M_MIN, T2M, and T2M_MAX distributions (1981-2025)",
    x = "Province", y = "Temperature (??C)",
    caption = "Source: NASA POWER AG Daily (1981-2025). Boxes show IQR; whiskers extend to 1.5x IQR."
  ) +
  theme_academic()

ggsave(file.path(fig_dir, "fig_s4_01_temperature_distributions.png"), p_dist, width = 11, height = 6.5, dpi = 300)

p_month <- ggplot(desc_monthly_t2m, aes(x = month_lbl, group = province)) +
  geom_ribbon(aes(ymin = mean_T2M_MIN, ymax = mean_T2M_MAX), fill = "#9ecae1", alpha = 0.35) +
  geom_line(aes(y = mean_T2M, color = province), linewidth = 0.95) +
  facet_wrap(~ province, ncol = 3) +
  labs(
    title = "Monthly Temperature Regime and Diurnal Envelope by Province",
    subtitle = "Mean monthly T2M with shaded mean T2M_MIN to T2M_MAX range (1981-2025)",
    x = "Month", y = "Temperature (??C)",
    caption = "Source: NASA POWER AG Daily (1981-2025)."
  ) +
  theme_academic() +
  theme(legend.position = "none", axis.text.x = element_text(size = 8))

ggsave(file.path(fig_dir, "fig_s4_02_monthly_temperature_regime.png"), p_month, width = 11.5, height = 7.5, dpi = 300)

p_season <- ggplot(eda_df, aes(x = season, y = T2M, fill = season)) +
  geom_boxplot(outlier.size = 0.3, linewidth = 0.3, show.legend = FALSE) +
  facet_wrap(~ province, ncol = 3) +
  scale_fill_brewer(palette = "RdYlBu", direction = -1) +
  labs(
    title = "Seasonal T2M Variability Across Nine Provinces",
    subtitle = "Meteorological seasons: DJF (Winter), MAM (Spring), JJA (Summer), SON (Autumn)",
    x = "Season", y = "Mean Daily Temperature, T2M (??C)",
    caption = "Source: NASA POWER AG Daily (1981-2025)."
  ) +
  theme_academic()

ggsave(file.path(fig_dir, "fig_s4_03_seasonal_t2m_boxplots.png"), p_season, width = 11.5, height = 7.5, dpi = 300)

cor_long <- as.data.frame(as.table(cor_regional_pearson)) %>%
  rename(var1 = Var1, var2 = Var2, r = Freq)

p_cor <- ggplot(cor_long, aes(x = var1, y = var2, fill = r)) +
  geom_tile(color = "white", linewidth = 0.5) +
  geom_text(aes(label = sprintf("%.2f", r)), size = 3.5, fontface = "bold", color = "grey10") +
  scale_fill_gradient2(low = "#2166ac", mid = "#f7f7f7", high = "#b2182b", midpoint = 0, limits = c(-1, 1), name = "Pearson r") +
  coord_fixed() +
  labs(
    title = "Regional Correlation Matrix of Meteorological Variables",
    subtitle = "Pairwise Pearson correlation across all nine provinces (1981-2025)",
    x = NULL, y = NULL,
    caption = "Source: NASA POWER AG Daily (1981-2025)."
  ) +
  theme_academic() +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))

ggsave(file.path(fig_dir, "fig_s4_04_correlation_matrix_pearson.png"), p_cor, width = 8.5, height = 7.2, dpi = 300)

# --- 5. Multi-Sheet Excel Workbook & CSV Exports -----------------------------
wb <- createWorkbook()
header_style <- createStyle(
  textDecoration = "bold", fgFill = "#1F4E78", fontColour = "#FFFFFF",
  halign = "center", valign = "center", border = "TopBottomLeftRight"
)

add_styled_sheet <- function(wb, sheet_name, df, row_names = FALSE) {
  addWorksheet(wb, sheet_name)
  writeData(wb, sheet_name, df, startRow = 1, startCol = 1, rowNames = row_names, headerStyle = header_style)
  setColWidths(wb, sheet_name, cols = seq_len(ncol(df) + ifelse(row_names, 1, 0)), widths = "auto")
  freezePane(wb, sheet_name, firstRow = TRUE)
}

add_styled_sheet(wb, "Desc_Province", desc_province)
add_styled_sheet(wb, "Monthly_T2M", desc_monthly_t2m)
add_styled_sheet(wb, "Seasonal_T2M", desc_seasonal_t2m)
add_styled_sheet(wb, "Cor_Regional_Pearson", as.data.frame(round(cor_regional_pearson, 4)), row_names = TRUE)
add_styled_sheet(wb, "Cor_Regional_Spearman", as.data.frame(round(cor_regional_spearman, 4)), row_names = TRUE)
add_styled_sheet(wb, "Cor_By_Province", cor_by_province)

xlsx_path <- file.path(stage4_out_dir, "Stage4_EDA_Results.xlsx")
saveWorkbook(wb, xlsx_path, overwrite = TRUE)

write_csv(desc_province, file.path(stage4_out_dir, "desc_province.csv"))
write_csv(desc_monthly_t2m, file.path(stage4_out_dir, "monthly_t2m.csv"))
write_csv(desc_seasonal_t2m, file.path(stage4_out_dir, "seasonal_t2m.csv"))
write_csv(cor_by_province, file.path(stage4_out_dir, "cor_by_province.csv"))

message("Stage 4 EDA completed. Output folder: ", stage4_out_dir)
message("Excel workbook saved: ", xlsx_path)