# Lesson 11 — Counting: `count()`, `tally()`, and friends

## The idea

Counting is the most common data operation in the world, so dplyr gives it its own shortcuts. Instead of the three-step `group_by()` → `summarise(n = n())` → `ungroup()`, you write `count()`.

```r
count(data, column)
```

It is literally a shortcut for:

```r
data |> group_by(column) |> summarise(n = n(), .groups = "drop")
```

```r
library(dplyr)
library(nycflights13)

flights |> count(carrier)
#> # A tibble: 16 × 2
#>   carrier     n
#>   <chr>   <int>
#> 1 9E      18460
#> 2 AA      32729
#> ...
```

The result column is called `n` by default. Rename it with `name =`:

```r
flights |> count(carrier, name = "n_flights")
```

## Counting combinations

Pass several columns to count each unique combination:

```r
flights |> count(origin, dest)
#> EWR → BOS: 1234, JFK → LAX: 4567, ...
```

This is the fastest way to answer "how many of each?" for one or more categories.

## Sorting counts

`count()` has a `sort` argument:

```r
flights |> count(dest, sort = TRUE)   # biggest counts first
```

Equivalent to adding `arrange(desc(n))`. Add `head()` or `slice_head()` for a top-N:

```r
flights |>
  count(dest, sort = TRUE) |>
  slice_head(n = 10)
```

## `count()` and weights

Sometimes each row represents more than one unit (e.g., a row is a group of 5 people). Use `wt`:

```r
# pretend each flight represents "distance" worth of counts
flights |> count(carrier, wt = distance)
```

This sums `distance` per carrier instead of counting rows. It works on any numeric column.

## `tally()`: count after grouping or filtering

`tally()` counts without adding a grouping column. It is the natural follow-up to `group_by()` or `filter()`:

```r
flights |> group_by(carrier) |> tally()

flights |> filter(month == 1) |> tally()   # how many January flights?
```

With weights:

```r
flights |> group_by(carrier) |> tally(wt = distance)
```

`tally()` is what `summarise(n = n())` does, in one word.

## `add_count()` / `add_tally()`: keep the rows

`count()` collapses. Sometimes you want the original rows **plus** the group count as a column — for filtering or computing proportions.

```r
flights |>
  add_count(carrier, name = "carrier_flights") |>
  select(carrier, carrier_flights, flight)
```

Now every row carries its carrier's total. Great for "keep groups with more than N rows" or "share of carrier":

```r
# Keep only carriers with more than 10,000 flights
flights |>
  add_count(carrier) |>
  filter(n > 10000) |>
  count(carrier)   # verify

# Share of each destination within its origin
flights |>
  add_count(origin, dest, name = "route_n") |>
  add_count(origin, name = "origin_n") |>
  mutate(share = route_n / origin_n) |>
  distinct(origin, dest, share)
```

`add_tally()` is the ungrouped version:

```r
flights |> filter(month == 12) |> add_tally()
```

## `n_distinct()`: unique counts

Counting rows and counting unique values are different questions:

```r
flights |> summarise(
  rows        = n(),                    # 336,776
  carriers    = n_distinct(carrier),    # 16
  destinations= n_distinct(dest),       # 105
  routes      = n_distinct(origin, dest) # unique origin-dest pairs
)
```

`n_distinct()` accepts multiple columns and counts unique **combinations**.

Inside `count()` you can also count distinct by combining with `summarise()`:

```r
flights |>
  group_by(origin) |>
  summarise(unique_dest = n_distinct(dest))
```

## Counting missing values

`count()` treats `NA` as its own category, which is useful for auditing:

```r
flights |> count(is.na(dep_delay))
#> FALSE: 328521, TRUE: 8255

# Named version
flights |> count(missing_delay = is.na(dep_delay))
```

This is often more informative than `sum(is.na(x))` because you see the split.

## `count()` and factors

When counting a factor with unused levels, zero-count levels are dropped by default. Keep them:

```r
library(palmerpenguins)
penguins |> count(species)
```

If you need zero rows for unused levels, that is a `tidyr::complete()` job — out of scope here, but worth knowing the name.

## Common patterns

```r
# 1. Top 5 busiest destinations
flights |> count(dest, sort = TRUE) |> slice_head(n = 5)

# 2. Flights per month, as a proportion
flights |>
  count(month) |>
  mutate(share = n / sum(n))

# 3. Carriers serving each origin
flights |> count(origin, carrier)

# 4. How many distinct planes flew each carrier
flights |> group_by(carrier) |> summarise(planes = n_distinct(tailnum))

# 5. The most common route
flights |> count(origin, dest, sort = TRUE) |> slice_head(n = 1)
```

## Gotchas

- **`count()` drops groups** at the end (unlike a raw `group_by()`).
- **`n` is a reserved output name** — if you already have a column called `n`, pass `name =`.
- **`wt` changes the meaning** from "number of rows" to "sum of a column." Label it clearly.
- **`add_count()` adds a column, `count()` returns a new table.** Mixing them up is common.
- **`n_distinct()` counts `NA` as a value by default** (`na.rm = FALSE`); pass `na.rm = TRUE` to exclude missing values.

```r
n_distinct(c(1, 2, NA))                # 3 (NA counts)
n_distinct(c(1, 2, NA), na.rm = TRUE)  # 2
```

## Practice

1. Count flights per `origin`. Which airport is busiest?
2. Count flights per `carrier` and `month`, then find the largest carrier-month combination.
3. Add a column to `flights` giving each row's destination count, then keep destinations with fewer than 100 flights.
4. How many distinct aircraft (`tailnum`) operated for `"UA"`?
5. Compute the share of flights per month using `count()` + `mutate()`.
6. Use `count()` on `is.na(arr_delay)` to see how many arrival delays are missing.

## Takeaways

- `count()` is `group_by()` + `summarise(n = n())` in one call; `sort = TRUE` orders it.
- `add_count()` keeps rows so you can filter or compute proportions.
- `tally()` counts within the current grouping; `n_distinct()` counts unique values.
- `wt` turns counts into weighted sums — powerful, but label the result.

**Next:** [Lesson 12 — `distinct()`](12-distinct.md)
