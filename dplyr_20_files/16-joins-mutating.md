# Lesson 16 — Joins I: mutating joins

## The idea

Real analysis almost always needs more than one table. `flights` knows the **carrier code**, but not the airline's **name**; it knows the **destination code**, but not the city or coordinates. Joins combine tables by matching rows on a **key**.

A mutating join adds columns from a second table to the first. There are four:

| Join | Keeps rows from… |
|------|------------------|
| `left_join(x, y)` | all of `x` (fill `y` columns with `NA` when no match) |
| `right_join(x, y)` | all of `y` |
| `inner_join(x, y)` | only rows with a match in both |
| `full_join(x, y)` | all rows from both |

```r
library(dplyr)
library(nycflights13)

flights |> left_join(airlines, by = "carrier")
```

`airlines` has `carrier` and `name`. After the join, every flight keeps all its rows and gains the carrier's `name`. `left_join()` is the default workhorse because it **never loses rows from your primary table**.

## Setting up: the nycflights13 tables

```r
airlines   # carrier, name
airports   # faa, name, lat, lon, alt, tz, dst
planes     # tailnum, year, type, manufacturer, model, engines, seats, ...
weather    # origin, year, month, day, hour, temp, wind_speed, precip, ...
```

They are designed to join to `flights`:

```r
flights |> left_join(airlines, by = "carrier")                      # same name key
flights |> left_join(planes,   by = "tailnum")                      # same name key
flights |> left_join(airports, by = c("dest" = "faa"))              # different names
flights |> left_join(weather,  by = c("origin", "year", "month", "day", "hour"))
```

## Keys: `by`

### Same-name keys

```r
left_join(flights, airlines, by = "carrier")
```

### Different-name keys

Use a named character vector, `c("x_col" = "y_col")`:

```r
flights |>
  left_join(airports, by = c("dest" = "faa")) |>
  select(dest, name, lat, lon)
```

### Multiple keys

```r
flights |>
  left_join(weather, by = c("origin", "year", "month", "day", "hour"))
```

All key columns must match for a row to join.

### Letting dplyr guess

`by = NULL` (the default) joins on **all columns with the same name**. This is convenient and dangerous: if both tables have an unrelated `year` column, it becomes a key.

```r
left_join(flights, planes)   # joins only on tailnum? or also year? Check!
#> Joining with `by = join_by(tailnum, year)`
```

Always read that message. Prefer explicit `by =` in serious code.

## What happens when there is no match

A `left_join()` keeps the flight but fills `planes` columns with `NA` when `tailnum` is unknown or missing:

```r
flights |>
  left_join(planes, by = "tailnum") |>
  summarise(matched = mean(!is.na(seats)))
#> about 0.97 — some tailnums do not appear in planes
```

This `NA` fill is the correct signal: "we have the flight, but not the aircraft details." Do not silently replace it with 0.

## The four joins compared

Toy tables make the difference obvious:

```r
x <- tibble(id = c(1, 2, 3), x = c("a", "b", "c"))
y <- tibble(id = c(2, 3, 4), y = c("B", "C", "D"))

inner_join(x, y, by = "id")   # ids 2, 3
left_join(x, y, by = "id")    # ids 1, 2, 3 (id 1 has NA y)
right_join(x, y, by = "id")   # ids 2, 3, 4 (id 4 has NA x)
full_join(x, y, by = "id")    # ids 1, 2, 3, 4
```

`right_join(x, y)` is equivalent to `left_join(y, x)` with column order changed. Many analysts just reorder and use `left_join()` for consistency.

## Column name collisions: `suffix`

If both tables have a column with the same non-key name (e.g. both have `year`), dplyr keeps both and appends suffixes:

```r
flights |>
  left_join(planes, by = "tailnum", suffix = c(".flight", ".plane")) |>
  select(tailnum, year.flight, year.plane, model)
```

Default suffixes are `.x` and `.y`. Set them explicitly to something meaningful — future-you will thank you.

## Join keys and data types

Keys must be the **same type**. Joining an integer `id` to a character `"1"` errors:

```r
# Error: Can't join `x$id` <int> with `y$id` <chr>
```

Fix before joining:

```r
y |> mutate(id = as.character(id))
```

Also watch for trailing whitespace and case in character keys:

```r
mutate(key = str_trim(str_to_lower(key)))
```

