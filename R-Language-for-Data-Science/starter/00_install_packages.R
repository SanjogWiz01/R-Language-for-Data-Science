# ============================================================
# 00 - RUN THIS FIRST: installs every package used in /starter
# ============================================================
pkgs <- c(
  "tidyverse",   # dplyr, ggplot2, tidyr, readr, purrr, stringr, forcats, tibble
  "lubridate", "janitor", "skimr", "broom", "here",
  "readxl", "writexl", "jsonlite", "DBI", "RSQLite",
  "caret", "randomForest", "rpart", "rpart.plot",
  "corrplot", "DataExplorer", "plotly", "patchwork"
)
to_install <- setdiff(pkgs, rownames(installed.packages()))
if (length(to_install)) install.packages(to_install)
invisible(lapply(c("tidyverse", "lubridate"), library, character.only = TRUE))
message("All set. Start with 01_basics.R")
