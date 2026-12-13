# Lesson 9 — `group_by()`: split-apply-combine

## The idea

`group_by()` does not change your data's values. It attaches a **grouping structure** so that the next verb operates *per group* instead of on the whole table.

```r
data |> group_by(column) |> verb(...)
```

Conceptually:

1. **Split** the data into pieces, one per group.
2. **Apply** the verb to each piece.
3. **Combine** the results back into one table.

This is the engine behind "per category" analysis: average delay per airline, mean mass per species, sales per region per month.

```r
library(dplyr)
library(nycflights13)

flights |> group_by(carrier)
#> # Groups:   carrier [16]
```

The printout shows `Groups: carrier [16]`. From here, verbs behave differently.

## `summarise()` + `group_by()` = one row per group

```r
flights |>
  group_by(carrier) |>
  summarise(
    n = n(),
    avg_delay = mean(dep_delay, na.rm = TRUE)
  )
#> # A tibble: 16 × 3
#>   carrier     n avg_delay
#>   <chr>   <int>     <dbl>
#> 1 9E      18460      10.9
#> 2 AA      32729       8.59
#> ...
```

The result is **one row per carrier**, not one row for the whole data. That is the whole point.

## Multiple grouping columns

```r
flights |>
  group_by(carrier, origin) |>
  summarise(n = n(), .groups = "drop")
```

Now the groups are all **combinations** that appear in the data: UA + EWR, UA + JFK, UA + LGA, and so on. Combinations with no rows simply do not appear (unless you use `count()` with `.drop = FALSE` or `complete()` from tidyr).

## Grouped `mutate()`: add, do not collapse

This is the distinction people miss. Grouped `mutate()` returns the **same rows**, but each value is computed within the group:

```r
flights |>
  group_by(carrier) |>
  mutate(
    carrier_avg = mean(dep_delay, na.rm = TRUE),
    vs_carrier  = dep_delay - carrier_avg
  ) |>
  select(carrier, dep_delay, carrier_avg, vs_carrier)
```

Every row keeps its identity; the summary is *broadcast* back to each row. This is how you compute:

- share of group total: `value / sum(value)`
- deviation from group mean: `value - mean(value)`
- within-group rank: `rank(value)`
- running total within group: `cumsum(value)`

```r
# Each flight's share of its carrier's total distance
flights |>
  group_by(carrier) |>
  mutate(share = distance / sum(distance)) |>
  select(carrier, distance, share)
```

## Grouped `filter()`: keep rows relative to their group

`filter()` also respects groups. The classic use is "keep the top row per group":

```r
flights |>
  group_by(carrier) |>
  filter(dep_delay == max(dep_delay, na.rm = TRUE)) |>
  select(carrier, dep_delay, dest)
```

Because `max()` is computed per group, each carrier keeps its own worst flight. (This is a bit finicky with ties and `NA`; `slice_max()` in Lesson 13 is cleaner.)

Another classic: keep groups with enough data.

```r
flights |>
  group_by(dest) |>
  filter(n() >= 1000) |>     # only busy destinations
  summarise(avg = mean(arr_delay, na.rm = TRUE))
```

`n()` inside a grouped `filter()` is the group size.

## Grouped `arrange()` and `slice()`

As of dplyr 1.1, `arrange()` ignores groups. To order *within* groups, use `arrange(..., .by_group = TRUE)` or `slice_*()`:

```r
# One row per carrier: the longest flight
flights |>
  group_by(carrier) |>
  slice_max(distance, n = 1) |>
  select(carrier, dest, distance)
```

## `.groups`: what happens to groups after `summarise()`

After a grouped `summarise()`, dplyr drops the **last** group by default. This enables progressive summarisation:

```r
flights |>
  group_by(carrier, origin) |>
  summarise(n = n(), .groups = "drop_last") |>   # still grouped by carrier
  summarise(total = sum(n))                       # one row per carrier
```

Options:

```r
summarise(..., .groups = "drop_last")  # default
summarise(..., .groups = "drop")       # remove all
summarise(..., .groups = "keep")       # keep all
```

Always set `.groups` explicitly in scripts you will share. It removes a "message" and makes intent visible.

## `ungroup()` and why it matters

Forgetting to `ungroup()` is a classic bug. Grouped state persists into later verbs:

```r
# BUG: the total is computed per carrier, not overall
flights |>
  group_by(carrier) |>
  mutate(share = distance / sum(distance)) |>
  summarise(total_distance = sum(distance))   # still grouped? summarise drops last group
```

The more dangerous case — a grouped result reused later:

```r
by_carrier <- flights |>
  group_by(carrier) |>
  summarise(n = n(), .groups = "keep")   # deliberately keep the group

# sum(n) is now the group's own total, which is just n -> every pct is 1
by_carrier |> mutate(pct = n / sum(n))

# Fix: drop the grouping before computing a share of the whole
by_carrier |> ungroup() |> mutate(pct = n / sum(n))
```

Rule: **`ungroup()` when you are done grouping**, especially before saving an object for reuse.

## `.by`: scoped grouping

Instead of `group_by()` → verb → `ungroup()`, use `.by` inside a single verb:

```r
flights |> summarise(avg = mean(dep_delay, na.rm = TRUE), .by = carrier)
flights |> mutate(avg = mean(dep_delay, na.rm = TRUE), .by = carrier)
flights |> filter(dep_delay == max(dep_delay, na.rm = TRUE), .by = carrier)
```

`.by` applies only to that call and leaves no lingering grouped state — safer and more concise. Use `group_by()` when you need grouping to persist across multiple verbs.

## Grouping by expressions

You can group by a computed value without first mutating:

```r
flights |>
  group_by(month = factor(month)) |>
  summarise(n = n())

# or
flights |> summarise(n = n(), .by = month)
```

Grouping by a derived column inside `group_by()` is common, but prefer `mutate()` first when you reuse it.

## A full example

*"For each carrier, what fraction of its flights are delayed more than 15 minutes, and how does that compare across origins?"*

```r
flights |>
  group_by(carrier, origin) |>
  summarise(
    n = n(),
    share_late = mean(dep_delay > 15, na.rm = TRUE),
    .groups = "drop"
  ) |>
  arrange(carrier, desc(share_late))
```

Every line does one job, and the grouping is explicit.

## Gotchas

- **Groups persist.** After `group_by()`, every verb is grouped until `ungroup()` or a `summarise()` that drops it.
- **`summarise()` drops the last group**, not all groups.
- **Grouped `mutate()` does not reduce rows.** If your row count changes, you used the wrong verb.
- **`n()` inside a summary is group size**, not total rows.
- **Empty groups** do not appear by default when grouping by a factor with unused levels; use `.drop = FALSE` if needed.
- **Grouping columns cannot be `select()`-ed away silently** — dplyr warns and keeps them.

## Practice

1. Compute the mean `arr_delay` per `origin`, sorted descending.
2. For each `carrier`, add a column giving each flight's delay rank within that carrier.
3. Keep only destinations with at least 500 flights, then compute their mean delay.
4. Compute, per `carrier`, the share of flights that are more than 60 minutes late.
5. Explain why `group_by(carrier) |> summarise(n = n(), .groups = "keep") |> mutate(p = n / sum(n))` makes every `p` equal 1, then fix it with `ungroup()`.

## Takeaways

- `group_by()` = split–apply–combine; it changes behavior, not values.
- `summarise()` collapses to one row per group; `mutate()` broadcasts back to all rows.
- `summarise()` drops the last group by default; control it with `.groups`.
- `ungroup()` when finished, or use `.by` for one-shot grouping.

**Next:** [Lesson 10 — `across()`](10-across.md)
