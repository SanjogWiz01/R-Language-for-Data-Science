# Lesson 2 — Tibbles and tidy data

## The idea

dplyr verbs return **tibbles**, the tidyverse's modern data frame. A tibble is still a data frame — everything that works on `data.frame` mostly works on it — but it fixes several paper cuts that make base data frames annoying.

```r
library(dplyr)
library(nycflights13)

flights          # prints as a tibble: 336,776 x 19
class(flights)
#> [1] "tbl_df"     "tbl"        "data.frame"
```

Notice it says `336,776 x 19` instead of printing 336,776 rows. That is the first win.

## What a tibble does differently

### 1. It prints only what fits

```r
flights
#> # A tibble: 336,776 × 19
#>    year month   day dep_time sched_dep_time dep_delay arr_time ...
#>   <int> <int> <int>    <int>          <int>     <dbl>    <int>
#> 1  2013     1     1      517            515         2      830
#> 2  2013     1     1      533            529         4      850
#> ...
#> # ℹ 336,766 more rows
#> # ℹ 12 more variables: ...
```

You see the **type** under each column name (`<int>`, `<dbl>`, `<chr>`, `<date>`), the dimensions, and a preview. No accidental 10,000-line dump into your console.

You can control the preview:

```r
options(tibble.print_max = 20)   # show up to 20 rows
print(flights, n = 3, width = 80)
```

### 2. It never changes column names

Base data frames convert names to valid R identifiers unless you tell them not to:

```r
df <- data.frame(`my column` = 1:3, check.names = FALSE)
# tibble is the same by default:
tb <- tibble(`my column` = 1:3)
tb$`my column`
```

Tibbles keep whatever name you gave and let you reference awkward names with backticks.

### 3. Subsetting is stricter and safer

```r
flights[, "carrier"]        # returns a tibble (a data frame of one column)
flights[["carrier"]]        # returns the actual vector
flights$carrier             # also the vector
```

With base data frames, `df[, "x"]` can silently drop to a vector, which breaks downstream code. Tibbles always return a tibble from `[` unless you use `[[` or `$`. Predictable.

### 4. No partial matching

Base R lets `df$car` return `df$carrier` if unambiguous. Tibbles refuse:

```r
flights$car
#> NULL
```

This sounds annoying; it is actually a feature. Typos fail loudly instead of returning the wrong column.

### 5. It handles list-columns gracefully

A tibble can hold a list in a column (useful for nested models, multiple values per row):

```r
tb <- tibble(
  id = 1:2,
  values = list(c(1, 2, 3), c(10, 20))
)
tb
```

## Creating tibbles

```r
library(tibble)

# from scratch, columns built top to bottom
people <- tibble(
  name = c("Ada", "Grace", "Alan"),
  born = c(1815, 1906, 1912),
  field = c("math", "computing", "computing")
)

# recycling: length-1 values repeat
tibble(x = 1:5, y = 0)   # y becomes 0,0,0,0,0

# from vectors
tibble(a = 1:3, b = a * 10)   # later columns can use earlier ones
```

Convert existing objects:

```r
as_tibble(mtcars)
as_tibble(iris)
```

## Inspecting data like a scientist

These are the functions you will run first on *any* new dataset:

```r
glimpse(flights)     # columns, types, sample values (transposed)
head(flights)        # first 6 rows
tail(flights)        # last 6 rows
dim(flights)         # rows, columns
names(flights)       # column names
nrow(flights); ncol(flights)
summary(flights)     # per-column summary (from base R)
```

`glimpse()` is the workhorse. It answers "what am I holding?" in one screen:

```r
glimpse(flights)
#> Rows: 336,776
#> Columns: 19
#> $ year           <int> 2013, 2013, 2013, ...
#> $ month          <int> 1, 1, 1, 1, ...
#> $ day            <int> 1, 1, 1, 1, ...
#> $ dep_delay      <dbl> 2, 4, 2, 7, ...
#> $ carrier        <chr> "UA", "UA", "AA", ...
```

Also useful:

```r
n_distinct(flights$carrier)   # how many unique carriers?
table(flights$month)          # counts per month
anyNA(flights)                # any missing values at all?
colSums(is.na(flights))       # missing count per column
```

## Tidy data: the shape dplyr wants

A dataset is **tidy** when:

1. Each **variable** is a column.
2. Each **observation** is a row.
3. Each **observational unit** is a table.

`penguins` is tidy:

```r
library(palmerpenguins)
glimpse(penguins)
#> Rows: 344
#> Columns: 8
#> $ species           <fct> Adelie, Adelie, ...
#> $ island            <fct> Torgersen, Torgersen, ...
#> $ bill_length_mm    <dbl> 39.1, 39.5, ...
#> $ body_mass_g       <int> 3750, 3800, ...
```

One row = one penguin. One column = one measurement. Easy.

Now consider **untidy** data:

```r
wide <- tibble(
  country = c("Norway", "Canada"),
  `2019` = c(5.4, 5.6),
  `2020` = c(5.3, 5.5)
)
```

Here the *year* is hidden in the column names. This is "wide" data. It is not wrong — it is just not tidy, and verbs like `group_by(year)` cannot work. Lesson 19 (`pivot_longer`) fixes it:

```r
library(tidyr)
wide |> pivot_longer(-country, names_to = "year", values_to = "life_exp")
```

Rule of thumb: **reshape first, then manipulate.**

## Reading data into tibbles

```r
library(readr)

# readr returns tibbles and guesses types cleanly
df <- read_csv("data/my_file.csv")

# base R also works; wrap it to get a tibble
df <- as_tibble(read.csv("data/my_file.csv"))
```

`read_csv` prints the column types it inferred — always check them. A column of ZIP codes read as a number loses leading zeros; fix with `col_types = cols(zip = col_character())`.

## Gotchas

- **Tibbles are not a different language.** Anything that takes a data frame takes a tibble.
- **`[` vs `[[`.** `tb["x"]` gives a tibble; `tb[["x"]]` and `tb$x` give the vector.
- **Printing is not storing.** `flights` in the console just previews; the data is all there.
- **`summary()` on a tibble can be long.** Use `glimpse()` first.
- **Factors vs characters.** `penguins$species` is a factor; `flights$carrier` is a character. This matters in `arrange()` and `count()`. Lesson 6 covers it.

## A first "data audit" script

Run this on any new dataset:

```r
audit <- function(df) {
  cat("Dimensions:", nrow(df), "rows x", ncol(df), "cols\n")
  cat("Missing cells:", sum(is.na(df)), "\n")
  print(glimpse(df))
}

audit(flights)
audit(penguins)
```

## Practice

1. Run `glimpse(penguins)`. How many rows have a missing `body_mass_g`? (Hint: `sum(is.na(penguins$body_mass_g))`.)
2. Create a tibble of three friends with columns `name`, `age`, `likes_r` (logical).
3. Convert `mtcars` to a tibble and `glimpse()` it. Which columns are numeric?
4. Take the `wide` example above and explain in your own words why `group_by(year)` fails on it.

## Takeaways

- Tibbles are data frames with better printing, stricter subsetting, and no name mangling.
- `glimpse()` is your first move on any dataset.
- dplyr is designed for **tidy** data; reshape untidy data before you manipulate it.
- Check column **types**, not just values. Types decide what verbs can do.

**Next:** [Lesson 3 — The pipe](03-the-pipe.md)
