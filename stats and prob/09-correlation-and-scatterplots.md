# 9. Correlation and Scatterplots

Two numeric variables may move together. A **scatterplot** is the first step: it shows the direction, strength, and shape of the relationship, plus outliers and clusters.

```r
data(mtcars)

plot(mtcars$wt, mtcars$mpg,
     main = "Weight and fuel economy",
     xlab = "Weight (1000 lbs)",
     ylab = "Miles per gallon")
```

The **correlation coefficient** summarizes the strength of a *linear* relationship. Pearson's `r` ranges from `-1` to `1`:

- `r` near `1`: strong positive linear association.
- `r` near `-1`: strong negative linear association.
- `r` near `0`: little linear association, though a strong curved relationship could still exist.

```r
cor(mtcars$wt, mtcars$mpg)
cor(mtcars$wt, mtcars$mpg, method = "spearman")
```

Spearman's correlation uses ranks and captures monotonic relationships that need not be linear. It is less sensitive to extreme values, but it is not a cure for a bad plot.

## What correlation does not tell you

- It does not prove causation. A third variable may drive both, or the direction may be reversed.
- It does not describe a curved relationship well. Always plot.
- It is sensitive to outliers. One point can move `r` a lot.
- It depends on the range of the data. Restricting the range can weaken or strengthen the observed correlation.

The square of Pearson's `r` is the proportion of variance in one variable linearly associated with the other in a simple regression. That is a useful summary, but it is not a measure of cause.

**Practice:** Make scatterplots for `mpg` against `hp` and `wt`. Compute both Pearson and Spearman correlations. Which relationship looks more linear, and does the choice of method change your description?
