# Lesson 20 — Performance, debugging, and a full case study

## The idea

You now know the verbs. This final lesson turns knowledge into craft: how to make dplyr fast on large data, how to read its errors, how to avoid the traps that silently corrupt results, and how to run a complete analysis from question to conclusion.

```r
library(dplyr)
library(nycflights13)
library(palmerpenguins)
```

## Performance: where dplyr is fast and slow

dplyr is fast enough for most analyses up to a few million rows. It slows down when:

1. **Row-wise loops** (`rowwise()` over 300k rows with an expensive function).
2. **Huge cross joins** or joins with duplicate keys that multiply rows.
3. **`group_by()` with millions of tiny groups.**
4. **Repeated full-data copies** from very long pipelines.

### Measure, do not guess

```r
system.time({
  flights |> group_by(carrier) |> summarise(avg = mean(dep_delay, na.rm = TRUE))
})
```

Also useful:

```r
bench::mark(
  base   = tapply(flights$dep_delay, flights$carrier, mean),
  dplyr  = flights |> group_by(carrier) |> summarise(m = mean(dep_delay, na.rm = TRUE)),
  check  = FALSE
)
```

### Speed rules that actually help

```r
# 1. Filter early — shrink the data before grouping
flights |> filter(month == 1) |> group_by(carrier) |> summarise(n = n())

# 2. Select only needed columns before expensive steps
flights |> select(carrier, dep_delay) |> group_by(carrier) |> summarise(m = mean(dep_delay, na.rm = TRUE))

# 3. Prefer vectorized functions over rowwise
flights |> mutate(m = pmax(dep_delay, arr_delay, na.rm = TRUE))   # not rowwise()

# 4. Avoid recomputing the same summary repeatedly
flights |> group_by(carrier) |> mutate(avg = mean(dep_delay, na.rm = TRUE))  # once per group
```

### For genuinely big data

| Tool | When |
|------|------|
| `dtplyr` | Keep dplyr syntax, run on `data.table` backend |
| `data.table` | Maximum speed, steeper syntax |
| `arrow` / `duckdb` | Data bigger than RAM; SQL-like pushdown |
| `dbplyr` | Query a database with dplyr verbs (translates to SQL) |

`dtplyr` is the easiest upgrade — same code, faster engine:

```r
library(dtplyr)
library(data.table)

flights_dt <- lazy_dt(flights)
flights_dt |>
  group_by(carrier) |>
  summarise(n = n(), avg = mean(dep_delay, na.rm = TRUE)) |>
  as_tibble()
```

`dbplyr` lets you point dplyr at a database and it writes SQL:

```r
con <- DBI::dbConnect(RSQLite::SQLite(), "flights.sqlite")
tbl(con, "flights") |> group_by(carrier) |> summarise(n = n())   # runs in SQL
```

## Debugging dplyr errors

Read errors **bottom-up**: the last line usually names the problem, the lines above show the pipeline step.

### Common errors and their causes

```r
# could not find function "filter"
# -> library(dplyr) not loaded, or a typo

# object 'carrier' not found
# -> column name misspelled, or you used df$carrier inside a verb

# Error: `by` must be a join specification
# -> join keys missing / wrong type

# Error: Can't join `x$id` <int> with `y$id` <chr>
# -> key type mismatch; cast first

# Error: `n` must be a single number
# -> slice_head(n = c(1, 2)); pass one value

# Error: `case_when()` requires all outputs to be the same type
# -> mix of character and numeric branches
```

### The 60-second triage

1. **Run the pipeline in pieces.** Comment out everything after the failing verb.
2. **Check dimensions at each step** with `nrow()` / `glimpse()`.
3. **Test on a tiny sample** — `slice_head(n = 100)` — errors reproduce faster.
4. **Check `group_by()` state** — stray grouping changes results silently.
5. **Check types** — `glimpse()` before the failing step.

```r
debug_df <- flights |> filter(month == 1) |> slice_head(n = 50)
debug_df |> group_by(carrier) |> summarise(avg = mean(dep_delay, na.rm = TRUE))
```

## The silent bugs (worse than errors)

Errors tell you something is wrong. These do not:

| Bug | Symptom | Fix |
|-----|---------|-----|
| `NA` propagation | Means are `NA` | `na.rm = TRUE` + report missingness |
| `=` instead of `==` | Filter returns 0 or errors | Use `==` |
| Forgot `ungroup()` | Proportions all equal 1 | `ungroup()` or `.by` |
| Unsorted `lag()` | Nonsense "previous" values | `arrange()` first |
| Duplicate join keys | Row count explodes | Check `count(key)`; set `relationship` |
| `ifelse()` type coercion | Numbers become characters | `if_else()` |
| Integer division surprise | `5 / 2` is 2.5, but `%/%` is 2 | Know your operator |
| `NA` in `case_when` | Unexpected `NA`s | Add `TRUE ~` catch-all |

## A capstone analysis

**Question:** *Which airlines and routes are worst for delays, and is the problem the airline or the airport?*

### 1. Define the metric

Delay is right-skewed, so report the **median** and the **share over 15 minutes**, not just the mean.

