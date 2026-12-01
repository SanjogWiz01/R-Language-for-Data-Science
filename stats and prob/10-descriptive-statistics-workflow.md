# 10. A Descriptive Statistics Workflow

This lesson puts the ideas together into a repeatable descriptive analysis. The goal is to answer "what does this variable look like?" before moving on to models or tests.

## Step 1: Inspect the data

```r
data(mtcars)

str(mtcars)
summary(mtcars)
sum(is.na(mtcars))        # total missing values
sum(duplicated(mtcars))   # duplicated rows, if relevant
```

Check units, coding, missing values, and impossible values before summarizing anything.

## Step 2: Plot first

```r
hist(mtcars$mpg,
     breaks = 10,
     main = "Distribution of fuel economy",
     xlab = "Miles per gallon")

boxplot(mtcars$mpg,
        main = "Fuel economy",
        ylab = "Miles per gallon")
```

Plots reveal shape, outliers, and clusters that a table of numbers can hide.

## Step 3: Summarize center and spread

```r
mpg <- mtcars$mpg

data.frame(
  n = length(mpg),
  mean = mean(mpg),
  median = median(mpg),
  sd = sd(mpg),
  iqr = IQR(mpg),
  min = min(mpg),
  max = max(mpg)
)

quantile(mpg, probs = c(0.25, 0.5, 0.75))
```

Report the count `n`. A mean without a sample size is hard to judge, and a mean without spread can be misleading.

## Step 4: Compare groups when there is a grouping variable

```r
table(mtcars$cyl)

aggregate(mpg ~ cyl, data = mtcars, FUN = mean)
aggregate(mpg ~ cyl, data = mtcars, FUN = sd)
boxplot(mpg ~ cyl, data = mtcars,
        xlab = "Cylinders",
        ylab = "Miles per gallon")
```

## Step 5: Describe relationships

```r
plot(mtcars$wt, mtcars$mpg)
cor(mtcars$wt, mtcars$mpg)
```

## Step 6: Write the interpretation

Use a short template:

- **Question:** What are we describing?
- **Data:** How many cases, which variables, and what units?
- **Center and spread:** Which summaries, and why those?
- **Shape:** Symmetric, skewed, clustered, outliers?
- **Limits:** Missing data, sampling concerns, and what the summaries do not show.

Example: "Fuel economy in `mtcars` has a median of about 19.2 mpg and an IQR of about 7.4 mpg. The distribution is right-skewed, with a few high values. These are 32 cars from a 1974 dataset, so the results describe this sample, not all cars today."

## Checklist

- [ ] I inspected types and missing values.
- [ ] I plotted before summarizing.
- [ ] I reported `n`, center, spread, and shape.
- [ ] I used units and a sensible number of decimals.
- [ ] I avoided causal language for observational data.
- [ ] I stated at least one limitation.

**Practice:** Run the full workflow for `mtcars$hp`. Then repeat it for `mpg` grouped by `am`, and write a short paragraph in your learning log.
