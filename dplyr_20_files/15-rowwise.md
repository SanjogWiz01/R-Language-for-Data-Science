# Lesson 15 — Row-wise work: `rowwise()` and `c_across()`

## The idea

dplyr is built on **vectorized** operations: a function receives a whole column at once. That is fast and concise. But some operations are genuinely **per-row**: "take the minimum across these three columns for this row," or "call a function on this row's values," or "run a model per row."

`rowwise()` switches dplyr into row-by-row mode for exactly those cases.

```r
data |> rowwise() |> mutate(...)
```

```r
library(dplyr)
```

## Why vectorization usually wins

Consider adding two columns:

```r
tb <- tibble(a = 1:3, b = 4:6)
tb |> mutate(total = a + b)    # vectorized: 5, 7, 9
```

`a + b` already goes row by row *element-wise*. No loop needed. Most arithmetic, string, and date operations are vectorized. **Do not reach for `rowwise()` until you have confirmed the operation is not vectorized.**

## When `rowwise()` is needed

### 1. Aggregating across columns per row

You want, for each row, the **maximum** of several measurement columns. `max(a, b, c)` with vectors does not work the way you hope:

```r
tb <- tibble(a = c(1, 5), b = c(3, 2), c = c(2, 4))
tb |> mutate(m = max(a, b, c))   # WRONG: max of ALL values, recycled
#> m = 5 for both rows
```

`max()` is not vectorized across its arguments — it reduces to one number. Row-wise mode fixes it:

```r
tb |>
  rowwise() |>
  mutate(m = max(c_across(a:c))) |>
  ungroup()
#> row 1: max(1,3,2)=3 ; row 2: max(5,2,4)=5
```

### 2. `c_across()`: gather columns for a row

`c_across()` works like `across()` but returns the row's values as a **vector**, so you can pass them to any reducing function:

```r
tb |>
  rowwise() |>
  mutate(
    total = sum(c_across(a:c)),
    mean  = mean(c_across(a:c)),
    any_gt4 = any(c_across(a:c) > 4)
  ) |>
  ungroup()
```

You can use tidyselect inside `c_across()`:

```r
penguins |>
  rowwise() |>
  mutate(flipper_ratio = flipper_length_mm / mean(c_across(ends_with("_mm")), na.rm = TRUE)) |>
  ungroup()
```

### 3. Calling a function that is not vectorized

Some functions only accept scalars. A classic is `paste()` with `collapse`, or a lookup that depends on the whole row:

```r
tb |>
  rowwise() |>
  mutate(label = paste(c_across(a:c), collapse = "-")) |>
  ungroup()
#> "1-3-2", "5-2-4"
```

### 4. Applying a model or test per row

```r
library(tidyr)
library(purrr)

by_group <- tibble(
  group = c("a", "b"),
  x = list(1:5, 2:6),
  y = list(c(1, 2, 3, 4, 5), c(2, 4, 5, 4, 6))
)

by_group |>
  rowwise() |>
  mutate(slope = coef(lm(y ~ x))[2]) |>
  ungroup()
```

Here each row holds a whole dataset in a list-column. `rowwise()` runs `lm()` once per row. This is the "many models" pattern.

## Important: avoid `rowwise()` when a vectorized answer exists

Row-wise loops in R are slow and easy to get wrong. Many "row-wise" problems have vectorized solutions:

| Row-wise temptation | Vectorized solution |
|---------------------|---------------------|
| `max(a, b, c)` per row | `pmax(a, b, c)` |
| `min(a, b, c)` per row | `pmin(a, b, c)` |
| sum of several columns | `rowSums(pick(a, b, c))` |
| mean of several columns | `rowMeans(pick(a, b, c))` |
| count non-missing per row | `rowSums(!is.na(pick(...)))` |

```r
tb |> mutate(m = pmax(a, b, c))                      # fast
tb |> mutate(total = rowSums(pick(a, b, c)))         # fast
penguins |> mutate(n_measured = rowSums(!is.na(pick(ends_with("_mm")))))
```

Rule: **`pmax`/`pmin`/`rowSums`/`rowMeans` first; `rowwise()` only when those do not fit.**

## `rowwise()` and missing values

`c_across()` returns `NA`s too, so reducing functions need `na.rm = TRUE`:

```r
penguins |>
  rowwise() |>
  mutate(avg_mm = mean(c_across(ends_with("_mm")), na.rm = TRUE)) |>
  ungroup()
```

Without `na.rm`, one missing measurement makes the row's average `NA`.

## `rowwise()` changes grouping semantics

After `rowwise()`, every row is its own group. That means:

- `summarise()` returns one row per input row.
- `mutate()` functions see only that row's values.
- `n()` returns 1 inside a row-wise context.

Always `ungroup()` when you are done, or later verbs will behave surprisingly:

```r
result <- penguins |>
  rowwise() |>
  mutate(avg_mm = mean(c_across(ends_with("_mm")), na.rm = TRUE)) |>
  ungroup()   # <-- do not forget
```

## `rowwise()` vs vectorized `pivot_longer`

If you find yourself doing heavy `rowwise()` arithmetic across many columns, a `tidyr` reshape plus a grouped `summarise()` is often cleaner and faster — but `rowwise()` remains the simplest tool for a handful of row-wise reductions like `max()` or `paste()`. Use the explicit verb when you mean "one row at a time."

## Performance warning

`rowwise()` is essentially a loop. On 300,000 rows with expensive functions, it can take minutes where the vectorized version takes milliseconds. Profile before you optimize, but prefer vectorized by default:

```r
# Slow: row-wise max on 336k rows
system.time(flights |> rowwise() |> mutate(m = max(c_across(c(dep_delay, arr_delay)))))
# Faster
system.time(flights |> mutate(m = pmax(dep_delay, arr_delay, na.rm = TRUE)))
```

## Gotchas

- **`max()`/`min()` are not vectorized across columns** — use `pmax()`/`pmin()` or `rowwise()`.
- **Forget `ungroup()`** and the row-wise mode leaks into later verbs.
- **`c_across()` is required** inside `rowwise()`; `across()` returns a tibble, not a vector.
- **`na.rm = TRUE`** is usually necessary in `c_across()` reductions.
- **List-columns** are the right tool for per-row models, not parallel vectors.

## Practice

1. Create a tibble with `a`, `b`, `c` and compute the row-wise maximum using both `pmax()` and `rowwise()` + `max(c_across())`. Confirm they match.
2. In `penguins`, compute each row's mean of the three `_mm` measurements, ignoring missing values. Compare speed with a `rowSums`/`pick` approach.
3. Build a label column joining `species` and `island` with `" / "` per row using `paste(c_across(...), collapse = ...)`.
4. Count non-missing measurements per penguin without `rowwise()`.
5. Explain why `mutate(m = max(a, b, c))` gives the same value for every row.

## Takeaways

- dplyr is vectorized by default; `rowwise()` is the escape hatch for genuinely per-row logic.
- `c_across()` gives you a row's values as a vector for reducing functions.
- Prefer `pmax`/`pmin`/`rowSums`/`rowMeans` over row-wise loops for speed.
- Always `ungroup()` after `rowwise()`.

**Next:** [Lesson 16 — Mutating joins](16-joins-mutating.md)
