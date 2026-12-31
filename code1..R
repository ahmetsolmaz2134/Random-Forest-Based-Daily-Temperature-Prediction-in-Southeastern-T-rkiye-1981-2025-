# ==============================================================================
# Stage 1: Research Environment, Packages & Project Directories
# Project: Random Forest Daily T2M Prediction - Southeastern Turkiye (1981-2025)
# ==============================================================================

options(stringsAsFactors = FALSE)
try(Sys.setlocale("LC_ALL", "English_United States.UTF-8"), silent = TRUE)

packages <- c(
  "nasapower",
  "dplyr",
  "tidyr",
  "lubridate",
  "ggplot2",
  "randomForest",
  "Metrics",
  "corrplot",
  "patchwork",
  "readr",
  "openxlsx",
  "zoo"
)

installed <- rownames(installed.packages())

for (p in packages) {
  if (!p %in% installed) {
    install.packages(p)
  }
}

suppressPackageStartupMessages({
  library(nasapower)
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(ggplot2)
  library(randomForest)
  library(Metrics)
  library(corrplot)
  library(patchwork)
  library(readr)
  library(openxlsx)
  library(zoo)
})

run_tag <- format(Sys.time(), "%Y%m%d_%H%M%S")
project_root <- file.path(getwd(), paste0("RF_T2M_SE_Turkiye_", run_tag))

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

params <- c("T2M", "T2M_MAX", "T2M_MIN", "RH2M", "PRECTOTCORR", "WS10M")

write_csv(provinces, file.path(dirs$logs, "provinces_coords.csv"))
writeLines(
  capture.output(sessionInfo()),
  file.path(dirs$logs, "session_info.txt")
)

message("Stage 1 completed. Project root: ", project_root)