# 3. Data frames and selecting data

A data frame is a table: each column is a variable and each row is an observation. Columns can have different types, but each column has one consistent type. Use `data.frame()` to create one.

```r
learners <- data.frame(
  name = c("Ari", "Bea", "Cam"),
  hours = c(2, 5, 3),
  completed = c(TRUE, TRUE, FALSE)
)
```

## Inspect before analyzing

Use `head()` to preview rows, `nrow()` and `ncol()` for table size, `names()` for column names, `str()` for types and structure, and `summary()` for quick summaries. Inspection catches surprises before calculations.

Select a column with `$`, such as `learners$hours`. Square brackets use the form `[rows, columns]`: `learners[1, ]` gets the first row, `learners[, "name"]` gets the name column, and `learners[learners$hours >= 3, ]` keeps rows matching a condition. A blank side means all rows or all columns.

## Missing values

R represents a missing value with `NA`. Many calculations return `NA` when a vector contains missing data. For example, `mean(x, na.rm = TRUE)` removes missing values for that calculation. Always check how many values are missing with `is.na()` and `sum()`; do not remove them automatically if missingness matters to the question.

Run [`03_data_frames_and_selection.R`](03_data_frames_and_selection.R) and experiment with the fictional learner table.
