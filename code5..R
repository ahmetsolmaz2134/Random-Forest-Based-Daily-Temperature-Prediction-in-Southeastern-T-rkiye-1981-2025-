# ==============================================================================
# Stage 5 (Resilient): Feature Engineering & Leakage Audit (1981-2025)
# Finds existing clean data anywhere under working tree; falls back to NASA POWER
# ==============================================================================

options(stringsAsFactors = FALSE)
try(Sys.setlocale("LC_ALL", "English_United States.UTF-8"), silent = TRUE)

pkgs <- c("dplyr", "tidyr", "lubridate", "readr", "ggplot2", "openxlsx", "nasapower")
missing <- pkgs[!pkgs %in% installed.packages()[, "Package"]]
if (length(missing) > 0) install.packages(missing)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(readr)
  library(ggplot2)
  library(openxlsx)
  library(nasapower)
})

gg_margin <- getFromNamespace("margin", "ggplot2")

# --- 1. Locate clean dataset (no hard stop on rf_dirs naming) ----------------
search_roots <- unique(c(getwd(), dirname(getwd())))
clean_panel_path <- NA_character_
project_root <- NA_character_

for (sr in search_roots) {
  dirs_found <- list.dirs(sr, recursive = TRUE, full.names = TRUE)
  rf_dirs <- dirs_found[grepl("^RF_T2M_SE_Turkiye_", basename(dirs_found))]
  if (length(rf_dirs) > 0) {
    for (d in sort(rf_dirs, decreasing = TRUE)) {
      cand <- file.path(d, "data", "clean", "all_provinces_clean_1981_2025.csv")
      if (file.exists(cand)) {
        project_root <- d
        clean_panel_path <- cand
        break
      }
    }
  }
  if (!is.na(clean_panel_path)) break
  
  csv_hits <- list.files(sr, pattern = "^all_provinces_clean_1981_2025\\.csv$", recursive = TRUE, full.names = TRUE)
  if (length(csv_hits) > 0) {
    clean_panel_path <- sort(csv_hits, decreasing = TRUE)[1]
    project_root <- dirname(dirname(dirname(clean_panel_path)))
    break
  }
}

run_tag <- format(Sys.time(), "%Y%m%d_%H%M%S")
stage5_out_dir <- file.path(getwd(), paste0("Stage5_Feature_Engineering_", run_tag))
fig_dir <- file.path(stage5_out_dir, "figures")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

if (!is.na(clean_panel_path) && file.exists(clean_panel_path)) {
  message("Using existing clean panel: ", clean_panel_path)
  clean_df <- read_csv(clean_panel_path, show_col_types = FALSE) %>%
    mutate(date = as.Date(date))
} else {
  message("No prior clean panel found in ", getwd(), ". Fetching NASA POWER 1981-2025 directly...")
  provinces <- tibble::tribble(
    ~province,    ~lat,    ~lon,
    "Adiyaman",   37.7648, 38.2786,
    "Batman",     37.8812, 41.1351,
    "Diyarbakir", 37.9144, 40.2306,
    "Gaziantep",  37.0662, 37.3833,
    "Kilis",      36.7184, 37.1212,
    "Mardin",     37.3212, 40.7245,
    "Siirt",      37.9333, 41.9500,
    "Sanliurfa",  37.1591, 38.7969,
    "Sirnak",     37.5164, 42.4611
  )
  pars <- c("T2M", "T2M_MAX", "T2M_MIN", "RH2M", "PRECTOTCORR", "WS10M")
  full_dates <- seq.Date(as.Date("1981-01-01"), as.Date("2025-12-31"), by = "day")
  
  clean_df <- bind_rows(lapply(seq_len(nrow(provinces)), function(i) {
    prov <- provinces$province[i]
    message("Fetching NASA POWER for ", prov, "...")
    Sys.sleep(1.5)
    raw <- nasapower::get_power(
      community = "AG",
      lonlat = c(provinces$lon[i], provinces$lat[i]),
      pars = pars,
      dates = c("1981-01-01", "2025-12-31"),
      temporal_api = "DAILY"
    )
    raw %>%
      mutate(
        province = prov,
        lat = provinces$lat[i],
        lon = provinces$lon[i],
        date = as.Date(YYYYMMDD)
      ) %>%
      select(province, lat, lon, date, all_of(pars)) %>%
      distinct(date, .keep_all = TRUE) %>%
      right_join(tibble(date = full_dates), by = "date") %>%
      arrange(date) %>%
      mutate(
        province = prov,
        lat = provinces$lat[i],
        lon = provinces$lon[i],
        across(all_of(pars), ~ ifelse(!is.na(.) & . <= -990, NA_real_, .)),
        RH2M = ifelse(!is.na(RH2M) & (RH2M < 0 | RH2M > 100), NA_real_, RH2M),
        PRECTOTCORR = ifelse(!is.na(PRECTOTCORR) & PRECTOTCORR < 0, NA_real_, PRECTOTCORR),
        WS10M = ifelse(!is.na(WS10M) & (WS10M < 0 | WS10M > 60), NA_real_, WS10M),
        year = lubridate::year(date),
        month = lubridate::month(date),
        doy = lubridate::yday(date)
      )
  }))
  
  project_root <- file.path(getwd(), paste0("RF_T2M_SE_Turkiye_", run_tag))
  dir.create(file.path(project_root, "data", "clean"), recursive = TRUE, showWarnings = FALSE)
  write_csv(clean_df, file.path(project_root, "data", "clean", "all_provinces_clean_1981_2025.csv"))
}

