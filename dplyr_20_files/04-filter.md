# Lesson 4 — `filter()`: choosing rows

## The idea

`filter()` keeps the rows where a condition is `TRUE`. It drops rows where the condition is `FALSE` **or `NA`**.

```r
filter(data, condition)
```

The condition is an expression evaluated against the columns, so you write `month == 1`, not `data$month == 1`.

```r
library(dplyr)
library(nycflights13)

flights |> filter(month == 1)
```

`filter()` never changes columns and never reorders rows. It only removes rows.

## Comparisons

```r
flights |> filter(dep_delay > 0)          # departed late
flights |> filter(dep_delay == 0)         # exactly on time
flights |> filter(distance >= 1000)       # long haul
flights |> filter(carrier != "UA")        # not United
```

Comparison operators: `==`, `!=`, `>`, `>=`, `<`, `<=`.

**The classic bug:** using `=` instead of `==`.

```r
flights |> filter(month = 1)   # Error: unexpected '=' 
```

`=` assigns; `==` compares. Inside `filter()` you almost always want `==`.

## Combining conditions with AND / OR / NOT

```r
# AND: both must be true
flights |> filter(month == 1, day == 1)

# equivalent explicit form
flights |> filter(month == 1 & day == 1)

# OR: either true
flights |> filter(carrier == "UA" | carrier == "AA")

# NOT
flights |> filter(!(carrier == "UA"))
```

Passing multiple arguments to `filter()` separates them with `&`. Both styles are idiomatic; use whichever reads better. A good rule: use `,` for "and also," use explicit `&`/`|` when mixing.

Parentheses matter. `!(a & b)` is **not** `!a & b`. De Morgan's laws:

```r
!(a & b)  ==  !a | !b
!(a | b)  ==  !a & !b
```

So "not (UA and January)" is "not UA, or not January":

```r
flights |> filter(!(carrier == "UA" & month == 1))
flights |> filter(carrier != "UA" | month != 1)   # identical
```

## The `%in%` operator

`%in%` is the clean way to test membership in a set:

```r
# ugly
flights |> filter(carrier == "UA" | carrier == "AA" | carrier == "DL")

# clean
flights |> filter(carrier %in% c("UA", "AA", "DL"))

# negation
flights |> filter(!carrier %in% c("UA", "AA"))
```

`%in%` is also **`NA`-safe** in a useful way: if `carrier` is `NA`, `NA %in% c("UA")` is `FALSE`, not `NA`. That means `%in%` keeps `NA` rows out by default, while `==` produces `NA` rows that `filter` silently drops. Sometimes the difference matters.

```r
x <- c("UA", NA, "AA")
x %in% c("UA")        # TRUE FALSE FALSE
x == "UA"             # TRUE   NA FALSE
```

## `between()`

A readable shortcut for a closed interval:

```r
flights |> filter(between(dep_delay, 0, 15))
# same as
flights |> filter(dep_delay >= 0, dep_delay <= 15)
```

`between(x, left, right)` includes both endpoints: `left <= x <= right`.

## Missing values: the silent filter

This is the number one source of "where did my rows go?"

```r
flights |> filter(dep_delay > 60)      # NA delays are dropped too
```

`filter()` keeps only `TRUE`. `NA > 60` is `NA`, and `NA` is not `TRUE`, so the row is removed. That is usually what you want — but be explicit when it matters.

```r
# Keep real delays over 60, and also keep rows where delay is missing
flights |> filter(dep_delay > 60 | is.na(dep_delay))

# Only the missing ones
flights |> filter(is.na(dep_delay))
```

`is.na()` is the correct test. Never compare to `NA`:

```r
flights |> filter(dep_delay == NA)   # returns 0 rows, always
```

`x == NA` is `NA` for every row. Use `is.na(x)`.

## `filter()` on multiple columns and expressions

Conditions can use any expression, including computed values:

```r
flights |>
  filter(distance / air_time > 8)      # fast planes (miles per minute)

flights |>
  filter(month %in% 1:3, dep_delay > 0) # Q1 late departures
```

You can also filter on a summary — but note `filter()` runs **before** any `summarise()` in the same pipe, so this works only if the summary is computed separately or with grouped logic (Lesson 9).

```r
# Keep only the single most-delayed flight
flights |> filter(dep_delay == max(dep_delay, na.rm = TRUE))
```

## `filter()` with strings and `grepl()`

To match text patterns, use `stringr::str_detect()` (clean) or base `grepl()`:

```r
library(stringr)
flights |> filter(str_detect(dest, "^L"))   # destinations starting with L
flights |> filter(grepl("LA", dest))        # any destination containing LA
```

## Common logical recipes

```r
# Flights not operated by the big three
flights |> filter(!carrier %in% c("UA", "AA", "DL"))

# On-time or early, but not missing
flights |> filter(dep_delay <= 0)

# Any delay at all (positive or negative), excluding NA
flights |> filter(!is.na(dep_delay))

# Long flights in winter
flights |> filter(distance > 2000, month %in% c(12, 1, 2))

# Exactly two specific dates
flights |> filter(month == 1, day %in% c(1, 2))
```

## Gotchas

- **`=` vs `==`** — assignment vs comparison.
- **`NA` is dropped** by default; use `is.na()` to control it.
- **`|` vs `||`** — `|` is vectorized (what you want); `||` only looks at the first element.
- **`&` vs `&&`** — same story. Always use the single-character forms in `filter()`.
- **Floating point.** `filter(x == 0.3)` can fail if `x` is `0.1 + 0.2`. Use `near(x, 0.3)` from dplyr.
- **Empty result is not an error.** Always sanity-check `nrow()` if a filter returns nothing.

```r
0.1 + 0.2 == 0.3        # FALSE
near(0.1 + 0.2, 0.3)    # TRUE
```

## Practice

1. How many flights departed from `"JFK"` in `"February"` (month 2)?
2. Keep flights with delays between 15 and 60 minutes inclusive. Use `between()`.
3. Count flights whose carrier is **not** in `c("UA", "AA", "DL", "US")`.
4. Explain the difference between these two and which one keeps more rows:
   - `filter(flights, !(month == 1 & carrier == "UA"))`
   - `filter(flights, month != 1 & carrier != "UA")`
5. Find all flights where `arr_delay` is missing but `dep_delay` is not.

## Takeaways

- `filter()` keeps rows where the condition is `TRUE`; `NA` is dropped by default.
- Use `%in%` for sets, `between()` for ranges, `is.na()` for missingness.
- `,` and `&` both mean AND; parentheses decide the logic when mixing.
- Most "missing rows" bugs are `NA` comparisons or a stray `=`.

**Next:** [Lesson 5 — `select()`](05-select.md)
