# ==============================================================================
# Stage 7 (Turbo / Non-Blocking): Random Forest Modeling (Model A vs Model B)
# Fast CV + Local Cache + English 300 DPI PNG + Multi-Sheet Excel
# ==============================================================================

options(stringsAsFactors = FALSE)
try(Sys.setlocale("LC_ALL", "English_United States.UTF-8"), silent = TRUE)

pkgs <- c("dplyr", "tidyr", "lubridate", "readr", "ggplot2", "randomForest", "Metrics", "openxlsx", "nasapower")
missing <- pkgs[!pkgs %in% installed.packages()[, "Package"]]
if (length(missing) > 0) install.packages(missing)

if (!requireNamespace("ranger", quietly = TRUE)) {
  try(install.packages("ranger"), silent = TRUE)
}

suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(lubridate); library(readr)
  library(ggplot2); library(randomForest); library(Metrics); library(openxlsx); library(nasapower)
})

use_ranger <- requireNamespace("ranger", quietly = TRUE)
n_cores    <- max(1L, parallel::detectCores(logical = TRUE) - 1L)
gg_margin  <- getFromNamespace("margin", "ggplot2")

log_msg <- function(...) {
  cat(sprintf("[%s] %s\n", format(Sys.time(), "%H:%M:%S"), paste0(...)))
  flush.console()
}

# --- 1. Local non-OneDrive workspace ----------------------------------------
work_root <- "C:/RF_T2M_SE_Turkiye_Local"
if (.Platform$OS.type != "windows") work_root <- file.path(Sys.getenv("HOME"), "RF_T2M_SE_Turkiye_Local")

run_tag        <- format(Sys.time(), "%Y%m%d_%H%M%S")
power_cache    <- file.path(work_root, "cache_power")
rf_cache       <- file.path(work_root, "cache_rf_stage7_turbo")
stage7_out_dir <- file.path(work_root, paste0("Stage7_RF_Turbo_", run_tag))
model_dir      <- file.path(stage7_out_dir, "models")
fig_dir        <- file.path(stage7_out_dir, "figures")

invisible(lapply(list(work_root, power_cache, rf_cache, stage7_out_dir, model_dir, fig_dir),
                 dir.create, recursive = TRUE, showWarnings = FALSE))

# --- 2. Load cached/existing data or download NASA POWER once --------------
search_roots <- unique(c(getwd(), dirname(getwd()), work_root))
search_roots <- search_roots[dir.exists(search_roots)]

find_latest_file <- function(pattern) {
  hits <- unlist(lapply(search_roots, function(sr) {
    tryCatch(list.files(sr, pattern = pattern, recursive = TRUE, full.names = TRUE),
             error = function(e) character(0))
  }))
  hits <- unique(hits[file.exists(hits)])
  if (length(hits) == 0) return(NA_character_)
  hits[order(file.info(hits)$mtime, decreasing = TRUE)][1]
}

rds_path   <- find_latest_file("^stage6_splits_and_tscv\\.rds$")
train_path <- find_latest_file("^train_1981_2015\\.csv$")
test_path  <- find_latest_file("^test_2016_2025\\.csv$")
feat_path  <- find_latest_file("^(features_model_ready_1981_2025|features_model_ready_B_1981_2025|all_provinces_clean_1981_2025)\\.csv$")

tscv_folds <- tibble::tribble(
  ~fold,    ~train_start, ~train_end, ~val_start, ~val_end,
  "Fold_1", 1981,         2005,       2006,       2010,
  "Fold_2", 1981,         2010,       2011,       2015
)

build_features_from_clean <- function(df) {
  df %>%
    mutate(date = as.Date(date)) %>%
    arrange(province, date) %>%
    group_by(province) %>%
    mutate(
      T2M_LAG1 = if ("T2M_LAG1" %in% names(.)) T2M_LAG1 else dplyr::lag(T2M, 1),
      T2M_LAG3 = if ("T2M_LAG3" %in% names(.)) T2M_LAG3 else dplyr::lag(T2M, 3),
      T2M_LAG7 = if ("T2M_LAG7" %in% names(.)) T2M_LAG7 else dplyr::lag(T2M, 7),
      MONTH    = if ("MONTH" %in% names(.)) MONTH else lubridate::month(date),
      DOY      = if ("DOY" %in% names(.)) DOY else lubridate::yday(date),
      year     = lubridate::year(date)
    ) %>%
    ungroup() %>%
    filter(stats::complete.cases(T2M, T2M_MAX, T2M_MIN, RH2M, PRECTOTCORR, WS10M,
                                 T2M_LAG1, T2M_LAG3, T2M_LAG7, MONTH, DOY))
}

