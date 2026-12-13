# Lesson 10 — `across()`: column-wise power

## The idea

`mutate()` and `summarise()` work on one expression at a time. `across()` lets you apply the **same operation to many columns** in one call, without repeating yourself.

```r
across(columns_to_use, function_to_apply)
```

Think of `across()` as "for these columns, do this." It is the tidyverse replacement for `apply()` loops inside data frames.

```r
library(dplyr)
library(nycflights13)
```

## Summarising many columns at once

Without `across()`, profiling numeric columns is tedious:

```r
flights |>
  summarise(
    mean_dep = mean(dep_delay, na.rm = TRUE),
    mean_arr = mean(arr_delay, na.rm = TRUE),
    mean_air = mean(air_time, na.rm = TRUE),
    ...
  )
```

With `across()`:

```r
flights |>
  summarise(across(c(dep_delay, arr_delay, air_time, distance),
                   mean, na.rm = TRUE))
#> # A tibble: 1 × 4
#>   dep_delay arr_delay air_time distance
#>       <dbl>     <dbl>    <dbl>    <dbl>
```

The output columns keep their original names. That is intentional: one input column → one output column.

## Selecting columns with tidyselect

The first argument to `across()` takes any tidyselect expression — the same helpers you met in `select()`:

```r
# All numeric columns
flights |>
  summarise(across(where(is.numeric), mean, na.rm = TRUE))

# Columns matching a pattern
flights |>
  summarise(across(contains("delay"), mean, na.rm = TRUE))

# A range, excluding some
flights |>
  summarise(across(c(dep_time:arr_delay), median, na.rm = TRUE))
```

`where(is.numeric)` is the star. It automatically adapts when columns change:

```r
penguins |>
  summarise(across(where(is.numeric), mean, na.rm = TRUE))
#> bill_length_mm, bill_depth_mm, flipper_length_mm, body_mass_g, year
```

## Applying multiple functions

Pass a **named list of functions**. The output column names combine the column name and the function name:

```r
flights |>
  summarise(across(
    c(dep_delay, arr_delay),
    list(mean = mean, sd = sd, max = max),
    na.rm = TRUE
  ))
#> dep_delay_mean, dep_delay_sd, dep_delay_max, arr_delay_mean, ...
```

The pattern is `{column}_{function}`. This is a compact "profile every variable" table.

Use lambda syntax for custom logic:

```r
flights |>
  summarise(across(
    where(is.numeric),
    list(missing = ~ sum(is.na(.x)),
         mean    = ~ mean(.x, na.rm = TRUE))
  ))
```

`~ ... .x` is the purrr-style anonymous function. `.x` is the current column.

## Controlling output names with `.names`

Sometimes `{column}_{function}` is ugly, or you want a different glue pattern:

```r
flights |>
  summarise(across(
    contains("delay"),
    list(avg = mean),
    na.rm = TRUE,
    .names = "{.fn}_{.col}"
  ))
#> avg_dep_delay, avg_arr_delay
```

Available glue variables: `{.col}` (column name) and `{.fn}` (function name).

## `across()` in `mutate()`: transform many columns

The second great use: rescale, standardize, or clean every column of a type.

```r
# Convert every numeric column to z-scores
penguins |>
  mutate(across(where(is.numeric), ~ (.x - mean(.x, na.rm = TRUE)) / sd(.x, na.rm = TRUE)))

# Miles to kilometers for distance-like columns
flights |>
  mutate(across(c(distance), ~ .x * 1.609))

# Round every numeric column
flights |>
  mutate(across(where(is.double), round, 1))
```

`across()` in `mutate()` keeps the same number of rows and replaces/creates the named columns.

## Grouped `across()`

Combine with `group_by()` for per-group profiles:

```r
penguins |>
  group_by(species) |>
  summarise(across(where(is.numeric), mean, na.rm = TRUE))
#> one row per species, one column per numeric variable
```

This single pipeline replaces a pile of manual summaries. It is the standard way to produce a "group × variable" summary table.

## `across()` vs `pick()`

`across()` inside a verb returns the transformed columns. Sometimes you want to pass several columns as a **data frame** to a function, for example computing a row-wise count of missing values:

```r
# Count missing values per row across selected columns
flights |>
  mutate(n_missing = rowSums(is.na(pick(dep_delay, arr_delay, air_time))))
```

`pick()` selects columns and returns a tibble, which you can hand to any function. Use `pick()` when the operation is not "apply this function to each column separately." (See Lesson 15 for `rowwise()` alternatives.)

## Practical recipes

```r
# 1. Profile: mean, sd, missingness for every numeric column
flights |>
  summarise(across(where(is.numeric), list(
    mean = ~ mean(.x, na.rm = TRUE),
    sd   = ~ sd(.x, na.rm = TRUE),
    miss = ~ sum(is.na(.x))
  )))

# 2. Convert all character columns to lowercase
library(stringr)
flights |>
  mutate(across(where(is.character), str_to_lower))

# 3. Winsorize every numeric column at the 1st/99th percentile
penguins |>
  mutate(across(where(is.numeric), ~ pmin(pmax(.x, quantile(.x, .01, na.rm = TRUE)),
                                          quantile(.x, .99, na.rm = TRUE))))

# 4. Per-group standardized scores for all numeric columns
penguins |>
  group_by(species) |>
  mutate(across(where(is.numeric), ~ (.x - mean(.x, na.rm = TRUE)) / sd(.x, na.rm = TRUE)))
```

## Gotchas

- **`across()` only works inside dplyr verbs** (`mutate`, `summarise`, `filter` via `if_all`/`if_any`). It is not a standalone loop.
- **The first argument must be a selection**, not a single bare column for a custom result — `across(dep_delay, mean)` is fine, but for one column just write `mean(dep_delay)`.
- **Named lists create many columns.** Two columns × three functions = six output columns. Check names.
- **Type consistency.** `mutate(across(..., round))` on an integer column still returns doubles in some cases; cast if needed.
- **`across(everything())` includes grouping columns** — which is usually fine in `summarise()` but can surprise you.
- **Performance:** `across()` is a loop in disguise. It is readable, not magically faster.

## `if_any()` and `if_all()` in `filter()`

Two companions make `across()` logic usable in `filter()`:

```r
# Keep rows where ANY selected column is missing
flights |> filter(if_any(c(dep_delay, arr_delay), is.na))

# Keep rows where ALL selected delay columns are present
flights |> filter(if_all(c(dep_delay, arr_delay), ~ !is.na(.x)))
```

This is far cleaner than chaining many `|` conditions.

## Practice

1. Summarise the mean of every numeric column in `penguins`, grouped by `species`.
2. For `flights`, compute mean and max for all columns containing `"delay"` in one `summarise()`.
3. Use `across()` in `mutate()` to convert every character column of `flights` to uppercase.
4. Add a column `n_missing` to `penguins` counting missing values per row across the numeric measurement columns, using `pick()`.
5. Use `if_any()` to keep rows of `flights` with a missing value in either `dep_time` or `arr_time`.

## Takeaways

- `across()` applies one function (or a list of functions) to many columns.
- `where(is.numeric)` is the most useful selector you will write.
- Named function lists create `column_function` outputs; `.names` customizes them.
- `pick()` handles multi-column inputs; `if_any()`/`if_all()` bring `across()` logic to `filter()`.

**Next:** [Lesson 11 — Counting](11-counting.md)
