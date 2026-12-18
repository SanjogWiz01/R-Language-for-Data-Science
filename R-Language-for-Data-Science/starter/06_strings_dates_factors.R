# ============================================================
# 06 - STRINGS (stringr), DATES (lubridate), FACTORS (forcats)
# ============================================================
library(tidyverse)
library(lubridate)

# ---------------- STRINGS ----------------
s <- "  Data Science with R  "
str_length(s)
str_trim(s)
str_to_upper(s); str_to_lower(s); str_to_title(s)
str_sub("Pokhara", 1, 3)
str_replace("a-b-c", "-", "_")
str_replace_all("a-b-c", "-", "_")
str_detect(c("apple", "banana"), "an")
str_extract("Order #1234", "\\d+")
str_split("a,b,c", ",")[[1]]
str_c("a", "b", sep = "-")
str_pad("7", width = 3, pad = "0")     # "007"
str_count("banana", "a")
str_starts("hello", "he")

# Regex cheat: \\d digit | \\w word | \\s space | . any | + one or more
# * zero or more | ^ start | $ end | [abc] set | (a|b) either
emails <- c("a@x.com", "bad.email", "b@y.org")
str_detect(emails, "^[[:alnum:]._-]+@[[:alnum:].-]+\\.[a-z]+$")

# ---------------- DATES ----------------
today(); now()
d <- ymd("2024-03-15")
dmy("15/03/2024"); mdy("03-15-2024")
ymd_hms("2024-03-15 14:30:00")

year(d); month(d); month(d, label = TRUE); day(d)
wday(d, label = TRUE); week(d); quarter(d)
d + days(10); d + months(2); d - years(1)
interval(ymd("2024-01-01"), d) / days(1)    # days between
difftime(ymd("2024-12-25"), d, units = "days")
floor_date(d, "month"); ceiling_date(d, "month")
format(d, "%d %B %Y")                       # 15 March 2024
seq(d, by = "month", length.out = 4)

# Group by month example
tibble(date = ymd("2024-01-01") + 0:89, sales = rpois(90, 20)) |>
  mutate(month = floor_date(date, "month")) |>
  group_by(month) |>
  summarise(total = sum(sales))

# ---------------- FACTORS ----------------
x <- factor(c("low", "high", "mid", "low"))
levels(x)
fct_relevel(x, "low", "mid", "high")
fct_infreq(x)                        # order by frequency
fct_lump_n(x, n = 2)                 # lump rare levels into "Other"
fct_recode(x, Low = "low", High = "high")
# Tip: use factors to control plot order in ggplot2
