# 4. Measures of Center

A measure of center gives a typical value. The two most common are the mean and the median, and they answer slightly different questions.

- **Mean:** the sum divided by the count, `sum(x) / length(x)`. It uses every value and is sensitive to extreme values.
- **Median:** the middle value after sorting. Half the values are at or below it. It is resistant to outliers.
- **Mode:** the most frequent value or category. Useful for categorical data, less common for numeric summaries.

```r
x <- c(12, 15, 18, 21, 24, 27, 95)

mean(x)
median(x)
mean(x, trim = 0.1)   # trimmed mean: drop 10% from each tail
```

The mean is pulled upward by `95`, while the median stays near the middle of the main cluster. For skewed data such as income, house prices, or waiting times, the median often describes a typical case better. The mean still matters when you care about totals, such as total cost or total revenue.

## Choosing a summary

- Symmetric data with no strong outliers: mean and median are usually close.
- Skewed data or clear outliers: report the median, and possibly the mean too.
- Categorical data: report counts and proportions, not a mean.

No rule replaces looking at the data. Plot it before deciding.

```r
data(mtcars)
mean(mtcars$mpg)
median(mtcars$mpg)
```

**Practice:** Add a very large value to `x` and recompute the mean and median. Which moves more? Report both in a sentence and explain which you would prefer for this data.
