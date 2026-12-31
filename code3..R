# ==============================================================================
# Stage 3: Data Cleaning, Quality Control, Integrity Audit & Missing Day Report
# ==============================================================================

options(stringsAsFactors = FALSE)
try(Sys.setlocale("LC_ALL", "English_United States.UTF-8"), silent = TRUE)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(readr)
  library(zoo)
})

# Fallback if Stage 1-2 objects are not in the current R session
if (!exists("dirs")) {
  candidates <- list.dirs(getwd(), recursive = FALSE, full.names = TRUE)
  rf_dirs <- candidates[grepl("^RF_T2M_SE_Turkiye_", basename(candidates))]
  stopifnot(length(rf_dirs) > 0)
  project_root <- sort(rf_dirs, decreasing = TRUE)[1]
  dirs <- list(
    root       = project_root,
    raw_cities = file.path(project_root, "data", "raw_by_province"),
    clean      = file.path(project_root, "data", "clean"),
    tables     = file.path(project_root, "outputs", "tables"),
    figures    = file.path(project_root, "outputs", "figures"),
    models     = file.path(project_root, "outputs", "models"),
    logs       = file.path(project_root, "logs")
  )
  invisible(lapply(dirs, dir.create, recursive = TRUE, showWarnings = FALSE))
}

params <- c("T2M", "T2M_MAX", "T2M_MIN", "RH2M", "PRECTOTCORR", "WS10M")
start_date <- as.Date("1981-01-01")
end_date   <- as.Date("2025-12-31")
expected_dates <- tibble(date = seq.Date(start_date, end_date, by = "day"))

raw_files <- list.files(dirs$raw_cities, pattern = "_1981_2025\\.csv$", full.names = TRUE)
stopifnot(length(raw_files) > 0)

audit_rows <- list()
missing_day_rows <- list()
cleaned_list <- list()

