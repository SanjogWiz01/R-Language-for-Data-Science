# Lesson 14 — Column management: `rename`, `relocate`, `pull`

## The idea

`select()` is for choosing columns. Three smaller verbs handle the housekeeping around column names, positions, and extraction:

- `rename()` — change names without changing which columns exist.
- `relocate()` — move columns without listing the rest.
- `pull()` — extract one column as a vector.

```r
library(dplyr)
library(nycflights13)
```

## `rename()`: change names, keep everything

Syntax is `new_name = old_name`:

```r
flights |> rename(flight_number = flight, airline = carrier)
```

Every other column stays. That is the difference from `select(new = old)`, which would drop the rest.

Rename several at once:

```r
flights |> rename(
  flight_number = flight,
  departure_delay = dep_delay,
  arrival_delay = arr_delay
)
```

### Renaming with a function: `rename_with()`

When the transformation is mechanical, `rename_with()` applies a function to selected names:

```r
# uppercase all names
flights |> rename_with(toupper)

# only delay columns, prefix them
flights |> rename_with(~ paste0("delay_", .x), contains("delay"))

# clean names with janitor-style logic (stringr is enough here)
library(stringr)
flights |> rename_with(str_to_lower)
```

`rename_with(.fn, .cols)` — the columns default to `everything()`, and `.fn` receives the old names.

```r
# swap underscores for dots in the time columns
flights |> rename_with(~ str_replace_all(.x, "_", "."), contains("time"))
```

### Renaming grouped columns

With grouped data, renaming a grouping column renames the group too (groups track the column, not just the name). It generally just works:

```r
flights |> group_by(carrier) |> rename(airline = carrier) |> summarise(n = n())
```

## `relocate()`: move columns

`relocate()` changes column **order** without dropping or renaming anything:

```r
flights |> relocate(carrier)            # carrier to the front
flights |> relocate(dep_delay, .before = carrier)
flights |> relocate(where(is.character), .after = last_col())
```

Arguments:

- `.before` — place selected columns before this column (or position).
- `.after` — place them after this column.
- Default (neither) is the front.

```r
# Move all delay columns to the front
flights |> relocate(contains("delay"))

# Put year/month/day right after flight
flights |> relocate(year, month, day, .after = flight)

# Move chosen columns to the end
flights |> relocate(carrier, .after = last_col())
```

`relocate()` is the civilized alternative to `select(everything(), ...)` gymnastics. Use it when you like the existing column set but want a better reading order.

## `pull()`: extract one column as a vector

`pull()` returns the column itself, not a one-column tibble:

```r
flights |> pull(distance)          # numeric vector
flights |> pull(distance) |> mean()
```

Compare:

```r
flights |> select(distance)        # tibble, 1 column
flights |> pull(distance)          # vector
flights$distance                   # also a vector, but does not pipe well
```

Use `pull()` at the **end** of a pipeline when the next step is a function that wants a vector:

```r
flights |> filter(origin == "JFK") |> pull(dep_delay) |> summary()

# Build a named vector from two columns
flights |> count(carrier) |> pull(n, name = carrier)
```

The `name =` argument names the vector elements — handy for lookups and plotting.

## `pull()` vs `$` and `[[`

| Method | Works in a pipe | Returns |
|--------|-----------------|---------|
| `df$col` | poorly | vector |
| `df[["col"]]` | no | vector |
| `pull(df, col)` | yes | vector |

Inside dplyr verbs you should **not** use `df$col`; just write `col`. `pull()` is for when you deliberately leave the data-frame world.

## Putting them together

A realistic "prepare a table for a report" pipeline:

```r
flights |>
  filter(month == 1) |>
  rename(airline = carrier) |>
  relocate(airline, flight, origin, dest) |>
  relocate(contains("delay"), .after = dest) |>
  select(-year, -time_hour) |>
  arrange(desc(dep_delay)) |>
  slice_head(n = 10)
```

Each step is one intention: filter, rename, order, drop, sort, trim.

## `rename()` vs `select()`: a mental rule

- Need to **change a name and keep all columns** → `rename()`
- Need to **change a name and drop the rest** → `select(new = old)`
- Need to **reorder only** → `relocate()`

## Gotchas

- **`rename(new = old)` order is new-first.** Reversing it silently produces a confusing name.
- **Renaming to a duplicate name** errors (or is handled by `...` in some contexts) — make names unique.
- **`relocate()` never drops columns.** If a column disappears, you used `select()`.
- **`pull()` on a grouped data frame** still returns the vector, but grouping is irrelevant to a vector.
- **`rename_with()` needs a function**, not a value: `rename_with(toupper)`, not `rename_with("upper")`.
- **Name collisions after renaming** can break downstream joins. Rename deliberately, not by pattern, when join keys are involved.

## Practice

1. Rename `dep_delay` to `delay_min` and `arr_delay` to `arrival_delay_min`, keeping all columns.
2. Move `carrier` to the very front and `time_hour` to the end.
3. Use `rename_with()` to prefix every column containing `"time"` with `"t_"`.
4. Extract the `carrier` column as a vector and compute the most common carrier with `table()`.
5. Build a named vector of flight counts per destination using `count()` + `pull(n, name = dest)`.
6. Explain why `flights |> select(distance) |> mean()` fails but `flights |> pull(distance) |> mean()` works.

## Takeaways

- `rename()` changes names and keeps everything; `select(new = old)` renames and drops.
- `relocate()` reorders columns without dropping them.
- `pull()` extracts a vector — use it to leave the tibble world at the end of a chain.
- `rename_with()` applies a name-transform across selected columns.

**Next:** [Lesson 15 — Row-wise work](15-rowwise.md)
