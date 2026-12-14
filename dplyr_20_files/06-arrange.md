# Lesson 6 — `arrange()`: sorting rows

## The idea

`arrange()` sorts rows by one or more columns. It does not change which rows exist or which columns exist — only their order.

```r
arrange(data, column1, column2, ...)
```

```r
library(dplyr)
library(nycflights13)

flights |> arrange(dep_delay)          # smallest (most negative) first
flights |> arrange(desc(dep_delay))    # largest delay first
```

Ascending is the default. `desc()` flips a single key.

## Multiple sort keys

When the first key ties, the second breaks the tie, and so on — exactly like sorting a spreadsheet by several columns.

```r
flights |>
  arrange(carrier, desc(dep_delay))
```

Read as: group by airline alphabetically, and within each airline put the most delayed flight first.

Order of keys matters. `arrange(a, b)` is not `arrange(b, a)`.

```r
# Earliest flight each day
flights |> arrange(year, month, day, dep_time)

# Most delayed, then longest distance as a tiebreaker
flights |> arrange(desc(dep_delay), desc(distance))
```

## Missing values

By default, `NA` sorts **last** in ascending order and **first** in descending order.

```r
x <- c(3, NA, 1, 2)
arrange(tibble(x), x)          # 1, 2, 3, NA
arrange(tibble(x), desc(x))    # NA, 3, 2, 1
```

If you need a different placement, sort on a helper:

```r
# NA last, ascending otherwise
df |> arrange(is.na(x), x)

# NA last, descending otherwise
df |> arrange(is.na(x), desc(x))

# NA first, ascending otherwise
df |> arrange(desc(is.na(x)), x)
```

`is.na(x)` is `FALSE` (0) for present values and `TRUE` (1) for missing ones, so sorting by it pushes `NA` around.

## Sorting strings

Character columns sort **alphabetically**, using your locale's collation rules. Case can matter:

```r
tibble(x = c("b", "A", "a", "B")) |> arrange(x)
#> A, B, a, b   (depends on locale)
```

For predictable case-insensitive sorting, normalize first:

```r
tibble(x = c("b", "A", "a", "B")) |> arrange(tolower(x))
```

To sort in a **custom** order (not alphabetical), convert to a factor with explicit levels:

```r
library(palmerpenguins)

penguins |>
  mutate(species = factor(species, levels = c("Gentoo", "Chinstrap", "Adelie"))) |>
  arrange(species) |>
  select(species, body_mass_g) |>
  head()
```

Factors sort by their **level order**, not alphabetically. This is the clean way to control category order in tables and plots.

## Sorting dates and times

Dates sort chronologically, which is usually what you want:

```r
library(lubridate)

flights |>
  mutate(date = make_date(year, month, day)) |>
  arrange(date, dep_time) |>
  select(date, dep_time, carrier)
```

Beware of times stored as **numbers** like `517` meaning 05:17. `arrange(dep_time)` sorts them numerically, which happens to work for 4-digit times but breaks at midnight (`2400` vs `0`). Use a proper datetime type when precision matters.

## `arrange()` is stable

`arrange()` preserves the relative order of rows that tie. This means you can sort in stages:

```r
# Sort by carrier first, then by delay within carrier — one call
flights |> arrange(carrier, dep_delay)
```

Because it is stable, the last sort key you add is the primary grouping only if you list it first. The simple rule stands: **earliest key = primary**.

## Sorting and groups

`arrange()` **ignores groups** by default (as of dplyr 1.1). If you sort a grouped data frame, it sorts globally, keeping groups intact as a property but not reordering within groups separately.

```r
flights |>
  group_by(carrier) |>
  arrange(desc(dep_delay)) |>
  slice_head(n = 1)     # one most-delayed flight per carrier
```

If you specifically want per-group ordering followed by group order, add `.by_group = TRUE`:

```r
flights |>
  group_by(carrier) |>
  arrange(desc(dep_delay), .by_group = TRUE)
```

## When sorting is the analysis

Sorting is not just cosmetic. "Top-N" questions are sorting plus slicing:

```r
# The 10 longest flights
flights |>
  arrange(desc(distance)) |>
  select(carrier, dest, distance) |>
  head(10)

# The worst delay per airline
flights |>
  filter(!is.na(dep_delay)) |>
  group_by(carrier) |>
  arrange(desc(dep_delay)) |>
  slice_head(n = 1) |>
  select(carrier, dep_delay, dest)
```

(You can also use `slice_max(dep_delay, n = 1)`, which is cleaner — Lesson 13.)

## Gotchas

- **`desc()` only wraps one expression.** `arrange(desc(a, b))` is wrong; write `arrange(desc(a), b)`.
- **Sorting by a computed value** requires `mutate()` first, or use `arrange()` on an expression:

```r
flights |> arrange(distance / air_time)   # works, but column not kept
```

- **Locale affects strings.** `Sys.setlocale("LC_COLLATE", "C")` gives byte order; usually you want the default.
- **`NA` placement flips with `desc()`.** Plan for it explicitly.
- **Sorting is O(n log n).** On tens of millions of rows it costs real time; sort late in the pipeline, after filtering.

## Practice

1. Sort flights by `arr_delay` descending, but keep the 5 worst ones only. (Use `head()` for now.)
2. Sort `penguins` by `body_mass_g` descending, ignoring missing values.
3. Sort flights by `origin`, then within origin by `dep_delay` descending.
4. Create a tibble with `x = c(5, NA, 2, 8)` and sort it so `NA` comes **first** while the rest are descending.
5. Make `species` in `penguins` an ordered factor: Adelie, Chinstrap, Gentoo. Sort by it and confirm the order.

## Takeaways

- `arrange()` changes row order only; `desc()` reverses a key.
- List keys in priority order; ties fall through to later keys.
- `NA` sorts last ascending, first descending — control it with `is.na()`.
- Factors sort by level order, giving you custom category ordering.

**Next:** [Lesson 7 — `mutate()`](07-mutate.md)
