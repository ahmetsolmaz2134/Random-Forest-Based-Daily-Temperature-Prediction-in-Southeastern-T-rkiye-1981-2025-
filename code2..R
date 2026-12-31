# ==============================================================================
# Stage 2: Download Daily NASA POWER Data (1981-2025) - One File per Province
# ==============================================================================

start_date <- "1981-01-01"
end_date   <- "2025-12-31"

download_province_power <- function(prov, lat, lon, pars, out_dir, pause_sec = 2) {
  out_file <- file.path(out_dir, paste0(prov, "_1981_2025.csv"))
  
  if (file.exists(out_file)) {
    existing <- read_csv(out_file, show_col_types = FALSE)
    return(tibble(
      province = prov,
      file = out_file,
      rows = nrow(existing),
      min_date = as.character(min(as.Date(existing$date), na.rm = TRUE)),
      max_date = as.character(max(as.Date(existing$date), na.rm = TRUE)),
      status = "cached"
    ))
  }
  
  message(sprintf("[%s] Fetching NASA POWER (%s, %.4f, %.4f)...", Sys.time(), prov, lat, lon))
  Sys.sleep(pause_sec)
  
  raw <- nasapower::get_power(
    community = "AG",
    lonlat = c(lon, lat),
    pars = pars,
    dates = c(start_date, end_date),
    temporal_api = "DAILY"
  )
  
  prov_tbl <- raw %>%
    mutate(
      province = prov,
      lat = lat,
      lon = lon,
      date = as.Date(YYYYMMDD)
    ) %>%
    select(province, lat, lon, date, all_of(pars)) %>%
    arrange(date)
  
  write_csv(prov_tbl, out_file)
  
  tibble(
    province = prov,
    file = out_file,
    rows = nrow(prov_tbl),
    min_date = as.character(min(prov_tbl$date, na.rm = TRUE)),
    max_date = as.character(max(prov_tbl$date, na.rm = TRUE)),
    status = "downloaded"
  )
}

manifest_list <- lapply(seq_len(nrow(provinces)), function(i) {
  download_province_power(
    prov      = provinces$province[i],
    lat       = provinces$lat[i],
    lon       = provinces$lon[i],
    pars      = params,
    out_dir   = dirs$raw_cities,
    pause_sec = 2
  )
})

download_manifest <- bind_rows(manifest_list)
print(download_manifest)

write_csv(download_manifest, file.path(dirs$logs, "download_manifest.csv"))
message("Stage 2 completed. Files saved in: ", dirs$raw_cities)