if (!is.na(rds_path)) {
  log_msg("Loaded Stage 6 RDS.")
  s6 <- readRDS(rds_path)
  train_df <- s6$train %>% mutate(date = as.Date(date), year = lubridate::year(date))
  test_df  <- s6$test  %>% mutate(date = as.Date(date), year = lubridate::year(date))
} else if (!is.na(train_path) && !is.na(test_path)) {
  log_msg("Loaded Stage 6 CSV splits.")
  train_df <- read_csv(train_path, show_col_types = FALSE) %>% mutate(date = as.Date(date), year = lubridate::year(date))
  test_df  <- read_csv(test_path,  show_col_types = FALSE) %>% mutate(date = as.Date(date), year = lubridate::year(date))
} else if (!is.na(feat_path)) {
  log_msg("Loaded clean/feature CSV.")
  base_df  <- build_features_from_clean(read_csv(feat_path, show_col_types = FALSE))
  train_df <- base_df %>% filter(year >= 1981, year <= 2015)
  test_df  <- base_df %>% filter(year >= 2016, year <= 2025)
} else {
  log_msg("Downloading NASA POWER (1981-2025) with local cache...")
  provinces_tbl <- tibble::tribble(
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
  
  clean_df <- bind_rows(lapply(seq_len(nrow(provinces_tbl)), function(i) {
    prov <- provinces_tbl$province[i]
    c_file <- file.path(power_cache, paste0(prov, "_1981_2025.csv"))
    if (file.exists(c_file) && file.info(c_file)$size > 0) return(read_csv(c_file, show_col_types = FALSE))
    log_msg("  Fetching POWER: ", prov)
    Sys.sleep(1)
    raw <- nasapower::get_power(
      community = "AG", lonlat = c(provinces_tbl$lon[i], provinces_tbl$lat[i]),
      pars = pars, dates = c("1981-01-01", "2025-12-31"), temporal_api = "DAILY"
    )
    df_p <- raw %>%
      mutate(province = prov, date = as.Date(YYYYMMDD)) %>%
      select(province, date, all_of(pars)) %>%
      distinct(date, .keep_all = TRUE) %>%
      right_join(tibble(date = full_dates), by = "date") %>%
      arrange(date) %>%
      mutate(
        province = prov,
        across(all_of(pars), ~ ifelse(!is.na(.) & . <= -990, NA_real_, .)),
        RH2M = ifelse(!is.na(RH2M) & (RH2M < 0 | RH2M > 100), NA_real_, RH2M),
        PRECTOTCORR = ifelse(!is.na(PRECTOTCORR) & PRECTOTCORR < 0, NA_real_, PRECTOTCORR),
        WS10M = ifelse(!is.na(WS10M) & (WS10M < 0 | WS10M > 60), NA_real_, WS10M)
      )
    write_csv(df_p, c_file)
    df_p
  }))
  base_df  <- build_features_from_clean(clean_df)
  train_df <- base_df %>% filter(year >= 1981, year <= 2015)
  test_df  <- base_df %>% filter(year >= 2016, year <= 2025)
}

# --- 3. Fast Model A vs Model B --------------------------------------------
feats_A <- c("T2M_MAX", "T2M_MIN", "RH2M", "PRECTOTCORR", "WS10M", "MONTH", "DOY")
feats_B <- c(feats_A, "T2M_LAG1", "T2M_LAG3", "T2M_LAG7")
form_A  <- as.formula(paste("T2M ~", paste(feats_A, collapse = " + ")))
form_B  <- as.formula(paste("T2M ~", paste(feats_B, collapse = " + ")))

mtry_grid_A <- c(2, 4, 6)
mtry_grid_B <- c(3, 6, 9)
nodesize_fixed <- 5L

ntree_tune  <- 50L
ntree_final <- 250L

fit_pred_rf <- function(tr_data, te_data, feats, form, ntree, mtry, nodesize, importance = FALSE) {
  if (use_ranger) {
    fit <- ranger::ranger(
      x = as.data.frame(tr_data[, feats, drop = FALSE]),
      y = tr_data$T2M,
      num.trees = ntree,
      mtry = min(mtry, length(feats)),
      min.node.size = nodesize,
      num.threads = n_cores,
      importance = if (importance) "impurity" else "none",
      seed = 2026
    )
    pred <- as.numeric(predict(fit, data = as.data.frame(te_data[, feats, drop = FALSE]))$predictions)
    list(model = fit, pred = pred, backend = "ranger")
  } else {
    fit <- randomForest(form, data = tr_data, ntree = ntree, mtry = mtry, nodesize = nodesize, importance = FALSE)
    pred <- as.numeric(predict(fit, newdata = te_data))
    list(model = fit, pred = pred, backend = "randomForest")
  }
}

tune_mtry_fast <- function(prov, model_name, feats, form, candidates, prov_train) {
  logs <- lapply(candidates, function(m_try) {
    fold_rmses <- sapply(seq_len(nrow(tscv_folds)), function(f) {
      fd <- tscv_folds[f, ]
      tr_sub <- prov_train %>% filter(year >= fd$train_start, year <= fd$train_end)
      va_sub <- prov_train %>% filter(year >= fd$val_start,   year <= fd$val_end)
      res <- fit_pred_rf(tr_sub, va_sub, feats, form, ntree_tune, m_try, nodesize_fixed, FALSE)
      Metrics::rmse(va_sub$T2M, res$pred)
    })
    tibble(province = prov, model = model_name, mtry = m_try, nodesize = nodesize_fixed,
           mean_rmse = mean(fold_rmses), sd_rmse = sd(fold_rmses))
  })
  log_tbl <- bind_rows(logs) %>% arrange(mean_rmse, sd_rmse)
  list(best_mtry = log_tbl$mtry[1], cv_log = log_tbl)
}

calc_metrics <- function(obs, pred) {
  tibble(
    n_obs = length(obs),
    RMSE  = Metrics::rmse(obs, pred),
    MAE   = Metrics::mae(obs, pred),
    R2    = stats::cor(obs, pred, use = "complete.obs")^2,
    Bias  = mean(pred - obs, na.rm = TRUE)
  )
}

provinces <- sort(unique(train_df$province))
log_msg("Backend: ", if (use_ranger) paste0("ranger (threads=", n_cores, ")") else "randomForest (turbo)")

prov_bundles <- list()
for (prov in provinces) {
  cache_rds <- file.path(rf_cache, paste0("turbo_", prov, ".rds"))
  tmp_rds   <- paste0(cache_rds, ".tmp")
  
  if (file.exists(cache_rds) && file.info(cache_rds)$size > 0) {
    obj <- tryCatch(readRDS(cache_rds), error = function(e) NULL)
    if (!is.null(obj) && !is.null(obj$metrics)) {
      prov_bundles[[prov]] <- obj
      log_msg("Cached: ", prov)
      next
    }
  }
  
  t0 <- Sys.time()
  tr_p <- train_df %>% filter(province == prov) %>% arrange(date)
  te_p <- test_df  %>% filter(province == prov) %>% arrange(date)
  
  tune_A <- tune_mtry_fast(prov, "Model_A", feats_A, form_A, mtry_grid_A, tr_p)
  tune_B <- tune_mtry_fast(prov, "Model_B", feats_B, form_B, mtry_grid_B, tr_p)
  
  final_A <- fit_pred_rf(tr_p, te_p, feats_A, form_A, ntree_final, tune_A$best_mtry, nodesize_fixed, TRUE)
  final_B <- fit_pred_rf(tr_p, te_p, feats_B, form_B, ntree_final, tune_B$best_mtry, nodesize_fixed, TRUE)
  
  preds_p <- te_p %>%
    mutate(pred_A = final_A$pred, pred_B = final_B$pred,
           res_A = T2M - pred_A, res_B = T2M - pred_B,
           abs_err_A = abs(res_A), abs_err_B = abs(res_B))
  
  m_A <- calc_metrics(te_p$T2M, final_A$pred) %>%
    mutate(province = prov, model = "Model_A", backend = final_A$backend,
           ntree = ntree_final, mtry = tune_A$best_mtry, nodesize = nodesize_fixed)
  m_B <- calc_metrics(te_p$T2M, final_B$pred) %>%
    mutate(province = prov, model = "Model_B", backend = final_B$backend,
           ntree = ntree_final, mtry = tune_B$best_mtry, nodesize = nodesize_fixed)
  
  bundle <- list(province = prov, model_A = final_A$model, model_B = final_B$model,
                 cv_log = bind_rows(tune_A$cv_log, tune_B$cv_log),
                 metrics = bind_rows(m_A, m_B), preds = preds_p)
  saveRDS(bundle, tmp_rds, compress = FALSE)
  file.rename(tmp_rds, cache_rds)
  prov_bundles[[prov]] <- bundle
  
  dt <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  log_msg(sprintf("Done %s (%ss) | RMSE_A=%.3f, RMSE_B=%.3f", prov, dt, m_A$RMSE, m_B$RMSE))
}

# --- 4. Save Excel & English 300 DPI Figures -------------------------------
cv_log_df  <- bind_rows(lapply(prov_bundles, `[[`, "cv_log"))
metrics_df <- bind_rows(lapply(prov_bundles, `[[`, "metrics"))
preds_df   <- bind_rows(lapply(prov_bundles, `[[`, "preds"))
params_df  <- metrics_df %>% select(province, model, backend, ntree, mtry, nodesize)

for (prov in names(prov_bundles)) {
  saveRDS(prov_bundles[[prov]]$model_A, file.path(model_dir, paste0("rf_ModelA_", prov, ".rds")))
  saveRDS(prov_bundles[[prov]]$model_B, file.path(model_dir, paste0("rf_ModelB_", prov, ".rds")))
}

delta_df <- metrics_df %>%
  select(province, model, RMSE, MAE, R2) %>%
  pivot_wider(names_from = model, values_from = c(RMSE, MAE, R2)) %>%
  mutate(delta_RMSE = RMSE_Model_B - RMSE_Model_A,
         delta_MAE  = MAE_Model_B  - MAE_Model_A,
         delta_R2   = R2_Model_B   - R2_Model_A)

write_csv(preds_df,   file.path(stage7_out_dir, "predictions_test_2016_2025.csv"))
write_csv(metrics_df, file.path(stage7_out_dir, "overall_metrics_test.csv"))
write_csv(params_df,  file.path(stage7_out_dir, "selected_parameters.csv"))
write_csv(delta_df,   file.path(stage7_out_dir, "model_A_vs_B_delta.csv"))

wb <- createWorkbook()
header_style <- createStyle(textDecoration = "bold", fgFill = "#1F4E78", fontColour = "#FFFFFF",
                            halign = "center", valign = "center", border = "TopBottomLeftRight")
add_sheet <- function(name, df_s) {
  addWorksheet(wb, name); writeData(wb, name, df_s, headerStyle = header_style)
  setColWidths(wb, name, cols = seq_len(ncol(df_s)), widths = "auto"); freezePane(wb, name, firstRow = TRUE)
}
add_sheet("Selected_Params", params_df); add_sheet("Overall_Metrics", metrics_df)
add_sheet("Model_Delta", delta_df);     add_sheet("CV_Tuning_Log", cv_log_df)
saveWorkbook(wb, file.path(stage7_out_dir, "Stage7_RF_Turbo_Results.xlsx"), overwrite = TRUE)

theme_academic <- function(base_size = 11) {
  ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", size = base_size + 2, hjust = 0),
      axis.title = ggplot2::element_text(face = "bold", color = "grey15"),
      panel.grid.minor = ggplot2::element_blank(),
      legend.position = "top",
      plot.margin = gg_margin(t = 10, r = 14, b = 10, l = 10, unit = "pt")
    )
}

