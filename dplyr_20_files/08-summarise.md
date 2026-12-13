# Lesson 8 — `summarise()`: reducing to facts

## The idea

`mutate()` keeps every row. `summarise()` **collapses** many rows into one. Each expression must return a single value (length 1).

```r
summarise(data, avg = mean(x), n = n())
```

```r
library(dplyr)
library(nycflights13)

flights |>
  summarise(
    n_flights  = n(),
    avg_delay  = mean(dep_delay, na.rm = TRUE),
    max_delay  = max(dep_delay, na.rm = TRUE)
  )
#> # A tibble: 1 × 3
#>   n_flights avg_delay max_delay
#>       <int>     <dbl>     <dbl>
#> 1    336776      12.6      1301
```

One row out, no matter how many rows went in.

## `n()` and counting

`n()` returns the number of rows in the current group (or whole table). It takes no arguments.

```r
flights |> summarise(total = n())
```

`n_distinct()` counts unique values:

```r
flights |> summarise(n_carriers = n_distinct(carrier), n_routes = n_distinct(origin, dest))
```

## The `na.rm` decision

Almost every summary function returns `NA` if **any** input is `NA`:

```r
mean(c(1, 2, NA))            # NA
mean(c(1, 2, NA), na.rm = TRUE)  # 1.5
```

So decide explicitly: do missing values mean "unknown" (drop with `na.rm = TRUE`) or "zero"? Document the choice. A common mistake is reporting a mean of `NA` because one row was missing.

```r
flights |>
  summarise(
    avg_delay_all   = mean(dep_delay),
    avg_delay_known = mean(dep_delay, na.rm = TRUE),
    n_missing       = sum(is.na(dep_delay))
  )
```

Always pair a `na.rm = TRUE` mean with an `n_missing` count, so readers know what was dropped.

## Many summaries at once

```r
flights |>
  summarise(
    n          = n(),
    n_missing  = sum(is.na(dep_delay)),
    mean_delay = mean(dep_delay, na.rm = TRUE),
    median_delay = median(dep_delay, na.rm = TRUE),
    sd_delay   = sd(dep_delay, na.rm = TRUE),
    p90_delay  = quantile(dep_delay, 0.9, na.rm = TRUE),
    max_delay  = max(dep_delay, na.rm = TRUE)
  )
```

When summarising, report **shape and spread**, not just the mean. Mean alone hides the story (delays are heavily skewed).

## Summaries with grouped data

Alone, `summarise()` gives one row. With `group_by()`, it gives **one row per group** — the split-apply-combine pattern:

```r
flights |>
  group_by(carrier) |>
  summarise(n = n(), avg_delay = mean(dep_delay, na.rm = TRUE)) |>
  arrange(desc(avg_delay))
```

This is the single most useful pattern in all of data analysis: *group, then reduce.*

## Summary functions you should know

| Function | Returns |
|----------|---------|
| `n()` | row count |
| `n_distinct(x)` | unique count |
| `sum(x)`, `mean(x)` | total, average |
| `median(x)` | middle value |
| `sd(x)`, `IQR(x)`, `mad(x)` | spread |
| `min(x)`, `max(x)` | extremes |
| `quantile(x, p)` | percentile |
| `first(x)`, `last(x)`, `nth(x, k)` | position-based |
| `any(x)`, `all(x)` | logical reductions |
| `sum(is.na(x))` | missing count |

```r
# Share of late flights
flights |>
  summarise(share_late = mean(dep_delay > 15, na.rm = TRUE))
```

Logical summaries are powerful: `mean(condition)` gives a **proportion** because `TRUE` is 1 and `FALSE` is 0.

## Summarising dates and categories

```r
# First and last flight date
flights |>
  mutate(date = as.Date(paste(year, month, day, sep = "-"))) |>
  summarise(first_day = min(date), last_day = max(date))

# Most common destination (a mode)
flights |>
  count(dest) |>
  arrange(desc(n)) |>
  slice_head(n = 1)
```

There is no built-in `mode()`; the `count()` + `slice` pattern (Lessons 11, 13) is the idiomatic answer.

## `summarise()` drops the last group

After a grouped `summarise()`, dplyr removes the **last** grouping level by default. This is deliberate — it lets you summarise again at a coarser level.

```r
flights |>
  group_by(carrier, origin) |>
  summarise(n = n(), .groups = "drop_last") |>   # default
  summarise(total = sum(n))                       # now grouped only by carrier
```

Control it with `.groups`:

- `"drop_last"` (default) — remove the outermost (last) group.
- `"drop"` — remove all groups.
- `"keep"` — keep all groups.
- `"rowwise"` — convert to one row per row (rare).

## Listing columns: `.by` instead of `group_by()`

Modern dplyr lets you group **within** a verb, avoiding a separate `group_by()`/`ungroup()`:

```r
flights |>
  summarise(avg = mean(dep_delay, na.rm = TRUE), .by = carrier)

# multiple grouping columns
flights |>
  summarise(n = n(), .by = c(carrier, origin))
```

This is often cleaner because the grouping is scoped to that one verb. `group_by()` still matters when you want grouping to persist across several steps.

## Gotchas

- **Every summary expression must return length 1.** `summarise(x = dep_delay)` errors.
- **`NA` propagates** unless `na.rm = TRUE`.
- **`n()` takes no arguments** — `n(dep_delay)` is wrong.
- **Summaries are evaluated in order.** A later expression can reuse an earlier one (`summarise(n = n(), twice = n * 2)`), but this is not portable to database backends — keep summaries independent when in doubt.
- **Grouped vs ungrouped** changes the output shape entirely. If you get one row when you expected many, check `group_by()`.
- **Do not lose groups accidentally** with `.groups = "drop"` if you plan to summarise again.

## Practice

1. Compute the number of flights, number of distinct destinations, and mean distance for the whole dataset.
2. Compute the mean and median `dep_delay` for each `origin`, with missing counts.
3. Find the proportion of flights that arrived early (`arr_delay < 0`) across the whole dataset.
4. For `penguins`, compute mean and SD of `body_mass_g` per `species`, dropping `NA`.
5. Use `.by` to compute the max `dep_delay` per `carrier` in a single `summarise()` call.

## Takeaways

- `summarise()` reduces many rows to one per group — the "apply-combine" step.
- Always choose `na.rm` deliberately and report missing counts alongside.
- `mean(condition)` gives a proportion; logical summaries are everywhere.
- `.by` scopes grouping to one verb; `group_by()` persists across many.

**Next:** [Lesson 9 — `group_by()`](09-group-by.md)
