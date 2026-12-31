# ==============================================================================
# Stage 6: Chronological Train/Test Split & Time-Series CV Setup (1981-2025)
# Standalone script | New timestamped folder | Academic English PNGs & Excel
# ==============================================================================

options(stringsAsFactors = FALSE)
try(Sys.setlocale("LC_ALL", "English_United States.UTF-8"), silent = TRUE)

pkgs <- c("dplyr", "tidyr", "lubridate", "readr", "ggplot2", "openxlsx")
missing <- pkgs[!pkgs %in% installed.packages()[, "Package"]]
if (length(missing) > 0) install.packages(missing)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(readr)
  library(ggplot2)
  library(openxlsx)
})

gg_margin <- getFromNamespace("margin", "ggplot2")

# --- 1. Locate latest feature-engineered dataset -----------------------------
search_roots <- unique(c(getwd(), dirname(getwd())))
feat_path <- NA_character_

patterns <- c(
  "^features_model_ready_1981_2025\\.csv$",
  "^features_model_ready_B_1981_2025\\.csv$",
  "^all_provinces_clean_1981_2025\\.csv$"
)

for (pat in patterns) {
  for (sr in search_roots) {
    hits <- list.files(sr, pattern = pat, recursive = TRUE, full.names = TRUE)
    if (length(hits) > 0) {
      feat_path <- sort(hits, decreasing = TRUE)[1]
      break
    }
  }
  if (!is.na(feat_path)) break
}

stopifnot(!is.na(feat_path), file.exists(feat_path))
message("Using dataset: ", feat_path)

run_tag <- format(Sys.time(), "%Y%m%d_%H%M%S")
stage6_out_dir <- file.path(getwd(), paste0("Stage6_TrainTest_Split_", run_tag))
fig_dir <- file.path(stage6_out_dir, "figures")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

df <- read_csv(feat_path, show_col_types = FALSE) %>%
  mutate(
    date = as.Date(date),
    year = lubridate::year(date)
  ) %>%
  arrange(province, date)

# Ensure lag/calendar columns exist if fallback clean panel was loaded
if (!all(c("T2M_LAG1", "T2M_LAG3", "T2M_LAG7", "MONTH", "DOY") %in% names(df))) {
  df <- df %>%
    group_by(province) %>%
    mutate(
      T2M_LAG1 = dplyr::lag(T2M, 1),
      T2M_LAG3 = dplyr::lag(T2M, 3),
      T2M_LAG7 = dplyr::lag(T2M, 7),
      MONTH    = lubridate::month(date),
      DOY      = lubridate::yday(date)
    ) %>%
    ungroup()
}

# --- 2. Strict Chronological Split (No Shuffling) ----------------------------
train_df <- df %>%
  filter(year >= 1981, year <= 2015) %>%
  mutate(split = "Train (1981-2015)")

test_df <- df %>%
  filter(year >= 2016, year <= 2025) %>%
  mutate(split = "Test (2016-2025)")

# Leakage / boundary verification across all provinces
boundary_audit <- df %>%
  group_by(province) %>%
  summarise(
    train_n        = sum(year <= 2015),
    test_n         = sum(year >= 2016),
    train_min_date = as.character(min(date[year <= 2015])),
    train_max_date = as.character(max(date[year <= 2015])),
    test_min_date  = as.character(min(date[year >= 2016])),
    test_max_date  = as.character(max(date[year >= 2016])),
    overlap_days   = sum(date[year <= 2015] %in% date[year >= 2016]),
    train_mean_T2M = mean(T2M[year <= 2015], na.rm = TRUE),
    test_mean_T2M  = mean(T2M[year >= 2016], na.rm = TRUE),
    delta_T2M_C    = test_mean_T2M - train_mean_T2M,
    .groups = "drop"
  )

# --- 3. Expanding-Window Time-Series CV Folds Inside Train (1981-2015) -------
tscv_folds <- tibble::tribble(
  ~fold,    ~train_start, ~train_end, ~val_start, ~val_end,
  "Fold_1", 1981,         2002,       2003,       2005,
  "Fold_2", 1981,         2005,       2006,       2008,
  "Fold_3", 1981,         2008,       2009,       2011,
  "Fold_4", 1981,         2011,       2012,       2015
)

fold_counts <- bind_rows(lapply(seq_len(nrow(tscv_folds)), function(i) {
  f <- tscv_folds[i, ]
  train_df %>%
    group_by(province) %>%
    summarise(
      fold      = f$fold,
      val_years = paste0(f$val_start, "-", f$val_end),
      tr_n      = sum(year >= f$train_start & year <= f$train_end),
      va_n      = sum(year >= f$val_start   & year <= f$val_end),
      .groups = "drop"
    )
}))