p_rmse <- ggplot(metrics_df, aes(x = reorder(province, RMSE), y = RMSE, fill = model)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.65) + coord_flip() +
  scale_fill_manual(values = c("Model_A" = "#4a90c2", "Model_B" = "#1f4e78"), name = "Configuration") +
  labs(title = "Test-Set RMSE Comparison: Model A vs. Model B (2016-2025)", x = "Province", y = "RMSE (??C)") +
  theme_academic()
ggsave(file.path(fig_dir, "fig_s7_01_rmse_comparison.png"), p_rmse, width = 10.5, height = 5.8, dpi = 300)

p_delta <- ggplot(delta_df, aes(x = reorder(province, delta_RMSE), y = delta_RMSE, fill = delta_RMSE < 0)) +
  geom_col(show.legend = FALSE, width = 0.65) + geom_hline(yintercept = 0, linetype = "dashed") + coord_flip() +
  scale_fill_manual(values = c("TRUE" = "#1b9e77", "FALSE" = "#d95f02")) +
  labs(title = "RMSE Change From Lagged Features (Model B - Model A)", x = "Province", y = "Delta RMSE (??C)") +
  theme_academic()
ggsave(file.path(fig_dir, "fig_s7_03_model_delta_rmse.png"), p_delta, width = 10.5, height = 5.5, dpi = 300)

log_msg("Stage 7 TURBO completed: ", stage7_out_dir)