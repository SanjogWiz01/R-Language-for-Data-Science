# 6. Quantiles, Percentiles, and Boxplots

A **quantile** cuts ordered data into parts. The median is the 50th percentile: roughly half the values are below it. Other common cuts are the 25th percentile (first quartile, Q1) and the 75th percentile (third quartile, Q3).

```r
data(mtcars)
mpg <- mtcars$mpg

quantile(mpg, probs = c(0.25, 0.5, 0.75))
summary(mpg)
fivenum(mpg)   # min, Q1, median, Q3, max
```

The **five-number summary** is minimum, Q1, median, Q3, maximum. It gives a compact picture of center, spread, and range without assuming a particular shape.

## The IQR outlier rule

A common rule flags values below `Q1 - 1.5 * IQR` or above `Q3 + 1.5 * IQR`. The cutoff is a convention, not a law. A flagged value may be a recording error, a rare but real case, or the most important observation in the data. Investigate before removing anything.

```r
q <- quantile(mpg, probs = c(0.25, 0.75))
iqr <- diff(q)
lower <- q[1] - 1.5 * iqr
upper <- q[2] + 1.5 * iqr
mpg[mpg < lower | mpg > upper]
```

## Reading a boxplot

A boxplot draws the box from Q1 to Q3, with a line at the median. Whiskers usually extend to the most extreme values within 1.5 IQR of the box, and points beyond the whiskers are drawn individually.

```r
boxplot(mpg,
        main = "Fuel economy of mtcars",
        ylab = "Miles per gallon")
```

Different quantile algorithms can give slightly different answers on small datasets. That is a detail of the calculation, not a reason to avoid quantiles. For most summaries the difference is tiny.

**Practice:** Compute the five-number summary and the IQR outlier cutoffs for `mtcars$wt`. Make a boxplot and describe the center, spread, and any flagged points.
