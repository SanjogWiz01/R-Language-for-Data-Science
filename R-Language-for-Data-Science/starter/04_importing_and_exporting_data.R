# ============================================================
# 04 - IMPORTING & EXPORTING DATA
# CSV, Excel, JSON, RDS, databases
# ============================================================
library(tidyverse)

# Create a sample CSV so this script runs anywhere
dir.create("data", showWarnings = FALSE)
mtcars |> rownames_to_column("car") |> write_csv("data/cars.csv")

# ---------------- CSV ----------------
cars <- read_csv("data/cars.csv")        # readr (fast, tidy)
cars_base <- read.csv("data/cars.csv")   # base R alternative
glimpse(cars)
spec(cars)                               # inspect guessed column types

# Control import
read_csv("data/cars.csv",
         col_types = cols(cyl = col_integer()),
         na = c("", "NA", "N/A", "-"),
         n_max = 10)

# Other delimiters
# read_tsv("file.tsv"); read_delim("file.txt", delim = "|")

# ---------------- Excel ----------------
# install.packages("readxl"); install.packages("writexl")
# library(readxl)
# excel_sheets("file.xlsx")
# read_excel("file.xlsx", sheet = 1)
# writexl::write_xlsx(cars, "data/cars.xlsx")

# ---------------- JSON ----------------
# install.packages("jsonlite")
# jsonlite::fromJSON("file.json")
# jsonlite::toJSON(head(cars, 2), pretty = TRUE)

# ---------------- RDS / RData (keeps R types exactly) ----------------
saveRDS(cars, "data/cars.rds")
cars2 <- readRDS("data/cars.rds")

# ---------------- Export ----------------
write_csv(cars, "data/cars_clean.csv")

# ---------------- Web & APIs ----------------
# read_csv("https://example.com/data.csv")
# library(httr2); request("https://api.example.com") |> req_perform()

# ---------------- Databases ----------------
# install.packages(c("DBI", "RSQLite"))
# library(DBI)
# con <- dbConnect(RSQLite::SQLite(), ":memory:")
# dbWriteTable(con, "cars", cars)
# dbGetQuery(con, "SELECT cyl, AVG(mpg) AS avg_mpg FROM cars GROUP BY cyl")
# dbDisconnect(con)

# ---------------- File helpers ----------------
list.files("data")
file.exists("data/cars.csv")
# Use the 'here' package for portable paths:
# install.packages("here"); here::here("data", "cars.csv")
