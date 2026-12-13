# Lesson 3 — The pipe: `%>%` and `|>`

## The idea

A pipeline is just function composition, written in the order you think. The pipe takes the value on its left and inserts it as the **first argument** of the function on its right:

```r
x |> f(y)      # is exactly   f(x, y)
x %>% f(y)     # is exactly   f(x, y)
```

That one rule explains everything else. dplyr functions all take the data as their first argument, precisely so they can be piped.

## Without a pipe

```r
library(dplyr)
library(nycflights13)

step1 <- filter(flights, carrier == "UA")
step2 <- select(step1, origin, dest, dep_delay)
step3 <- arrange(step2, desc(dep_delay))
step3
```

Three intermediate objects you do not care about, three chances to reference the wrong one. Or, nested:

```r
arrange(select(filter(flights, carrier == "UA"), origin, dest, dep_delay), desc(dep_delay))
```

The nesting reads **inside-out**, which is not how humans read. With a pipe:

```r
flights |>
  filter(carrier == "UA") |>
  select(origin, dest, dep_delay) |>
  arrange(desc(dep_delay))
```

Read top to bottom, left to right. That is the difference.

## `%>%` vs `|>`: which one?

R has two pipes:

| | `%>%` (magrittr) | `|>` (native, R ≥ 4.1) |
|--|--|--|
| Comes from | `magrittr` / tidyverse | base R |
| Placeholder | `.` | `_` (and only as a *named* argument) |
| Works with `x$col` | yes: `df %>% .$col` | no |
| Syntax edge cases | flexible | stricter |
| Recommended default | legacy codebases | new code |

For learning, use `|>`. It ships with R, has no dependency, and is what modern style guides prefer. All dplyr code works with it:

```r
flights |> filter(month == 1) |> nrow()
```

`%>%` is still everywhere in books and old scripts, so you must recognize it. They are interchangeable for normal dplyr pipelines.

## Piping into non-first arguments with `%>%`

Sometimes the data is not the first argument. magrittr's `.` lets you place it anywhere:

```r
# base lm: lm(formula, data) — data is second
flights %>%
  filter(carrier == "AA") %>%
  lm(arr_delay ~ distance, data = .) %>%
  summary()
```

The native pipe only supports the placeholder as a **named argument**, and only once:

```r
flights |>
  filter(carrier == "AA") |>
  lm(arr_delay ~ distance, data = _) |>
  summary()
```

This is a common stumbling block. When you hit it, either name the argument (`data = _`) or use `%>%`.

## Side effects inside a pipe

You will sometimes want to peek at intermediate results without breaking the chain. Define a tiny helper that prints and returns its input:

```r
peek <- function(x, label = "") {
  cat(label, nrow(x), "rows\n")
  x
}

flights |>
  filter(month == 1) |>
  peek("after month filter:") |>
  summarise(avg = mean(dep_delay, na.rm = TRUE))
```

This works with **both** pipes because the data stays the first argument.

With `%>%` specifically, you can also use `%T>%` (tee) to run a side effect and pass the value through:

```r
flights %>%
  filter(month == 1) %T>%
  { print(nrow(.)) } %>%
  summarise(avg = mean(dep_delay, na.rm = TRUE))
```

Note: the native `|>` does **not** define `.`, so `{ print(nrow(.)); . }` only works with `%>%`. For teaching and debugging, a named helper (or an intermediate variable) is clearer than clever braces.

## Debugging a broken pipeline

When a chain errors, the error message points at the failing step. Read it from the **bottom up**.

```r
flights |>
  filter(month == 13) |>       # no rows — not an error, just empty
  summarise(n = n())
#> # A tibble: 1 × 1
#>       n
#>   <int>
#> 1     0
```

An empty result is often a silent logic bug, not a crash. To check where rows disappear, insert counts with the `peek()` helper:

```r
peek <- function(x, label = "") {
  cat(label, nrow(x), "rows\n")
  x
}

flights |>
  filter(month == 1) |>
  peek("after month filter:") |>
  filter(dep_delay > 60) |>
  peek("after delay filter:")
```

Another trick: comment out everything below the suspect line and run the partial chain. Pipes are easy to bisect.

## Style rules that pay off

1. **One verb per line.** When a step is long, wrap arguments inside the parentheses, not across verbs.
2. **Start a new line after the pipe**, not before it.
3. **Name the object you save.** `jan_flights <- ...`, not `df2`.
4. **Keep pipelines under ~8 steps.** Beyond that, save an intermediate with a meaningful name.
5. **Do not pipe a single function.** `flights |> filter(...)` is fine; `x |> mean()` is usually clearer as `mean(x)`.

```r
# Good
slow_flights <- flights |>
  filter(dep_delay > 60) |>
  arrange(desc(dep_delay))

# Fine, but unnecessary
m <- flights |> nrow()
n <- nrow(flights)   # clearer
```

## Pipes and arguments

Because the pipe injects into the first argument, you can still pass other arguments normally:

```r
flights |>
  summarise(
    avg_delay = mean(dep_delay, na.rm = TRUE),
    median_delay = median(dep_delay, na.rm = TRUE)
  )
```

And you can pipe into `ggplot2`:

```r
library(ggplot2)

penguins |>
  filter(!is.na(body_mass_g)) |>
  ggplot(aes(x = species, y = body_mass_g)) +
  geom_boxplot()
```

Note: `+` is ggplot's own "pipe", not the data pipe. Mixing `|>` and `+` is normal: `|>` feeds data, `+` adds layers.

## Gotchas

- **The native pipe has no `.`.** Use `_`, and only as a named argument.
- **`|>` cannot pipe into `$`.** `df |> $col` is invalid; use `df$col` or `pull(df, col)`.
- **Operator precedence.** Wrap complex right-hand sides in parentheses if unsure.
- **Piping `NULL`.** A verb that returns `NULL` (e.g. some base functions) ends the chain; check the step.
- **Assignment inside a pipe is discouraged.** Save the result at the end.

## Practice

1. Rewrite with a pipe:
   `arrange(select(filter(flights, origin == "JFK"), carrier, dest), dest)`
2. Write a 4-step pipeline on `penguins`: drop rows with missing `body_mass_g`, group by `species`, compute mean mass and count, arrange descending by mean.
3. Try `flights |> lm(arr_delay ~ distance, data = .)`. What error do you get, and how do you fix it? (Hint: native pipe wants `_`.)
4. Explain why `nrow(flights) |> filter(...)` makes no sense.

## Takeaways

- A pipe means "put the left value as the first argument on the right."
- `|>` is the modern default; `%>%` is the flexible older cousin with `.`.
- Pipelines read in execution order — that is their superpower for communication.
- Break chains to debug; do not be a hero about 20-step pipelines.

**Next:** [Lesson 4 — `filter()`](04-filter.md)
