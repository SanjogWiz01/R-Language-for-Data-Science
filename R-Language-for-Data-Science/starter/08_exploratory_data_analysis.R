# ============================================================
# 08 - EXPLORATORY DATA ANALYSIS (EDA) CHECKLIST
# Always do this BEFORE modelling.
# ============================================================
library(tidyverse)
library(skimr)

df <- as_tibble(airquality)

# 1. SHAPE & TYPES
dim(df); glimpse(df)
head(df); tail(df)

# 2. SUMMARY
summary(df)
skim(df)               # richer summary incl. missing %, histograms

# 3. MISSING DATA
colSums(is.na(df))
round(colMeans(is.na(df)) * 100, 1)       # % missing
df |> filter(if_any(everything(), is.na)) |> nrow()

# 4. DUPLICATES
sum(duplicated(df))

# 5. UNIVARIATE (one variable)
ggplot(df, aes(Ozone)) + geom_histogram(bins = 20, na.rm = TRUE)
ggplot(df, aes(y = Temp)) + geom_boxplot()
table(df$Month); prop.table(table(df$Month))

# 6. OUTLIERS (IQR rule)
find_outliers <- function(x) {
  q <- quantile(x, c(.25, .75), na.rm = TRUE)
  iqr <- q[2] - q[1]
  x < q[1] - 1.5 * iqr | x > q[2] + 1.5 * iqr
}
df |> filter(find_outliers(Ozone))

# 7. BIVARIATE (two variables)
ggplot(df, aes(Temp, Ozone)) + geom_point(na.rm = TRUE) + geom_smooth(na.rm = TRUE)
df |> group_by(Month) |> summarise(across(c(Ozone, Temp), \(x) mean(x, na.rm = TRUE)))

# 8. CORRELATION
cor(df, use = "complete.obs")
# install.packages("corrplot")
corrplot::corrplot(cor(df, use = "complete.obs"), method = "color", addCoef.col = "black")

# 9. GROUPED SUMMARIES
df |>
  group_by(Month) |>
  summarise(n = n(), mean_temp = mean(Temp), max_wind = max(Wind), .groups = "drop")

# 10. Automated report (optional)
# install.packages("DataExplorer"); DataExplorer::create_report(df)

# QUESTIONS TO ASK EVERY TIME
# - What does each row represent?  - Any impossible values?
# - How much is missing and why?   - Which variables relate to the target?
# - Is the target imbalanced?      - Do dates / IDs need special handling?