# --- 2. Per-province lag & calendar feature engineering (no cross-city leak) -
feat_df <- clean_df %>%
  arrange(province, date) %>%
  group_by(province) %>%
  mutate(
    date_diff_days = c(NA_real_, as.numeric(diff(date))),
    T2M_LAG1 = dplyr::lag(T2M, 1),
    T2M_LAG3 = dplyr::lag(T2M, 3),
    T2M_LAG7 = dplyr::lag(T2M, 7),
    MONTH    = lubridate::month(date),
    DOY      = lubridate::yday(date),
    SEASON   = factor(
      dplyr::case_when(
        MONTH %in% c(12, 1, 2) ~ "Winter",
        MONTH %in% c(3, 4, 5)  ~ "Spring",
        MONTH %in% c(6, 7, 8)  ~ "Summer",
        TRUE                   ~ "Autumn"
      ),
      levels = c("Winter", "Spring", "Summer", "Autumn")
    ),
    SPLIT = ifelse(lubridate::year(date) <= 2015, "Train (1981-2015)", "Test (2016-2025)"),
    has_base_met     = stats::complete.cases(T2M, T2M_MAX, T2M_MIN, RH2M, PRECTOTCORR, WS10M, MONTH, DOY),
    has_lag_features = stats::complete.cases(T2M_LAG1, T2M_LAG3, T2M_LAG7),
    model_ready_B    = has_base_met & has_lag_features
  ) %>%
  ungroup()

# --- 3. Leakage & alignment audit per province -------------------------------
leakage_audit <- feat_df %>%
  group_by(province) %>%
  summarise(
    total_rows         = n(),
    non_unit_step_days = sum(!is.na(date_diff_days) & date_diff_days != 1),
    na_T2M_LAG1        = sum(is.na(T2M_LAG1)),
    na_T2M_LAG3        = sum(is.na(T2M_LAG3)),
    na_T2M_LAG7        = sum(is.na(T2M_LAG7)),
    train_ready_A      = sum(SPLIT == "Train (1981-2015)" & has_base_met),
    test_ready_A       = sum(SPLIT == "Test (2016-2025)"  & has_base_met),
    train_ready_B      = sum(SPLIT == "Train (1981-2015)" & model_ready_B),
    test_ready_B       = sum(SPLIT == "Test (2016-2025)"  & model_ready_B),
    min_test_lag1_date = as.character(min(date[SPLIT == "Test (2016-2025)" & !is.na(T2M_LAG1)])),
    .groups = "drop"
  )

lag_cor_summary <- feat_df %>%
  group_by(province) %>%
  summarise(
    r_lag1 = stats::cor(T2M, T2M_LAG1, use = "complete.obs"),
    r_lag3 = stats::cor(T2M, T2M_LAG3, use = "complete.obs"),
    r_lag7 = stats::cor(T2M, T2M_LAG7, use = "complete.obs"),
    .groups = "drop"
  )

feature_contract <- tibble::tribble(
  ~feature,      ~origin,              ~role,                     ~leakage_status,
  "T2M",         "Same-day (t)",       "Target variable",         "Target",
  "T2M_MAX",     "Same-day (t)",       "Model A / Model B input", "Contemporaneous (not future)",
  "T2M_MIN",     "Same-day (t)",       "Model A / Model B input", "Contemporaneous (not future)",
  "RH2M",        "Same-day (t)",       "Model A / Model B input", "Contemporaneous (not future)",
  "PRECTOTCORR", "Same-day (t)",       "Model A / Model B input", "Contemporaneous (not future)",
  "WS10M",       "Same-day (t)",       "Model A / Model B input", "Contemporaneous (not future)",
  "T2M_LAG1",    "Per-province (t-1)", "Model B lag predictor",   "Leakage-free past",
  "T2M_LAG3",    "Per-province (t-3)", "Model B lag predictor",   "Leakage-free past",
  "T2M_LAG7",    "Per-province (t-7)", "Model B lag predictor",   "Leakage-free past",
  "MONTH",       "Calendar date (t)",  "Seasonality encoding",    "Deterministic calendar",
  "DOY",         "Calendar date (t)",  "Annual cycle encoding",   "Deterministic calendar"
)

