# Lesson 1 — Why dplyr, and the tidyverse idea

## The idea

Before dplyr, working with data frames in R looked like this:

```r
# base R: filter flights in January, keep two columns, sort by delay
result <- flights[flights$month == 1 & flights$dep_delay > 60,
                  c("carrier", "dep_delay")]
result <- result[order(-result$dep_delay), ]
```

It works, but it is dense. The question is buried inside brackets. There are three `[ ]` and an `&`, and the order of operations matters. Now imagine 15 such steps chained together. This is the "bracket soup" problem.

dplyr replaces that with a **grammar**: a small set of verbs, each doing one thing, connected by a pipe.

```r
library(dplyr)

flights |>
  filter(month == 1, dep_delay > 60) |>
  select(carrier, dep_delay) |>
  arrange(desc(dep_delay))
```

Read it out loud: *take flights, filter to January and delays over 60, select carrier and delay, arrange with biggest delays first*. The code now reads like the question.

That is the whole pitch. dplyr is not faster to type — it is **faster to read, easier to change, and harder to get wrong**.

## The tidyverse

dplyr is one package inside the **tidyverse**, a family of packages that share a design philosophy:

| Package | Job |
|---------|-----|
| `dplyr` | Manipulate rows, columns, groups |
| `tidyr` | Reshape wide/long, separate/combine |
| `readr` | Read CSV/TSV fast and predictably |
| `ggplot2` | Grammar of graphics for plots |
| `stringr` | Consistent string functions |
| `purrr` | Functional programming (map, etc.) |
| `tibble` | Modern data frames |
| `forcats` | Factors |

They share **naming conventions**: functions are verbs, arguments are nouns, and the first argument is always the data.

```r
filter(flights, month == 1)   # data first
select(flights, carrier)
mutate(flights, speed = distance / air_time)
```

This consistency means once you learn one verb, the mental muscle carries to all the others.

## Installing and loading

```r
# one-time
install.packages("tidyverse")

# per session
library(tidyverse)   # loads many packages, prints a startup message
```

If you only want dplyr:

```r
install.packages("dplyr")
library(dplyr)
```

Pro tip: `library(tidyverse)` loads ~9 packages at once, which is convenient for learning but can create **name conflicts**. If you see:

```text
Attaching package: 'dplyr'
The following objects are masked from 'package:stats':
    filter, lag
```

...that means `dplyr::filter` is now shadowing `stats::filter`. In data work that is exactly what you want. If you ever need the original, use the namespace: `stats::filter()`.

You can check what version you have:

```r
packageVersion("dplyr")
```

## The core verbs at a glance

dplyr's "five verbs" are the backbone of almost every analysis:

```r
filter()     # rows that match a condition
select()     # columns to keep (or drop)
arrange()    # sort rows
mutate()     # add or change columns
summarise()  # reduce many rows to summary values
```

Then `group_by()` turns verbs into "do this per group," and joins bring in other tables.

Here is everything in one pipeline:

```r
library(nycflights13)

flights |>
  filter(!is.na(dep_delay)) |>                 # rows
  mutate(speed_mph = distance / (air_time / 60)) |>  # new column
  group_by(carrier) |>                         # per airline
  summarise(
    n_flights  = n(),                          # counts
    avg_speed  = mean(speed_mph, na.rm = TRUE)
  ) |>
  arrange(desc(avg_speed))                     # sort
```

That single pipeline answers: *"Which airline flies fastest on average?"* — and every line is one obvious idea.

## Why not just use base R?

You absolutely can. Base R is powerful and always available. But:

| Task | Base R | dplyr |
|------|--------|-------|
| Filter rows | `df[df$x > 5 & !is.na(df$x), ]` | `filter(df, x > 5)` |
| Add column | `df$new <- df$a / df$b` | `mutate(df, new = a / b)` |
| Per-group mean | `tapply(df$y, df$g, mean)` | `df \|> group_by(g) \|> summarise(m = mean(y))` |
| Multiple steps | nested brackets | readable pipe |

dplyr also handles missing values, grouped operations, joins, and window functions with far less code. The trade-off is speed on enormous data (millions of rows) — see Lesson 20 for `data.table`/`dtplyr`.

## A word on "tidy data"

dplyr works best on **tidy** data:

1. Each **variable** is a column.
2. Each **observation** is a row.
3. Each **type of observational unit** is a table.

`flights` is tidy: one row per flight, one column per variable (`carrier`, `dep_delay`, `distance`, ...). When your data is tidy, each verb becomes obvious. Lesson 2 goes deeper.

## Gotchas for beginners

- **`library(dplyr)` must run before any verb.** Otherwise: `could not find function "filter"`.
- **First argument is always the data.** `filter(month == 1)` alone is an error; write `filter(flights, month == 1)`.
- **`=` is not `==`.** Assignment vs comparison. Inside `filter`, always use `==`.
- **Quotes matter.** `filter(flights, carrier == "UA")` — strings need quotes; column names do not.
- **dplyr does not modify your data in place.** It returns a new data frame. Save it with `<-` if you need it later.

```r
jan <- flights |> filter(month == 1)   # jan now holds the result
```

## Practice

1. Load `nycflights13` and run `glimpse(flights)`. How many rows and columns?
2. Write a pipeline that keeps only flights to `"LAX"`, selects `carrier`, `dep_delay`, and sorts by `dep_delay` descending.
3. Explain in one sentence what `flights |> filter(distance > 1000) |> nrow()` returns.
4. Rewrite this base R line with dplyr:
   `flights[flights$origin == "JFK", c("flight", "dest")]`

## Takeaways

- dplyr is a **grammar**: a verb per job, always data-first, chained by a pipe.
- You read a pipeline top to bottom like a recipe — that is the point.
- Tidy data (one row per observation, one column per variable) makes every verb natural.
- dplyr returns new objects; it never silently mutates your original data.

**Next:** [Lesson 2 — Tibbles and tidy data](02-tibbles-and-tidy-data.md)
