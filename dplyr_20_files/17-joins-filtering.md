# Lesson 17 — Joins II: filtering joins and set operations

## The idea

Mutating joins **add columns**. Filtering joins **add no columns** — they keep or drop rows of the first table based on whether a match exists in the second. Set operations combine two tables with the same shape.

```r
semi_join(x, y)     # rows of x that HAVE a match in y
anti_join(x, y)     # rows of x that have NO match in y
```

```r
library(dplyr)
library(nycflights13)
```

These two verbs answer questions that are awkward with `filter()` and impossible with `%in%` when there are multiple keys.

## `semi_join()`: keep matching rows

*"Which flights were operated by planes whose manufacturer is Boeing?"*

```r
boeing_tails <- planes |>
  filter(manufacturer == "BOEING") |>
  pull(tailnum)

# With semi_join, no need to extract a vector
flights |>
  semi_join(planes |> filter(manufacturer == "BOEING"), by = "tailnum")
```

Key properties:

- Returns the columns of `x` only.
- Never duplicates rows in `x`, even if `y` has duplicate keys.
- Equivalent to `x |> filter(key %in% y$key)` for simple keys, but scales to multiple keys and reads better.

Multi-key semi join:

```r
# Flights on routes that appear in some "allowed" list
allowed <- tibble(origin = c("JFK", "LGA"), dest = c("BOS", "ORD"))
flights |> semi_join(allowed, by = c("origin", "dest"))
```

`%in%` cannot do that cleanly; `semi_join()` can.

## `anti_join()`: keep non-matching rows

This is the **diagnostic join**: "what is in x but not in y?"

```r
# Flights whose tailnum is not in the planes table
flights |>
  anti_join(planes, by = "tailnum") |>
  count(tailnum, sort = TRUE)

# Airports never used as a destination
airports |>
  anti_join(flights, by = c("faa" = "dest"))
```

`anti_join()` is how you audit a failed join. After `left_join(x, y)`, the rows with `NA` in a `y` column are exactly `anti_join(x, y)`:

```r
missing <- flights |> anti_join(planes, by = "tailnum")
nrow(missing)   # rows that will get NA seats after a left join
```

Use it to answer: *which keys are missing? Why? Is that expected?* Often it reveals a data-quality problem (typos, stale codes, whitespace) before it corrupts a downstream join.

## Filtering joins vs mutating joins

| Goal | Verb |
|------|------|
| Keep rows of `x` with a match | `semi_join()` |
| Drop rows of `x` without a match | `semi_join()` |
| Keep rows of `x` without a match | `anti_join()` |
| Add columns from `y` | `left_join()` etc. |

Use filtering joins when you only need the **existence** of a match, not the values.

## Set operations

These treat two tables as sets of rows. They require the **same columns** (same names, same order, compatible types):

```r
union(x, y)        # all unique rows from either
intersect(x, y)    # rows in both
setdiff(x, y)      # rows in x not in y
```

```r
a <- tibble(id = 1:3)
b <- tibble(id = 2:4)

union(a, b)        # 1, 2, 3, 4
intersect(a, b)    # 2, 3
setdiff(a, b)      # 1
```

All three **deduplicate** their output. If you need to keep duplicates, use `union_all(a, b)` or `bind_rows()`.

## `bind_rows()`: stack tables vertically

`bind_rows()` appends rows. Columns are matched **by name**; missing columns are filled with `NA`:

```r
q1 <- tibble(id = 1:2, sales = c(10, 20))
q2 <- tibble(id = 3:4, sales = c(30, 40))

bind_rows(q1, q2)
```

Different columns:

```r
q3 <- tibble(id = 5, revenue = 99)
bind_rows(q1, q3)
#> id 1..5; sales 10,20,NA,NA,NA; revenue NA,NA,NA,NA,99
```

`.id` adds a source label:

```r
bind_rows(q1 = q1, q2 = q2, .id = "quarter")
```

This is the standard way to combine monthly files, survey waves, or model outputs.

## `bind_cols()`: paste tables side by side

```r
bind_cols(tibble(a = 1:2), tibble(b = c("x", "y")))
```

**Danger:** `bind_cols()` matches by **position**, not key. If row order differs between the tables, you silently misalign values. Prefer a join unless you are certain the rows correspond one-to-one and in order.

## Combining in practice

```r
# Stack 12 monthly files
files <- list.files("data", pattern = "month.*csv", full.names = TRUE)
monthly <- files |>
  lapply(readr::read_csv) |>
  bind_rows(.id = "file")

# Or, with a named list:
bind_rows(jan = jan_df, feb = feb_df, .id = "month")
```

## `intersect()` for confirming joins

A nice trick: check that two tables share keys before joining.

```r
# How many tailnums in flights also appear in planes?
intersect(flights$tailnum, planes$tailnum) |> length()

# More idiomatically with dplyr:
flights |> distinct(tailnum) |> semi_join(planes, by = "tailnum") |> nrow()
```

## A complete audit workflow

```r
# 1. How many flights have a known aircraft?
nrow_matched <- flights |> semi_join(planes, by = "tailnum") |> nrow()

# 2. What is missing?
missing_planes <- flights |> anti_join(planes, by = "tailnum")

# 3. Summarize the gap
missing_planes |> count(carrier, sort = TRUE)
```

This three-step pattern — match, miss, summarize — is how professionals validate any join before trusting it.

## Gotchas

- **Filtering joins never add columns.** If you need `y`'s values, use a mutating join.
- **`semi_join` does not duplicate rows**, unlike a naive `left_join` + `distinct`.
- **Set operations dedupe.** Use `union_all()` to preserve duplicates.
- **`bind_rows()` aligns by name**, `bind_cols()` by position. Different rules, different risks.
- **Type mismatches** break set operations and binds; harmonize columns first.
- **`anti_join` with multiple keys** needs the same `by =` specification as a normal join.

## Practice

1. List flights whose destination is **not** in the `airports` table. Which destinations are missing?
2. Find aircraft in `planes` that never appear in `flights` (`anti_join` the other way).
3. Keep only flights operated by Airbus planes using `semi_join()`.
4. Stack two tibbles with different columns using `bind_rows()` and inspect the `NA`s.
5. Use `setdiff()` to find carriers present in `flights` but absent from `airlines`.
6. Explain when `semi_join()` is safer than `filter(key %in% ...)`.

## Takeaways

- `semi_join()` keeps matches, `anti_join()` keeps non-matches, and neither adds columns.
- `anti_join()` is the standard tool for auditing failed joins.
- `bind_rows()` stacks by name; `bind_cols()` lines up by position (risky).
- `union`/`intersect`/`setdiff` are set operations that deduplicate.

**Next:** [Lesson 18 — Window functions](18-window-functions.md)
