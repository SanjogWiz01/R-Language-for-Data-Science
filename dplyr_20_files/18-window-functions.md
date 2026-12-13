# Lesson 18 — Window functions and ranking

## The idea

A **window function** looks at a set of related rows (a "window") and returns one value **per row**, instead of collapsing to one value per group. This is what lets you compute "this flight vs. the previous flight," "running total," or "rank within group."

In dplyr, window functions shine inside `mutate()`:

```r
data |> group_by(g) |> mutate(new = window_fn(x))
```

```r
library(dplyr)
library(nycflights13)
```

If `summarise()` answers "what is the group's average?", window functions answer "where does this row sit relative to its group?"

## Offsets: `lag()` and `lead()`

`lag(x)` gives the **previous** value; `lead(x)` gives the **next** one.

```r
tb <- tibble(day = 1:5, sales = c(10, 12, 9, 15, 20))
tb |> mutate(prev = lag(sales), next = lead(sales))
#> prev: NA, 10, 12, 9, 15
#> next: 12, 9, 15, 20, NA
```

Use them to compute change and growth:

```r
tb |>
  mutate(
    change = sales - lag(sales),
    pct_change = (sales - lag(sales)) / lag(sales)
  )
```

`lag()` takes `n` and `order_by` / `default`:

```r
tb |> mutate(prev2 = lag(sales, n = 2, default = 0))
```

## Ordering matters

`lag()` uses the **current row order**. Always `arrange()` first, or pass `order_by`:

```r
flights |>
  arrange(tailnum, year, month, day, dep_time) |>
  group_by(tailnum) |>
  mutate(prev_flight_delay = lag(dep_delay)) |>
  select(tailnum, dep_delay, prev_flight_delay)
```

Without sorting, "previous" is meaningless. This is the number one window-function bug.

## Cumulative aggregates

These keep the same number of rows and accumulate as they go:

```r
tb |> mutate(running_total = cumsum(sales))
#> 10, 22, 31, 46, 66

tb |> mutate(running_max = cummax(sales))
#> 10, 12, 12, 15, 20

tb |> mutate(rolling_avg = cummean(sales))
```

Grouped, they restart per group:

```r
flights |>
  count(carrier, month) |>
  group_by(carrier) |>
  mutate(running_flights = cumsum(n)) |>
  select(carrier, month, n, running_flights)
```

## Ranking functions

These assign a rank to each row, and they differ in how they treat **ties**:

```r
x <- c(10, 20, 20, 30)

row_number(x)   # 1, 2, 3, 4   (ties broken by position; never ties)
min_rank(x)     # 1, 2, 2, 4   (ties share rank, gap after)
dense_rank(x)   # 1, 2, 2, 3   (ties share rank, no gap)
percent_rank(x) # 0, 1/3, 1/3, 1
cume_dist(x)    # 0.25, 0.75, 0.75, 1
ntile(x, 2)     # 1, 1, 2, 2   (split into buckets)
```

Which to use?

| Function | Behavior | Use for |
|----------|----------|---------|
| `row_number()` | unique 1..n, no ties | row IDs, "top 1 per group" |
| `min_rank()` | ties share, gaps | "Olympic" ranking |
| `dense_rank()` | ties share, no gaps | dense category ranks |
| `percent_rank()` | (rank-1)/(n-1) | percentile position |
| `cume_dist()` | proportion ≤ value | empirical CDF |
| `ntile()` | n roughly equal buckets | deciles, quartiles |

```r
flights |>
  filter(!is.na(dep_delay)) |>
  group_by(carrier) |>
  mutate(rank_in_carrier = row_number(desc(dep_delay))) |>
  filter(rank_in_carrier <= 3) |>
  select(carrier, flight, dep_delay, rank_in_carrier)
```

That returns the 3 worst delays per carrier without a join or a second summarise.

## `ntile()`: flexible bucketing

`ntile(x, n)` splits the values into `n` buckets of roughly equal size:

```r
flights |>
  mutate(delay_decile = ntile(dep_delay, 10)) |>
  count(delay_decile)
```

For quartiles, `ntile(x, 4)`; for deciles, `ntile(x, 10)`. It handles ties by assigning all tied values to the same bucket when possible, so bucket sizes can differ slightly.

## Window functions for "share of group"

The classic proportion-within-group, no join needed:

```r
flights |>
  count(carrier, dest) |>
  group_by(carrier) |>
  mutate(share = n / sum(n)) |>
  arrange(carrier, desc(share))
```

`sum(n)` is a window aggregate — it returns the group total on every row.

## Window functions vs `summarise()`

```r
# One row per carrier (collapses)
flights |> group_by(carrier) |> summarise(total = n())

# Every flight, plus its carrier's total (broadcasts)
flights |> group_by(carrier) |> mutate(total = n())
```

Both use `n()`, but `mutate()` keeps all rows. This is the entire conceptual difference between a group aggregate and a window function.

## Rolling windows by hand

dplyr has no built-in rolling mean, but you can build one:

```r
# 3-month rolling average of monthly flight counts
flights |>
  count(month) |>
  mutate(rolling_3 = (n + lag(n) + lag(n, 2)) / 3)
```

For serious time-series work, use `slider::slide_dbl()` or `zoo::rollmean()`. The dplyr window functions give you the building blocks.

## Practical recipes

```r
# 1. Days since a plane's previous flight (needs a real date)
flights |>
  mutate(date = as.Date(paste(year, month, day, sep = "-"))) |>
  arrange(tailnum, date) |>
  group_by(tailnum) |>
  mutate(days_since = as.numeric(date - lag(date)))

# 2. Percent of monthly traffic achieved by mid-month
flights |>
  count(month, day) |>
  group_by(month) |>
  mutate(cum_share = cumsum(n) / sum(n))

# 3. Rank destinations by traffic within each origin
flights |>
  count(origin, dest, sort = TRUE) |>
  group_by(origin) |>
  mutate(rank = dense_rank(desc(n))) |>
  filter(rank <= 3)
```

## Gotchas

- **Order is everything.** `lag()` without `arrange()` is a silent bug.
- **`NA` propagates** — the first `lag()` is always `NA` (use `default =`).
- **Ranking functions need a numeric/integer input**, not a factor, unless you rank explicitly.
- **`row_number()` never ties**; `min_rank()` does. Choose based on whether ties should share a rank.
- **Grouped `mutate` with window functions keeps all rows.** If row count shrinks, something else is wrong.
- **`lag()` on grouped data** respects groups, so the first row of each group gets `NA`.

## Practice

1. For each carrier, compute the change in `dep_delay` from one flight to the next (sort by date/time first).
2. Compute a running total of flights per month across the whole year.
3. Rank airlines by average delay (highest first) and show the top 3 using `dense_rank()`.
4. Bucket flight distances into quartiles with `ntile()` and compute the mean delay per quartile.
5. Compute each destination's share of its origin's flights using `mutate(share = n / sum(n))`.
6. Explain the difference between `min_rank()` and `dense_rank()` with `c(10, 20, 20, 30)`.

## Takeaways

- Window functions return a value per row, not one per group.
- `lag`/`lead` compare adjacent rows; cumulative functions build running totals.
- Ranking functions differ only in tie handling — pick deliberately.
- Always `arrange()` and usually `group_by()` before a window function.

**Next:** [Lesson 19 — Reshaping with tidyr](19-reshaping.md)
