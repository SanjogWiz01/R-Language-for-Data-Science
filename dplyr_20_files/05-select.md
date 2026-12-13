# Lesson 5 — `select()`: choosing columns

## The idea

`select()` keeps, drops, renames, and reorders columns. It never touches rows.

```r
select(data, column1, column2, ...)
```

```r
library(dplyr)
library(nycflights13)

flights |> select(year, month, day, carrier, dep_delay)
```

Columns appear in the order you list them. That is often the whole reason to use `select()` even when you want "most" columns.

## Position-based selection

```r
flights |> select(1, 2, 3)          # first three columns
flights |> select(1:5)              # a range
flights |> select(carrier, 5:10)    # mix names and positions
```

Ranges are inclusive and follow column order in the data, not numeric order you invent.

## Negative selection (drop)

```r
flights |> select(-year)            # drop year
flights |> select(-c(year, month))  # drop several
flights |> select(-(1:3))           # drop first three
flights |> select(-starts_with("sched"))  # drop by pattern
```

You cannot mix positive and negative in the same call — pick one direction.

```r
# Error: can't mix positive and negative
flights |> select(carrier, -year)
```

## Tidyselect helpers

These are the real power. They select by **pattern** or **type**, so your code survives when new columns appear.

```r
# Name patterns
select(flights, starts_with("dep"))    # dep_time, dep_delay
select(flights, ends_with("delay"))    # dep_delay, arr_delay
select(flights, contains("time"))      # dep_time, sched_dep_time, ...
select(flights, matches("^arr_"))      # regex

# Positional
select(flights, everything())          # all columns (reorder friendly)
select(flights, last_col())            # final column
select(flights, first_col())
select(flights, 1:last_col())

# Type-based
select(flights, where(is.numeric))
select(flights, where(is.character))
select(flights, where(~ is.numeric(.x) && mean(is.na(.x)) < 0.5))
```

### Combining helpers

```r
# Numeric columns except year
select(flights, where(is.numeric), -year)

# All delay columns, in data order
select(flights, contains("delay"))

# Everything, but move carrier first
select(flights, carrier, everything())
```

`everything()` is the secret weapon for reordering: mention the columns you care about, then `everything()` to sweep up the rest.

## Renaming while selecting

```r
# rename with select
flights |> select(flight_number = flight, airline = carrier)

# rename and keep everything else
flights |> select(flight_number = flight, everything())
```

Note the syntax: `new_name = old_name`.

For renaming **without** selecting, use `rename()` (Lesson 14):

```r
flights |> rename(flight_number = flight)
```

## Dropping with `!`

In newer dplyr you can negate helpers directly:

```r
select(flights, !starts_with("sched"))
```

This is equivalent to `-starts_with("sched")`.

## `select()` and column order

`select()` is also the cleanest way to produce a "report-ready" column order:

```r
flights |>
  select(flight, carrier, origin, dest, dep_delay, arr_delay) |>
  head()
```

Because printing order matters for humans, this is a legitimate use of `select()` even if you keep every column. (For moving a few columns without listing all, see `relocate()` in Lesson 14.)

## Selecting with external vectors

Sometimes the column names live in a variable:

```r
cols <- c("carrier", "origin", "dest")
flights |> select(all_of(cols))
```

- `all_of(cols)` — errors if any name is missing. Use this.
- `any_of(cols)` — silently ignores missing names. Use when uncertain.

```r
# any_of is forgiving
flights |> select(any_of(c("carrier", "not_a_column")))   # keeps carrier only
```

This distinction protects you: `all_of()` fails loudly when a column is renamed upstream.

## Selecting by type: a practical pattern

```r
# All numeric columns, then summarize them all at once
flights |>
  select(where(is.numeric)) |>
  summarise(across(everything(), mean, na.rm = TRUE))
```

This pairs with `across()` (Lesson 10) and is a common "profile the data" move.

## Gotchas

- **`select()` cannot create columns.** Use `mutate()` for that.
- **No mixing positive and negative.**
- **Names win over positions.** Prefer name-based helpers in reusable code.
- **`select(-1)` vs `select(-"x")`** both work; be consistent.
- **Grouping columns are sticky.** In a grouped data frame, `select()` cannot remove grouping columns unless you `ungroup()` first or use `group_by()` again. This surprises people:

```r
flights |> group_by(carrier) |> select(origin)   # carrier is kept, with a message
```

## Practice

1. Select only the columns that contain `"delay"`.
2. Select all numeric columns except `year`, `month`, `day`.
3. Put `carrier` first, then `flight`, then everything else.
4. Drop every column starting with `"sched"`.
5. Use `all_of()` with a vector of four column names you choose. Then change one to a typo and observe the error.
6. Rewrite `select(flights, where(is.character))` and explain what it returns.

## Takeaways

- `select()` keeps, drops, reorders, and renames columns — rows are untouched.
- Tidyselect helpers (`starts_with`, `ends_with`, `contains`, `where`) make selection robust.
- `everything()` is how you reorder without listing all columns.
- `all_of()` errors on missing names; `any_of()` forgives. Prefer loud failure.

**Next:** [Lesson 6 — `arrange()`](06-arrange.md)
