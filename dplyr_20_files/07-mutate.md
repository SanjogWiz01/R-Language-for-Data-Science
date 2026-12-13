# Lesson 7 — `mutate()`: creating columns

## The idea

`mutate()` adds new columns or overwrites existing ones. It keeps every row and every existing column (unless you tell it otherwise).

```r
mutate(data, new_column = expression)
```

```r
library(dplyr)
library(nycflights13)

flights |>
  mutate(speed_mph = distance / (air_time / 60)) |>
  select(flight, distance, air_time, speed_mph)
```

Each expression is evaluated **for the whole column at once** (vectorized), not row by row. That is why it is fast and why you rarely need loops.

## Vectorized thinking

This is the most important concept in `mutate()`. In R, arithmetic works element-wise:

```r
tibble(x = 1:5) |> mutate(y = x * 2, z = y + x)
#> x=1..5, y=2,4,6,8,10, z=3,6,9,12,15
```

You write `x * 2`, not "for each row, multiply." R recycles scalars and matches vectors positionally. This is why R code is short.

A new column can reference columns created **earlier in the same `mutate()` call**:

```r
flights |>
  mutate(
    air_hours = air_time / 60,
    speed_mph = distance / air_hours   # uses air_hours from just above
  )
```

Order matters. Referencing a column created *later* in the same call fails.

## A tiny worked example

```r
# Average speed in miles per hour, plus a delay category
flights |>
  mutate(
    speed_mph = distance / (air_time / 60),
    delayed   = dep_delay > 15,
    delay_cat = case_when(
      is.na(dep_delay) ~ "missing",
      dep_delay < 0    ~ "early",
      dep_delay == 0   ~ "on time",
      dep_delay <= 15  ~ "small",
      dep_delay <= 60  ~ "medium",
      TRUE             ~ "large"
    )
  ) |>
  select(flight, speed_mph, delayed, delay_cat)
```

## Overwriting and removing columns

```r
# overwrite
flights |> mutate(distance = distance * 1.609)   # miles -> km

# set to NULL to drop
flights |> mutate(distance = NULL)

# drop several
flights |> mutate(year = NULL, month = NULL)
```

To remove many columns, `select(-...)` is usually clearer. `mutate(x = NULL)` is handy when the drop is conditional or computed.

## Controlling placement: `.before`, `.after`, `.keep`

By default new columns go at the end. You can place them:

```r
flights |>
  mutate(speed_mph = distance / (air_time / 60), .after = distance) |>
  select(flight, distance, speed_mph)

flights |>
  mutate(speed_mph = distance / (air_time / 60), .before = 1)  # very first
```

`.keep` decides which columns survive:

```r
# keep only the columns used or created
flights |> mutate(speed_mph = distance / (air_time / 60), .keep = "used")

# keep everything except the columns used
flights |> mutate(speed_mph = distance / (air_time / 60), .keep = "unused")

# keep only the new columns
flights |> mutate(speed_mph = distance / (air_time / 60), .keep = "none")
```

`.keep` values: `"all"` (default), `"used"`, `"unused"`, `"none"`. Use `"used"` when you compute a derived column and want a clean output table.

## Conditional logic: `if_else()` and `case_when()`

Base `ifelse()` is vectorized but **type-loose** (it can silently coerce). dplyr's `if_else()` is stricter and typed:

```r
flights |>
  mutate(
    late = if_else(dep_delay > 15, "late", "ok"),          # TRUE/FALSE -> text
    late_na_safe = if_else(dep_delay > 15, "late", "ok", missing = "unknown")
  ) |>
  select(dep_delay, late, late_na_safe)
```

Notice `missing =`: `if_else()` needs it when the condition can be `NA`, otherwise you get `NA` in the output.

For more than two branches, `case_when()` is the tool:

```r
flights |>
  mutate(
    distance_band = case_when(
      distance < 500  ~ "short",
      distance < 1500 ~ "medium",
      distance < 3000 ~ "long",
      TRUE            ~ "ultra"
    )
  )
```

Rules of `case_when()`:

- **First match wins.** Order from most specific to least.
- **Use `TRUE ~` as the catch-all.** Without it, unmatched rows become `NA`.
- **All right-hand sides must share a type** (all character or all numeric).
- **`NA` on the left makes that row `NA`** unless a later condition catches it.

```r
# numeric output
flights |>
  mutate(weight = case_when(
    distance < 500 ~ 1,
    distance < 1500 ~ 2,
    TRUE ~ 3
  ))
```

## `na_if()` and missing values

```r
# Turn a sentinel like "N/A" or 0 into NA
flights |>
  mutate(dep_delay = na_if(dep_delay, 0))

# Replace NA with a default
flights |>
  mutate(dep_delay = coalesce(dep_delay, 0))

# Recycle the first non-missing across columns
tibble(a = c(1, NA), b = c(9, 5)) |> mutate(first_ok = coalesce(a, b))
```

`coalesce()` returns the first non-`NA` value across its arguments — the tidyverse equivalent of "fill down."

## Useful helper functions inside `mutate()`

```r
# Numbers
flights |> mutate(log_dist = log(distance), rank_delay = min_rank(dep_delay))

# Strings (stringr)
library(stringr)
flights |> mutate(
  dest_lower = str_to_lower(dest),
  dest_len   = str_length(dest)
)

# Dates (lubridate)
library(lubridate)
flights |> mutate(date = make_date(year, month, day), weekday = wday(date, label = TRUE))
```

## Grouped `mutate()`

`mutate()` respects groups from `group_by()`. This is how you compute "share of group total" or "deviation from group mean":

```r
flights |>
  group_by(carrier) |>
  mutate(avg_carrier_delay = mean(dep_delay, na.rm = TRUE),
         vs_avg = dep_delay - avg_carrier_delay) |>
  select(carrier, dep_delay, avg_carrier_delay, vs_avg)
```

The new column has the **same number of rows** — grouped mutate broadcasts one group-level value back to every row in that group. (Grouped `summarise()` collapses; grouped `mutate()` does not. Lesson 9.)

## Gotchas

- **Length:** the expression must return length 1 or `nrow(data)`.
- **`ifelse` vs `if_else`:** prefer `if_else()` for type safety.
- **`case_when` without `TRUE ~`** silently creates `NA`s.
- **Column creation order** matters within one `mutate()`.
- **Grouped mutate changes results.** If a result looks "recycled," check `group_by()`.
- **Do not use `$` inside dplyr verbs.** `mutate(df, y = df$x)` is fragile; write `mutate(df, y = x)`.

## Practice

1. Add `speed_mph` to `flights`, keep only rows where it is defined, and show the 5 fastest.
2. Create `dep_hour = dep_time %/% 100` and `dep_min = dep_time %% 100`. (Think about how `517` splits.)
3. Make a `season` column from `month`: Dec–Feb winter, Mar–May spring, Jun–Aug summer, Sep–Nov autumn. Use `case_when()`.
4. For `penguins`, compute `body_mass_kg = body_mass_g / 1000` and place it right after `body_mass_g`.
5. Compute each penguin's deviation from its species' mean body mass, using `group_by()` + `mutate()`.

## Takeaways

- `mutate()` is vectorized: expressions apply to whole columns, not rows.
- `if_else()` for two branches, `case_when()` for many; always plan the `NA` case.
- `.before`/`.after`/`.keep` control layout and column retention.
- Grouped `mutate()` adds a column without collapsing rows — a superpower.

**Next:** [Lesson 8 — `summarise()`](08-summarise.md)