```r
delay_summary <- flights |>
  filter(!is.na(dep_delay)) |>
  summarise(
    n = n(),
    mean_delay   = mean(dep_delay),
    median_delay = median(dep_delay),
    share_late   = mean(dep_delay > 15),
    p90          = quantile(dep_delay, 0.9)
  )
delay_summary
```

### 2. By airline

```r
by_carrier <- flights |>
  filter(!is.na(dep_delay)) |>
  group_by(carrier) |>
  summarise(
    n = n(),
    median_delay = median(dep_delay),
    share_late = mean(dep_delay > 15),
    .groups = "drop"
  ) |>
  left_join(airlines, by = "carrier") |>
  arrange(desc(share_late))
by_carrier
```

### 3. By origin airport

```r
by_origin <- flights |>
  filter(!is.na(dep_delay)) |>
  group_by(origin) |>
  summarise(share_late = mean(dep_delay > 15), n = n(), .groups = "drop") |>
  arrange(desc(share_late))
by_origin
```

### 4. Airline × origin: separate the effects

If an airline looks bad, is it the airline or the airport it flies from? Compare within airports:

```r
by_both <- flights |>
  filter(!is.na(dep_delay)) |>
  group_by(carrier, origin) |>
  summarise(n = n(), share_late = mean(dep_delay > 15), .groups = "drop") |>
  filter(n >= 500) |>                     # avoid tiny, noisy cells
  arrange(origin, desc(share_late))
by_both
```

If a carrier is bad at **every** origin, suspect the carrier. If it is bad only at one origin, suspect the airport or the routes.

### 5. Worst routes

```r
worst_routes <- flights |>
  filter(!is.na(arr_delay)) |>
  group_by(origin, dest) |>
  summarise(n = n(), median_arr = median(arr_delay), .groups = "drop") |>
  filter(n >= 200) |>
  arrange(desc(median_arr)) |>
  slice_head(n = 10)
worst_routes
```

### 6. Add context: distance and season

```r
flights |>
  filter(!is.na(dep_delay)) |>
  mutate(season = case_when(
    month %in% c(12, 1, 2) ~ "winter",
    month %in% c(3, 4, 5)  ~ "spring",
    month %in% c(6, 7, 8)  ~ "summer",
    TRUE                   ~ "autumn"
  )) |>
  group_by(season) |>
  summarise(share_late = mean(dep_delay > 15), .groups = "drop") |>
  arrange(desc(share_late))
```

### 7. Write the conclusion in plain language

> Delays are concentrated in a few carriers and at specific airports. Carrier X has the highest share of late departures, but this is partly explained by its concentration at the most congested origin. Routes longer than 1,500 miles have a higher median arrival delay, and summer shows the largest share of late departures. Because departure delay is right-skewed, the median and the share over 15 minutes are more trustworthy summaries than the mean.

Notice what the conclusion does: it names **magnitude**, **uncertainty** (small cells filtered out), **confounding** (airport vs. airline), and **limitations** (skew). That is what separates analysis from arithmetic.

## A reusable analysis checklist

1. **Ask a specific question** with a measurable answer.
2. **Inspect** the data: `glimpse()`, missingness, types.
3. **Clean** with `filter`, `mutate`, `distinct` — document each rule.
4. **Reshape** to tidy if needed.
5. **Join** reference tables; verify cardinality.
6. **Group and summarise**; report n, center, spread, missingness.
7. **Visualize** to check the summary (Lesson 19 + ggplot2).
8. **Sanity-check** totals: do parts sum to the whole?
9. **Explain** in plain language, with limitations.

## Common code smells in dplyr pipelines

```r
# Smell: too many steps in one pipe, unreadable
flights |> filter(...) |> mutate(...) |> group_by(...) |> summarise(...) |>
  left_join(...) |> mutate(...) |> filter(...) |> arrange(...) |> head()

# Fix: name meaningful intermediate results
clean <- flights |> filter(!is.na(dep_delay))
summary <- clean |> group_by(carrier) |> summarise(...)
summary |> left_join(airlines, by = "carrier") |> arrange(desc(n))
```

```r
# Smell: df$ inside verbs
flights |> filter(flights$month == 1)   # redundant, fragile
# Fix:
flights |> filter(month == 1)
```

```r
# Smell: counting rows after a join to "dedupe"
x |> left_join(y, by = "id") |> distinct(id, .keep_all = TRUE)
# Fix: understand why the join multiplied rows first
```

## Practice

1. Time three ways to compute mean delay per carrier: base `tapply`, dplyr, and `dtplyr`. Compare.
2. Break a working pipeline on purpose three ways (missing `package`, wrong column, type mismatch) and write down each error message.
3. Extend the capstone: add a `distance_band` column and show the share of late flights by band.
4. Find the airport with the worst `share_late`, controlling for carrier (i.e., within-carrier comparison).
5. Write a 150-word conclusion for the capstone in plain language, naming one limitation.

## Takeaways

- Measure performance before optimizing; filter and select early, avoid `rowwise()`.
- Read errors bottom-up, shrink the data, and bisect the pipeline.
- Silent bugs (grouping, `NA`, joins, ordering) cause more damage than errors.
- A good analysis reports **n, center, spread, missingness, and limitations** — with a plain-language conclusion.

**You finished the course.** Go back to any lesson and rebuild its examples from memory. That is the real test.
