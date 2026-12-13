# dplyr: The Complete Course in 20 Lessons

A deep, hands-on tour of `dplyr`, the grammar of data manipulation in R. This folder is written for curious, enthusiastic data science students who want to go far beyond "copy the code and hope it runs." Every lesson explains **what** a verb does, **why** it is designed that way, **how** it behaves on messy real data, and **when** to reach for something else.

By the end you will be able to take a raw data frame, ask a precise question, and answer it with a short, readable, reproducible pipeline.

## Who this is for

- You know a little base R (vectors, data frames, `$`, `[`).
- You have run `mean()`, `summary()`, and maybe `plot()`.
- You want to think in **verbs** and **pipelines**, not loops and brackets.
- You like understanding the edge cases, not just the happy path.

## Setup (do this once)

```r
install.packages(c(
  "tidyverse",       # dplyr, tidyr, ggplot2, readr, ...
  "nycflights13",    # flights, airlines, airports, planes, weather
  "palmerpenguins",  # penguins
  "babynames"        # babynames
))
```

Then in every session:

```r
library(dplyr)
```

The lessons mainly use two datasets you should load first:

```r
library(nycflights13)   # flights: 336,776 rows x 19 columns
library(palmerpenguins) # penguins: 344 rows x 8 columns
```

## The 20 lessons

| # | Lesson | Core verbs and ideas |
|---|--------|----------------------|
| 1 | [Why dplyr and the tidyverse](01-why-dplyr-and-the-tidyverse.md) | Design philosophy, grammar of data manipulation, installing, first pipeline |
| 2 | [Tibbles and tidy data](02-tibbles-and-tidy-data.md) | `tibble`, `glimpse`, printing, tidy structure, importing data |
| 3 | [The pipe: `%>%` and `|>`](03-the-pipe.md) | Chaining, readability, native pipe rules, debugging a chain |
| 4 | [`filter()`: choosing rows](04-filter.md) | Logical operators, `%in%`, `between()`, `NA`, De Morgan's laws |
| 5 | [`select()`: choosing columns](05-select.md) | Tidyselect helpers, renaming, reordering, negative selection |
| 6 | [`arrange()`: sorting rows](06-arrange.md) | `desc()`, multiple keys, `NA` placement, factors |
| 7 | [`mutate()`: creating columns](07-mutate.md) | Vectorization, `if_else`, `case_when`, `.before`/`.after`/`.keep` |
| 8 | [`summarise()`: reducing to facts](08-summarise.md) | `n()`, `na.rm`, one-row-per-group results, summary design |
| 9 | [`group_by()`: split-apply-combine](09-group-by.md) | Groups, `.groups`, `ungroup`, grouped `mutate`, grouped `filter` |
| 10 | [`across()`: column-wise power](10-across.md) | `where(is.numeric)`, multiple functions, `.names`, `pick()` |
| 11 | [Counting: `count()` and friends](11-counting.md) | `count`, `tally`, `add_count`, `n_distinct`, `add_tally` |
| 12 | [`distinct()` and duplicates](12-distinct.md) | Unique rows, `.keep_all`, deduplication strategy |
| 13 | [Slicing rows: `slice_*()`](13-slicing.md) | `slice_head/tail/min/max/sample`, `slice(1)`, `top_n` |
| 14 | [Column management: `rename`, `relocate`, `pull`](14-column-management.md) | Renaming, moving, extracting a vector, `rename_with` |
| 15 | [Row-wise work: `rowwise()` and `c_across()`](15-rowwise.md) | When vectorization fails, rowwise maths, list-columns |
| 16 | [Joins I: mutating joins](16-joins-mutating.md) | `left_join`, `inner_join`, `full_join`, `right_join`, keys, suffixes |
| 17 | [Joins II: filtering joins and set ops](17-joins-filtering.md) | `semi_join`, `anti_join`, `bind_rows`, `union`, `intersect` |
| 18 | [Window functions and ranking](18-window-functions.md) | `lag`, `lead`, cumulative sums, `row_number`, `dense_rank`, `ntile` |
| 19 | [Reshaping with tidyr (the dplyr companion)](19-reshaping.md) | `pivot_longer`, `pivot_wider`, `separate`, `unite`, nesting |
| 20 | [Performance, debugging, and a full case study](20-performance-and-capstone.md) | `dtplyr`, `rowwise` pitfalls, error reading, end-to-end EDA |

## How to use each lesson

Every lesson follows the same rhythm:

1. **The idea** — a short explanation in plain language.
2. **Run it** — copy the code into an R script and execute it. Change the numbers.
3. **Gotchas** — the mistakes that actually bite people.
4. **Practice** — small exercises with hints.
5. **Takeaways** — the three things to remember.

Do not read these like a novel. Type the code, break it on purpose, read the error messages. That is where the learning happens.

## The one mental model to keep

dplyr gives you **one verb per job**. You rarely need to remember syntax; you need to remember *which verb answers which question*.

| Question | Verb |
|----------|------|
| Which rows? | `filter()` |
| Which columns? | `select()` |
| In what order? | `arrange()` |
| What new values? | `mutate()` |
| What single number per group? | `summarise()` |
| Do it per group | `group_by()` |
| Add data from another table | `*_join()` |
| Reuse a row's neighbors | window functions |

Everything else in this course is detail, edge cases, and taste. Enjoy the journey.
