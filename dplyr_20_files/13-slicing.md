# Lesson 13 — Slicing rows: `slice_*()`

## The idea

`slice()` selects rows by **position**, not by a logical condition. The `slice_*()` family adds targeted shortcuts for the rows people actually want: first, last, biggest, smallest, random.

```r
slice(data, 1)          # row 1
slice(data, 1:5)        # rows 1 to 5
slice(data, c(1, 10))   # rows 1 and 10
slice(data, -1)         # all but row 1
```

```r
library(dplyr)
library(nycflights13)

flights |> slice(1:3)
```

## `slice_head()` and `slice_tail()`

```r
flights |> slice_head(n = 5)     # first 5 rows
flights |> slice_tail(n = 5)     # last 5 rows
```

These respect the current row order, so combine them with `arrange()`:

```r
# 5 most delayed flights
flights |>
  arrange(desc(dep_delay)) |>
  slice_head(n = 5)

# same, more directly
flights |> slice_max(dep_delay, n = 5)
```

Also useful: `slice_head(prop = 0.1)` takes 10% of rows instead of a fixed count.

```r
flights |> slice_head(prop = 0.05)   # first 5% of rows
```

## `slice_max()` and `slice_min()`

These sort internally, so you do not need `arrange()` first:

```r
flights |> slice_max(distance, n = 5)    # 5 longest flights
flights |> slice_min(dep_delay, n = 5)   # 5 earliest departures
```

Key arguments:

- `n` — how many rows (default 1).
- `with_ties = TRUE` (default) — keep all rows tied at the cutoff; set `FALSE` for exactly `n`.
- `na_rm = FALSE` (default) — whether to drop missing values before slicing. Set `na_rm = TRUE` or you may get `NA` selected.

```r
flights |> slice_max(dep_delay, n = 3, with_ties = FALSE, na_rm = TRUE)
```

### Per group

The real power is with `group_by()`:

```r
# Longest flight per carrier
flights |>
  group_by(carrier) |>
  slice_max(distance, n = 1, with_ties = FALSE) |>
  select(carrier, dest, distance)

# Top 2 busiest destinations per origin
flights |>
  count(origin, dest, sort = TRUE) |>
  group_by(origin) |>
  slice_max(n, n = 2)
```

This "top N per group" pattern is one of the most frequent asks in analytics, and `slice_max()` is the clean answer.

## `slice_sample()`

Random rows, for spot checks, bootstrapping, or train/test splits:

```r
# 5 random flights
flights |> slice_sample(n = 5)

# 10% random sample
flights |> slice_sample(prop = 0.10)

# sample with replacement (for bootstrap)
flights |> slice_sample(n = 1000, replace = TRUE)
```

Set a seed for reproducibility:

```r
set.seed(2024)
flights |> slice_sample(n = 100)
```

`slice_sample()` also works per group — great for balanced samples:

```r
# 5 random flights per carrier
flights |> group_by(carrier) |> slice_sample(n = 5)
```

## `slice()` with computed positions

`slice()` accepts any integer vector, including computed ones:

```r
# Every 100th row
flights |> slice(seq(1, n(), by = 100))

# Rows around the middle
flights |> slice((n() %/% 2) + (-2:2))
```

Within groups:

```r
# Second row of each carrier group (after sorting)
flights |>
  arrange(carrier, dep_time) |>
  group_by(carrier) |>
  slice(2)
```

## `slice_*()` vs `filter()`: which to use?

| Question | Use |
|----------|-----|
| "Rows where delay > 60" | `filter()` |
| "The 5 most delayed rows" | `slice_max()` |
| "The first 3 rows" | `slice_head()` |
| "A random 10%" | `slice_sample()` |
| "Every row except the first" | `slice(-1)` |

Rule: **condition → `filter()`, rank/position → `slice_*()`.**

`slice_max(x, n = 1)` and `filter(x == max(x))` agree on the top value but differ on ties and `NA` handling, and `slice_max()` lets you ask for "top 5" trivially.

## The older `top_n()`

You may see `top_n()` in older code:

```r
flights |> top_n(5, dep_delay)     # superseded
```

Prefer `slice_max(dep_delay, n = 5)`. `top_n()` is superseded and its `NA`/tie behavior is less predictable.

## Row numbers and rank-like slicing

If you need an explicit row number, add it with `mutate()` or use a window function:

```r
flights |>
  arrange(desc(dep_delay)) |>
  mutate(rank = row_number()) |>
  slice(1:10)
```

(Lesson 18 covers `row_number()` in depth.)

## Gotchas

- **Position is relative to current order.** `slice(1)` after an `arrange()` is not the same as before it.
- **`NA` handling** in `slice_max()`/`slice_min()` defaults to keeping `NA`s eligible. Use `na_rm = TRUE` when they should be excluded.
- **Ties can return more than `n` rows.** Set `with_ties = FALSE` when you truly need exactly `n`.
- **`slice_sample()` is random.** Always `set.seed()` in reproducible work.
- **Negative indices** drop rows: `slice(-1)` removes the first row. Do not mix positive and negative in one call.
- **`slice()` is not `filter()`.** It does not evaluate conditions.

## Practice

1. Get the 3 flights with the earliest `dep_time` (ignore `NA`).
2. For each `origin`, return the 2 destinations with the most flights.
3. Take a reproducible random sample of 200 flights and compute their mean distance.
4. Return the last row of `flights` per `carrier` after sorting by date.
5. Explain the difference in output between `slice_max(dep_delay, n = 1)` and `filter(dep_delay == max(dep_delay, na.rm = TRUE))` when there are ties and `NA`s.

## Takeaways

- `slice()` picks rows by position; `slice_head/tail` are the ends.
- `slice_max()`/`slice_min()` are the idiomatic "top N", especially with `group_by()`.
- `slice_sample()` gives reproducible random samples with `set.seed()`.
- Use `filter()` for conditions, `slice_*()` for rank and position.

**Next:** [Lesson 14 — Column management](14-column-management.md)
