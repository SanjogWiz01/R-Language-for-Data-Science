# Lesson 19 — Reshaping with tidyr (the dplyr companion)

## The idea

dplyr assumes **tidy** data: one row per observation, one column per variable. Real data often arrives in other shapes. **tidyr** — dplyr's sibling — converts between wide and long layouts so dplyr verbs can do their job.

```r
library(tidyr)
```

The two core functions:

- `pivot_longer()` — wide → long (columns become rows).
- `pivot_wider()` — long → wide (rows become columns).

Then `separate()` / `unite()` split and combine columns.

## Wide data: the problem

```r
wide <- tibble(
  country = c("Norway", "Canada"),
  `2019`  = c(5.4, 5.6),
  `2020`  = c(5.3, 5.5)
)
wide
#>   country `2019` `2020`
#>   Norway     5.4    5.3
#>   Canada     5.6    5.5
```

The **year** is trapped in the column names. You cannot `group_by(year)` or `filter(year == 2020)`. This is not tidy.

## `pivot_longer()`: wide → long

```r
wide |>
  pivot_longer(
    cols = c(`2019`, `2020`),
    names_to = "year",
    values_to = "life_exp"
  )
#>   country year  life_exp
#>   Norway  2019       5.4
#>   Norway  2020       5.3
#>   Canada  2019       5.6
#>   Canada  2020       5.5
```

Now one row per country-year: tidy.

### Selecting columns to pivot

`cols` uses tidyselect:

```r
wide |> pivot_longer(-country, names_to = "year", values_to = "life_exp")
wide |> pivot_longer(starts_with("20"), names_to = "year", values_to = "life_exp")
wide |> pivot_longer(where(is.numeric), names_to = "year", values_to = "life_exp")
```

### Converting types during the pivot

The new `year` column is character (`"2019"`). Convert it:

```r
wide |>
  pivot_longer(-country, names_to = "year", values_to = "life_exp") |>
  mutate(year = as.integer(year))
```

Or use `names_transform`:

```r
wide |>
  pivot_longer(-country, names_to = "year", values_to = "life_exp",
               names_transform = list(year = as.integer))
```

### Names with a prefix

Columns often look like `sales_2020`, `sales_2021`. Use `names_prefix` or `names_sep`:

```r
sales <- tibble(id = 1, sales_2020 = 10, sales_2021 = 12)

sales |>
  pivot_longer(starts_with("sales"),
               names_to = "year",
               names_prefix = "sales_",
               values_to = "sales")

# Or split on a separator
sales |>
  pivot_longer(starts_with("sales"),
               names_to = c("metric", "year"),
               names_sep = "_",
               values_to = "value")
```

## `pivot_wider()`: long → wide

The reverse. Useful for human-readable tables and for some modeling formats:

```r
long <- tibble(
  country = c("Norway", "Norway", "Canada", "Canada"),
  year    = c(2019, 2020, 2019, 2020),
  life_exp = c(5.4, 5.3, 5.6, 5.5)
)

long |>
  pivot_wider(names_from = year, values_from = life_exp)
#>   country `2019` `2020`
```

- `names_from` — the column whose values become new column names.
- `values_from` — the column whose values fill the cells.

### Multiple value columns

```r
long2 <- tibble(
  country = c("Norway", "Canada"),
  metric = c("life_exp", "life_exp"),
  value = c(5.4, 5.6)
)
```

If several columns should be spread, pass multiple `values_from`; new names combine them.

### Duplicate cells: `values_fn`

If the combination of `names_from` and the id columns is **not unique**, `pivot_wider()` creates list-columns and warns. Resolve it deliberately:

```r
long |>
  pivot_wider(names_from = year, values_from = life_exp, values_fn = mean)
```

`values_fn` says how to collapse duplicates (mean, sum, first...). Never let a silent list-column slip into an analysis.

## `separate()` and `unite()`

### `separate()`: one column → many

```r
tb <- tibble(code = c("US-NY", "CA-ON"))
tb |> separate(code, into = c("country", "region"), sep = "-")
#>   country region
#>   US      NY
#>   CA      ON
```

### `separate_wider_delim()` (the modern form)

Newer tidyr splits into **multiple columns with typed results**:

```r
tb |> separate_wider_delim(code, delim = "-", names = c("country", "region"))
```

`separate()` is superseded by `separate_wider_*()`; prefer the newer names in new code.

### `unite()`: many columns → one

```r
tibble(country = "US", region = "NY") |>
  unite("code", country, region, sep = "-")
#>   code
#>   US-NY
```

Useful for building join keys or labels.

## `complete()`: fill missing combinations

`count()` skips absent combinations. `complete()` forces them to appear with explicit values:

```r
flights |>
  count(origin, carrier) |>
  complete(origin, carrier, fill = list(n = 0))
```

This is how you get a full grid (e.g., every month for every carrier) with zeros instead of holes — essential before plotting lines.

## Nesting: data frames inside cells

`nest()` stores subsets as list-columns; `unnest()` reverses it. This underpins the "many models" workflow:

```r
nested <- penguins |>
  group_by(species) |>
  nest()
nested
#> species     data
#> Adelie      <tibble [152 x 7]>
#> ...

nested |>
  mutate(model = lapply(data, \(d) lm(body_mass_g ~ flipper_length_mm, data = d)))
```

`unnest()` expands back to rows:

```r
nested |> unnest(data)
```

`nest()` is the tidyverse answer to split-apply-combine at the dataset level: one row per group that owns a whole table.

## A realistic reshape pipeline

*"Plot life expectancy over time by country."* Start wide, reshape, then plot:

```r
wide |>
  pivot_longer(-country, names_to = "year", values_to = "life_exp") |>
  mutate(year = as.integer(year)) |>
  ggplot(aes(x = year, y = life_exp, color = country)) +
  geom_line() +
  geom_point()
```

**Reshape to tidy, then analyze with dplyr/ggplot.** That is the workflow.

## When to go wide vs long

| Long (tidy) | Wide |
|-------------|------|
| Grouping, filtering, plotting by category | Human reading, dashboards |
| Modeling, joins | Correlation matrices |
| Time series with a `year` column | Spreadsheet-style reports |

Rule: **keep data long for analysis; widen only at the presentation layer.**

## Gotchas

- **`pivot_longer` outputs character names** — convert types explicitly.
- **`pivot_wider` with non-unique rows** silently makes list-columns. Check for warnings and use `values_fn`.
- **`cols` is required** in `pivot_longer`; `-id` is the common pattern.
- **`separate()` is superseded** — learn `separate_wider_delim()`.
- **`complete()` can explode row counts** if the grid is large. Estimate before running.
- **Reshaping loses nothing**, but stacking/nesting can hide information — always inspect before and after.

## Practice

1. Pivot the `wide` table to long and back, and confirm the round-trip preserves values.
2. Create a wide tibble of monthly sales for two products and pivot it to long.
3. Split a `"city, country"` column into two using `separate_wider_delim()`.
4. Combine `origin` and `dest` into a single `"route"` column with `unite()`.
5. Use `complete()` to show `n = 0` for every carrier-month combination that has no flights.
6. Explain why `pivot_wider()` might return a list-column and how `values_fn` fixes it.

## Takeaways

- `pivot_longer()` makes wide data tidy; `pivot_wider()` makes it readable.
- Reshape **first**, then use dplyr verbs — they need tidy structure.
- `separate_wider_*` and `unite()` split and combine columns cleanly.
- `complete()` fills structural gaps so counts and plots are honest.

**Next:** [Lesson 20 — Performance, debugging, and capstone](20-performance-and-capstone.md)