# --- 4. Save Split Datasets, CV Specification & Excel Workbook ---------------
write_csv(train_df, file.path(stage6_out_dir, "train_1981_2015.csv"))
write_csv(test_df,  file.path(stage6_out_dir, "test_2016_2025.csv"))
saveRDS(
  list(train = train_df, test = test_df, tscv_folds = tscv_folds, boundary_audit = boundary_audit),
  file.path(stage6_out_dir, "stage6_splits_and_tscv.rds")
)

wb <- createWorkbook()
header_style <- createStyle(
  textDecoration = "bold", fgFill = "#1F4E78", fontColour = "#FFFFFF",
  halign = "center", valign = "center", border = "TopBottomLeftRight"
)

add_styled_sheet <- function(wb, sheet_name, df_sheet) {
  addWorksheet(wb, sheet_name)
  writeData(wb, sheet_name, df_sheet, startRow = 1, startCol = 1, headerStyle = header_style)
  setColWidths(wb, sheet_name, cols = seq_len(ncol(df_sheet)), widths = "auto")
  freezePane(wb, sheet_name, firstRow = TRUE)
}

add_styled_sheet(wb, "Boundary_Audit", boundary_audit)
add_styled_sheet(wb, "TSCV_Folds_Spec", tscv_folds)
add_styled_sheet(wb, "TSCV_Fold_Counts", fold_counts)

xlsx_path <- file.path(stage6_out_dir, "Stage6_Split_Audit.xlsx")
saveWorkbook(wb, xlsx_path, overwrite = TRUE)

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

# Fig S6-1: Expanding-window Time-Series CV schematic
cv_plot_df <- bind_rows(lapply(seq_len(nrow(tscv_folds)), function(i) {
  f <- tscv_folds[i, ]
  bind_rows(
    tibble(fold = f$fold, start = f$train_start, end = f$train_end, role = "Training Window"),
    tibble(fold = f$fold, start = f$val_start,   end = f$val_end,   role = "Validation Block")
  )
})) %>%
  mutate(fold = factor(fold, levels = rev(tscv_folds$fold)))

p_cv <- ggplot(cv_plot_df) +
  geom_segment(aes(x = start, xend = end, y = fold, yend = fold, color = role), linewidth = 7, lineend = "butt") +
  geom_vline(xintercept = 2015.5, linetype = "dashed", color = "#111111", linewidth = 0.8) +
  annotate("rect", xmin = 2016, xmax = 2025, ymin = 0.55, ymax = 4.45, alpha = 0.12, fill = "#636363") +
  annotate("text", x = 2020.5, y = 4.35, label = "Held-Out Test\n(2016-2025)", fontface = "bold", size = 3.3, color = "grey20") +
  scale_color_manual(values = c("Training Window" = "#2166ac", "Validation Block" = "#d95f02"), name = "CV Role") +
  scale_x_continuous(breaks = seq(1981, 2025, by = 4)) +
  labs(
    title = "Expanding-Window Time-Series Cross-Validation Design",
    subtitle = "Hyperparameter tuning strictly inside 1981-2015; 2016-2025 remains untouched",
    x = "Year", y = "CV Fold",
    caption = "Chronological validation prevents future-to-past information leakage."
  ) +
  theme_academic()

ggsave(file.path(fig_dir, "fig_s6_01_tscv_expanding_windows.png"), p_cv, width = 11, height = 5.2, dpi = 300)

# Fig S6-2: Train vs Test mean T2M shift by province
p_shift <- ggplot(boundary_audit, aes(x = reorder(province, delta_T2M_C), y = delta_T2M_C, fill = delta_T2M_C >= 0)) +
  geom_col(show.legend = FALSE, width = 0.65) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey30") +
  coord_flip() +
  scale_fill_manual(values = c("TRUE" = "#b2182b", "FALSE" = "#2166ac")) +
  labs(
    title = "Mean T2M Shift Between Test (2016-2025) and Train (1981-2015)",
    subtitle = "Positive values indicate warmer held-out test decade relative to training baseline",
    x = "Province", y = "Mean T2M Difference (??C)",
    caption = "Source: NASA POWER AG Daily (1981-2025)."
  ) +
  theme_academic()

ggsave(file.path(fig_dir, "fig_s6_02_train_test_t2m_shift.png"), p_shift, width = 10, height = 5.5, dpi = 300)

message("Stage 6 completed. Output folder: ", stage6_out_dir)