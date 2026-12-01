# 7. Shape of a Distribution

A distribution describes which values occur and how often. Shape is about the pattern: where the bulk of the data sits, how long the tails are, and whether there are separate clusters.

Common descriptions:

- **Symmetric:** the left and right sides mirror each other.
- **Right-skewed:** a long tail toward larger values; the mean is usually above the median.
- **Left-skewed:** a long tail toward smaller values; the mean is usually below the median.
- **Unimodal:** one main peak. **Bimodal:** two peaks, which can signal two mixed groups.
- **Outliers and gaps:** isolated values or empty regions that deserve investigation.

```r
data(mtcars)

hist(mtcars$mpg,
     breaks = 10,
     main = "Fuel economy",
     xlab = "Miles per gallon")

plot(density(mtcars$mpg),
     main = "Smoothed distribution of mpg",
     xlab = "Miles per gallon")
```

Histograms depend on the number and placement of bins. Try several `breaks` values. A shape that appears with one binning but disappears with another is not a stable finding.

## Why plot before summarizing

A mean and SD can hide a lot. Two very different distributions can have the same mean and nearly the same SD, especially if one is bimodal. Plots reveal clusters, gaps, and outliers that numerical summaries miss.

Do not assume a distribution is normal just because it looks roughly bell-shaped in a small sample. Sample size, measurement scale, and the data collection process all matter. Better to describe what you see than to force a label.

```r
boxplot(mpg ~ cyl, data = mtcars,
        main = "Fuel economy by cylinder group",
        xlab = "Cylinders",
        ylab = "Miles per gallon")
```

**Practice:** Make a histogram of `mtcars$wt` with three different bin counts. Describe the shape each time and note what changes.