## Join cardinality: the silent row multiplier

This is the join bug that ruins analyses. If the right table has **duplicate keys**, a `left_join()` multiplies rows:

```r
y_dupes <- tibble(id = c(2, 2, 3), y = c("B1", "B2", "C"))
left_join(x, y_dupes, by = "id")   # id 2 appears twice!
```

Check cardinality **before** joining:

```r
# Does the right table have duplicate keys?
planes |> count(tailnum) |> filter(n > 1)
```

Modern dplyr lets you declare the relationship you expect, and it errors when reality disagrees:

```r
# y_dupes has duplicate id 2, so the true relationship is one-to-many
left_join(x, y_dupes, by = "id", relationship = "one-to-many")   # allowed

# Declaring many-to-one says "y is unique"; it is not, so dplyr errors
left_join(x, y_dupes, by = "id", relationship = "many-to-one")   # error
```

`relationship` options: `"one-to-one"`, `"one-to-many"`, `"many-to-one"`, `"many-to-many"`. Set it deliberately. `"many-to-many"` is usually a red flag.

## `join_by()` for flexible conditions

Modern dplyr provides `join_by()` for non-equality joins and clearer syntax:

```r
# Equality with different names
left_join(flights, airports, by = join_by(dest == faa))
```

`join_by()` also supports inequality and range joins, which are invaluable for time-window and fuzzy matching. A small, unambiguous example:

```r
events  <- tibble(id = 1:2, t = c(5, 15))
windows <- tibble(start = c(0, 10), end = c(10, 20), label = c("early", "late"))

# Match each event to the window that contains it
events |>
  inner_join(windows, by = join_by(t >= start, t <= end))
```

Here the left side of each condition (`t`) comes from `x`, and the right side (`start`, `end`) comes from `y`. Use `x$col` / `y$col` explicitly when the two tables share a column name.

## A realistic multi-join

*"Average arrival delay by airline name and destination city."*

```r
flights |>
  filter(!is.na(arr_delay)) |>
  left_join(airlines, by = "carrier") |>
  left_join(airports, by = c("dest" = "faa")) |>
  group_by(name.x, name.y) |>       # airline name, airport name
  summarise(avg_arr_delay = mean(arr_delay), n = n(), .groups = "drop") |>
  arrange(desc(avg_arr_delay))
```

Note the `.x`/`.y` suffixes because both joined tables had a `name` column. Rename them for readability:

```r
... |>
  rename(airline = name.x, airport = name.y)
```

## Diagnosing a bad join

1. **Row count changed unexpectedly?** Compare `nrow()` before and after.
2. **Duplicate keys in the right table?** `count(key) |> filter(n > 1)`.
3. **Unexpected `NA`s?** Inspect unmatched keys with `anti_join()` (Lesson 17).
4. **Too many columns?** Select before joining; join only what you need.

```r
nrow_before <- nrow(flights)
nrow_after  <- flights |> left_join(planes, by = "tailnum") |> nrow()
stopifnot(nrow_after == nrow_before)   # a cheap safety guard
```

## Gotchas

- **`left_join` can multiply rows** if the right table has duplicate keys.
- **`by = NULL` guesses** and may join on more columns than you intend.
- **Type mismatches** error; normalize keys first.
- **Suffixes hide collisions** — rename promptly.
- **`NA` keys do not match each other** reliably; filter or coalesce them.
- **Join order** affects column order and suffixes, not the fundamental match set (for inner joins).

## Practice

1. Add the airline `name` to `flights` with `left_join(airlines, by = "carrier")`.
2. Add destination latitude and longitude from `airports`.
3. Add aircraft `manufacturer` and `seats` from `planes`, and check how many flights fail to match.
4. Compute average departure delay per aircraft manufacturer, using the join.
5. Check whether `planes` has duplicate `tailnum` values, then declare `relationship = "many-to-one"` in the join and see whether dplyr agrees that each flight matches at most one plane.
6. Explain why `inner_join(flights, planes)` returns fewer rows than `left_join()`.

## Takeaways

- Mutating joins add columns from another table by matching keys.
- `left_join()` keeps all rows of the primary table — the safe default.
- Explicit `by =` and `relationship =` prevent silent row multiplication.
- Always check cardinality before joining; joins are where data analyses go wrong.

**Next:** [Lesson 17 — Filtering joins and set operations](17-joins-filtering.md)