# --- 4. Save engineered datasets ---------------------------------------------
feat_ready_df <- feat_df %>%
  filter(model_ready_B) %>%
  select(
    province, lat, lon, date, SPLIT, SEASON, MONTH, DOY,
    T2M, T2M_MAX, T2M_MIN, RH2M, PRECTOTCORR, WS10M,
    T2M_LAG1, T2M_LAG3, T2M_LAG7
  )

write_csv(feat_df, file.path(stage5_out_dir, "features_full_1981_2025.csv"))
write_csv(feat_ready_df, file.path(stage5_out_dir, "features_model_ready_B_1981_2025.csv"))

clean_target_dir <- file.path(project_root, "data", "clean")
dir.create(clean_target_dir, recursive = TRUE, showWarnings = FALSE)
write_csv(feat_ready_df, file.path(clean_target_dir, "features_model_ready_1981_2025.csv"))

# --- 5. Academic English Figures (300 DPI PNG) -------------------------------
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

lag_cor_long <- lag_cor_summary %>%
  pivot_longer(cols = c(r_lag1, r_lag3, r_lag7), names_to = "lag", values_to = "pearson_r") %>%
  mutate(lag = factor(lag, levels = c("r_lag1", "r_lag3", "r_lag7"), labels = c("Lag 1d", "Lag 3d", "Lag 7d")))

p_lag_cor <- ggplot(lag_cor_long, aes(x = reorder(province, pearson_r), y = pearson_r, fill = lag)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.65) +
  coord_flip(ylim = c(0.8, 1.0)) +
  scale_fill_manual(values = c("Lag 1d" = "#1f4e78", "Lag 3d" = "#4a90c2", "Lag 7d" = "#9ecae1"), name = "Lag Window") +
  labs(
    title = "Thermal Persistence Across Lagged Temperature Features",
    subtitle = "Pearson correlation between daily T2M and per-province lagged predictors (1981-2025)",
    x = "Province", y = "Pearson Correlation (r)",
    caption = "Computed strictly within each province prior to train/test modeling."
  ) +
  theme_academic()

ggsave(file.path(fig_dir, "fig_s5_01_lag_persistence_correlation.png"), p_lag_cor, width = 10.5, height = 5.8, dpi = 300)

sample_df <- feat_ready_df %>%
  filter(province == "Diyarbakir", date >= as.Date("2024-06-01"), date <= as.Date("2024-08-31")) %>%
  select(date, T2M, T2M_LAG1, T2M_LAG3, T2M_LAG7) %>%
  pivot_longer(-date, names_to = "series", values_to = "temp_c")

p_align <- ggplot(sample_df, aes(x = date, y = temp_c, color = series, linetype = series)) +
  geom_line(linewidth = 0.85) +
  scale_color_manual(
    values = c("T2M" = "#111111", "T2M_LAG1" = "#d95f02", "T2M_LAG3" = "#7570b3", "T2M_LAG7" = "#1b9e77"),
    name = "Series"
  ) +
  scale_linetype_manual(
    values = c("T2M" = "solid", "T2M_LAG1" = "dashed", "T2M_LAG3" = "dotdash", "T2M_LAG7" = "dotted"),
    name = "Series"
  ) +
  labs(
    title = "Temporal Alignment of Target T2M and Lagged Predictors",
    subtitle = "Example summer window in Diyarbakir (June-August 2024) verifying no future leakage",
    x = "Date", y = "Temperature (??C)",
    caption = "Lags shift past observations forward in time without cross-province mixing."
  ) +
  theme_academic()

ggsave(file.path(fig_dir, "fig_s5_02_lag_alignment_diyarbakir.png"), p_align, width = 11, height = 5.2, dpi = 300)

# --- 6. Multi-Sheet Excel Workbook -------------------------------------------
wb <- createWorkbook()
header_style <- createStyle(
  textDecoration = "bold", fgFill = "#1F4E78", fontColour = "#FFFFFF",
  halign = "center", valign = "center", border = "TopBottomLeftRight"
)

add_styled_sheet <- function(wb, sheet_name, df) {
  addWorksheet(wb, sheet_name)
  writeData(wb, sheet_name, df, startRow = 1, startCol = 1, headerStyle = header_style)
  setColWidths(wb, sheet_name, cols = seq_len(ncol(df)), widths = "auto")
  freezePane(wb, sheet_name, firstRow = TRUE)
}

add_styled_sheet(wb, "Leakage_Audit", leakage_audit)
add_styled_sheet(wb, "Lag_Correlations", lag_cor_summary)
add_styled_sheet(wb, "Feature_Contract", feature_contract)

xlsx_path <- file.path(stage5_out_dir, "Stage5_Features_Results.xlsx")
saveWorkbook(wb, xlsx_path, overwrite = TRUE)

write_csv(leakage_audit, file.path(stage5_out_dir, "leakage_audit.csv"))
write_csv(lag_cor_summary, file.path(stage5_out_dir, "lag_correlations.csv"))

message("Stage 5 completed. Output folder: ", stage5_out_dir)
message("Model-ready dataset saved to: ", file.path(clean_target_dir, "features_model_ready_1981_2025.csv"))