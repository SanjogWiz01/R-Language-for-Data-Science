# Lesson 12 — `distinct()` and duplicates

## The idea

`distinct()` returns unique rows. With no arguments it removes fully duplicated rows; with column names it keeps one row per unique combination of those columns.

```r
distinct(data)                 # unique whole rows
distinct(data, col1, col2)     # unique combinations of col1, col2
```

```r
library(dplyr)
library(nycflights13)

flights |> distinct(carrier, origin)
#> every carrier-origin pair that actually flew
```

## Why duplicates appear

Duplicates enter data in predictable ways:

- **Merged files** — the same record uploaded twice.
- **Joins** — a one-to-many join multiplies rows (Lesson 16).
- **Manual entry** — typos and re-entered rows.
- **Event logs** — repeated actions are real data, not errors.

The first question is never "how do I delete duplicates?" but **"is this a duplicate, or are these distinct events that merely look alike?"** Keep the wrong distinctness and you erase real information.

## `distinct()` on all columns

```r
# Fully identical rows
flights |> distinct()
```

On `flights` this returns the same number of rows, because `flight` + date is essentially unique. That itself is useful: it tells you the data is at flight-level granularity.

A common audit move:

```r
nrow(flights)                    # 336776
nrow(distinct(flights))          # how many if fully deduped?
nrow(distinct(flights, flight, year, month, day))  # by natural key
```

## `distinct()` on selected columns

It returns **only** the columns you name — this trips people up:

```r
flights |> distinct(carrier)
#> 16 rows, one column
```

If you want to keep other columns, use `.keep_all = TRUE`:

```r
flights |> distinct(carrier, .keep_all = TRUE)
```

This keeps the **first** row (in current order) for each carrier and returns all columns. That makes the result order-dependent:

```r
# First flight of the year for each carrier (after sorting)
flights |>
  arrange(year, month, day, dep_time) |>
  distinct(carrier, .keep_all = TRUE) |>
  select(carrier, month, day, dep_time)
```

## Deduplication strategy: a checklist

1. **Define the key.** What identifies a record? (`flight` + `year` + `month` + `day` here.)
2. **Count duplicates** on that key.
3. **Decide which copy to keep** (earliest, latest, most complete).
4. **Sort on purpose**, then `distinct(key, .keep_all = TRUE)`.
5. **Verify** the row count matches the number of unique keys.

```r
# 2. how many duplicated keys? (flight number + date identifies a flight)
flights |> count(flight, year, month, day) |> filter(n > 1)

# 3-4. keep the first by scheduled departure
deduped <- flights |>
  arrange(year, month, day, sched_dep_time) |>
  distinct(flight, year, month, day, .keep_all = TRUE)

# 5. verify: rows now equal the number of unique keys
nrow(deduped) == nrow(distinct(flights, flight, year, month, day))
```

Note `distinct(across(...))` works and is the tidyselect-friendly form.

## `distinct()` vs `unique()`

`unique()` is base R and returns a data frame (or vector) of unique rows. `distinct()` is the dplyr version and:

- returns a tibble,
- supports tidyselect (`starts_with()`, etc.),
- supports `.keep_all`,
- reads better in a pipeline.

```r
unique(flights[, c("carrier", "origin")])   # base
flights |> distinct(carrier, origin)        # dplyr
```

## Removing duplicates by a subset

Suppose you want one row per `tailnum`, keeping the most recent flight:

```r
flights |>
  filter(!is.na(tailnum)) |>
  arrange(tailnum, desc(year, month, day)) |>
  distinct(tailnum, .keep_all = TRUE) |>
  select(tailnum, carrier, year, month, day)
```

The pattern is always: **sort by priority, then distinct.**

## Keeping duplicates (the inverse)

Sometimes you want to *find* duplicates, not remove them:

```r
# keys that appear more than once
flights |>
  count(flight, year, month, day) |>
  filter(n > 1)

# all rows for a specific duplicated key
flights |> filter(flight == 1, month == 1, day == 1)
```

There is no `keep_duplicates()` verb; `count()` + `filter(n > 1)` is the idiom.

## Duplicates and joins

After a join, `distinct()` is often misused as a band-aid. If a `left_join()` suddenly doubles your rows, the right fix is usually to **fix the join key** or aggregate the right-hand table first — not to dedupe afterwards. Masking a join bug with `distinct()` can silently lose data.

```r
# Suspicious: row count grew after a left join
flights |> left_join(planes, by = "tailnum") |> nrow()   # > 336776?
```

Lesson 16 covers diagnosing this properly (check for duplicate keys in the right table before joining).

## Gotchas

- **`distinct(carrier)` returns one column.** Add `.keep_all = TRUE` if you need the rest.
- **`.keep_all` keeps the first row in current order** — sort first if "first" matters.
- **`distinct()` ignores groups' intent**, though it respects grouping as a property in some versions. `ungroup()` first if unsure.
- **Floating point** can make "duplicates" that differ in the 15th decimal. Round before deduping numeric keys.
- **`NA` counts as a value** in `distinct()`, so multiple `NA` rows collapse to one.

## Practice

1. How many unique carrier-origin-destination triples exist?
2. How many fully duplicated rows does `flights` contain? (`nrow(flights) - nrow(distinct(flights))`)
3. Keep one row per `tailnum`, choosing the flight with the largest `distance`. Show `tailnum`, `carrier`, `distance`.
4. Find the 5 flight numbers that appear most often (same `flight` number on many days).
5. Take `penguins`, drop rows with missing `body_mass_g`, then keep one row per `species` and `island`, choosing the heaviest penguin. Which columns survive?

## Takeaways

- `distinct()` deduplicates whole rows or unique combinations of named columns.
- `.keep_all = TRUE` retains other columns, keeping the first row in current order.
- Always sort deliberately before deduplicating so "first" means something.
- Deduplicating after a join can hide a real bug — fix the join, do not paper over it.

**Next:** [Lesson 13 — `slice_*()`](13-slicing.md)
