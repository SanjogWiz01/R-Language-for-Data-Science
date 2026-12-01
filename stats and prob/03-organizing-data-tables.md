# 3. Organizing Data with Tables

Before calculating averages, count things. Frequency tables show how often each category occurs and reveal data quality problems such as impossible values, rare labels, and missing groups.

```r
data(mtcars)

table(mtcars$cyl)                              # counts
prop.table(table(mtcars$cyl))                  # proportions
round(prop.table(table(mtcars$cyl)) * 100, 1)  # percentages
cumsum(table(mtcars$cyl))                      # cumulative counts
```

A **relative frequency** is a count divided by the total. Always keep the denominator in view: "30% of respondents" means little if you do not know how many respondents there were.

## Two-way tables

A two-way table cross-tabulates two categorical variables.

```r
table(mtcars$cyl, mtcars$am)
addmargins(table(mtcars$cyl, mtcars$am))
```

Rows and columns are easier to compare when you use row or column percentages:

```r
round(prop.table(table(mtcars$cyl, mtcars$am), margin = 1) * 100, 1)
```

`margin = 1` gives row percentages; `margin = 2` gives column percentages. Choose based on which group is the natural denominator for your question.

## Good habits

- Report counts with percentages.
- Label groups clearly and consistently.
- Check for missing values before trusting a table; `table()` silently drops `NA` unless you use `useNA = "ifany"`.
- Be cautious with very small cells; a percentage from three cases is unstable.

**Practice:** Make a table of `mtcars$gear` and a two-way table of `gear` by `cyl`. Compute row percentages and describe the largest difference in one sentence.