for (f in sort(raw_files)) {
  df_raw <- read_csv(f, show_col_types = FALSE)
  
  prov <- if ("province" %in% names(df_raw) && length(unique(df_raw$province)) == 1) {
    unique(df_raw$province)[1]
  } else {
    sub("_1981_2025\\.csv$", "", basename(f))
  }
  
  # 3. Tarih formatlarinin duzenlenmesi
  df_date <- df_raw %>%
    mutate(
      province = prov,
      date = suppressWarnings(as.Date(date))
    )
  
  if ("YYYYMMDD" %in% names(df_date) && any(is.na(df_date$date))) {
    df_date <- df_date %>%
      mutate(date = coalesce(date, as.Date(as.character(YYYYMMDD), format = "%Y%m%d")))
  }
  
  invalid_dates_n <- sum(is.na(df_date$date))
  df_date <- df_date %>% filter(!is.na(date))
  
  # 2. Yinelenen tarihlerin kontrolu
  dup_dates_vec <- df_date$date[duplicated(df_date$date)]
  dup_dates_n <- length(dup_dates_vec)
  
  df_dedup <- df_date %>%
    arrange(date) %>%
    distinct(date, .keep_all = TRUE)
  
  # 1. & 4. Sentinel (-999) ve fiziksel olarak makul olmayan degerlerin tespiti (NA'ya cevirme)
  df_qc <- df_dedup %>%
    mutate(across(all_of(params), ~ as.numeric(.))) %>%
    mutate(
      sentinel_na_n = rowSums(across(all_of(params), ~ !is.na(.) & . <= -990)),
      across(all_of(params), ~ ifelse(!is.na(.) & . <= -990, NA_real_, .)),
      
      bad_t2m_n     = sum(!is.na(T2M)     & (T2M < -60 | T2M > 60)),
      bad_tmax_n    = sum(!is.na(T2M_MAX) & (T2M_MAX < -60 | T2M_MAX > 65)),
      bad_tmin_n    = sum(!is.na(T2M_MIN) & (T2M_MIN < -65 | T2M_MIN > 55)),
      bad_rh_n      = sum(!is.na(RH2M)    & (RH2M < 0 | RH2M > 100)),
      bad_prec_n    = sum(!is.na(PRECTOTCORR) & PRECTOTCORR < 0),
      bad_ws_n      = sum(!is.na(WS10M)   & (WS10M < 0 | WS10M > 60)),
      inv_minmax_n  = sum(!is.na(T2M_MIN) & !is.na(T2M_MAX) & T2M_MIN > T2M_MAX),
      
      T2M         = ifelse(!is.na(T2M)     & (T2M < -60 | T2M > 60), NA_real_, T2M),
      T2M_MAX     = ifelse(!is.na(T2M_MAX) & (T2M_MAX < -60 | T2M_MAX > 65), NA_real_, T2M_MAX),
      T2M_MIN     = ifelse(!is.na(T2M_MIN) & (T2M_MIN < -65 | T2M_MIN > 55), NA_real_, T2M_MIN),
      RH2M        = ifelse(!is.na(RH2M)    & (RH2M < 0 | RH2M > 100), NA_real_, RH2M),
      PRECTOTCORR = ifelse(!is.na(PRECTOTCORR) & PRECTOTCORR < 0, NA_real_, PRECTOTCORR),
      WS10M       = ifelse(!is.na(WS10M)   & (WS10M < 0 | WS10M > 60), NA_real_, WS10M)
    )
  
  # 5. Veri butunlugu ve eksik gunlerin tespiti (0 ile doldurulmaz)
  df_full <- expected_dates %>%
    left_join(df_qc, by = "date") %>%
    mutate(
      province = prov,
      lat = if ("lat" %in% names(.)) first(na.omit(lat)) else NA_real_,
      lon = if ("lon" %in% names(.)) first(na.omit(lon)) else NA_real_,
      missing_any_var = if_any(all_of(params), is.na),
      year  = year(date),
      month = month(date),
      doy   = yday(date)
    ) %>%
    arrange(date)
  
  missing_days_tbl <- df_full %>%
    filter(missing_any_var) %>%
    transmute(
      province,
      date,
      year,
      month,
      na_T2M        = is.na(T2M),
      na_T2M_MAX    = is.na(T2M_MAX),
      na_T2M_MIN    = is.na(T2M_MIN),
      na_RH2M       = is.na(RH2M),
      na_PRECTOTCORR = is.na(PRECTOTCORR),
      na_WS10M      = is.na(WS10M)
    )
  
  # 6. Eksik gunlerin ozet raporu (ardisik bosluk bloklari dahil)
  rle_miss <- rle(df_full$missing_any_var)
  max_gap_days <- if (any(rle_miss$values)) max(rle_miss$lengths[rle_miss$values]) else 0L
  gap_blocks_n <- if (any(rle_miss$values)) sum(rle_miss$values) else 0L
  
  audit_rows[[prov]] <- tibble(
    province          = prov,
    expected_days     = nrow(expected_dates),
    raw_rows          = nrow(df_raw),
    invalid_dates_n   = invalid_dates_n,
    dup_dates_n       = dup_dates_n,
    missing_days_n    = nrow(missing_days_tbl),
    missing_pct       = round(100 * nrow(missing_days_tbl) / nrow(expected_dates), 4),
    gap_blocks_n      = gap_blocks_n,
    max_gap_days      = max_gap_days,
    na_T2M            = sum(is.na(df_full$T2M)),
    na_T2M_MAX        = sum(is.na(df_full$T2M_MAX)),
    na_T2M_MIN        = sum(is.na(df_full$T2M_MIN)),
    na_RH2M           = sum(is.na(df_full$RH2M)),
    na_PRECTOTCORR    = sum(is.na(df_full$PRECTOTCORR)),
    na_WS10M          = sum(is.na(df_full$WS10M)),
    bad_t2m_n         = first(df_qc$bad_t2m_n),
    bad_tmax_n        = first(df_qc$bad_tmax_n),
    bad_tmin_n        = first(df_qc$bad_tmin_n),
    bad_rh_n          = first(df_qc$bad_rh_n),
    bad_prec_n        = first(df_qc$bad_prec_n),
    bad_ws_n          = first(df_qc$bad_ws_n),
    inv_minmax_n      = first(df_qc$inv_minmax_n),
    integrity_ok      = (nrow(df_full) == nrow(expected_dates) & dup_dates_n == 0 & invalid_dates_n == 0)
  )
  
  missing_day_rows[[prov]] <- missing_days_tbl
  
  df_out <- df_full %>%
    select(province, lat, lon, date, year, month, doy, all_of(params), missing_any_var)
  
  cleaned_list[[prov]] <- df_out
  write_csv(df_out, file.path(dirs$clean, paste0(prov, "_clean_1981_2025.csv")))
}

qc_summary <- bind_rows(audit_rows)
missing_days_detail <- bind_rows(missing_day_rows)
clean_panel <- bind_rows(cleaned_list)

write_csv(qc_summary, file.path(dirs$tables, "stage3_qc_summary.csv"))
write_csv(missing_days_detail, file.path(dirs$tables, "stage3_missing_days_detail.csv"))
write_csv(clean_panel, file.path(dirs$clean, "all_provinces_clean_1981_2025.csv"))

print(qc_summary)
message("Stage 3 completed. Missing days total (across all provinces/vars): ", nrow(missing_days_detail))