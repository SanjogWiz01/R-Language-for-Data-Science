# 8. Standardization and z-scores

A **z-score** expresses a value as the number of standard deviations it sits from the mean:

```text
z = (x - mean) / sd
```

Standardization removes the original units, so values from different variables can be compared. A z-score of `1.5` means "1.5 standard deviations above the mean" in that variable, regardless of whether the variable is measured in dollars, kilograms, or seconds.

```r
data(mtcars)

z_mpg <- (mtcars$mpg - mean(mtcars$mpg)) / sd(mtcars$mpg)
mean(z_mpg)   # approximately 0
sd(z_mpg)     # approximately 1

z_wt <- scale(mtcars$wt)
head(z_wt)
```

`scale()` standardizes using the sample SD, so the result has mean 0 and SD 1. It does not make the data normal, fix skew, or remove outliers. It only changes the units.

## The empirical rule

For data that are approximately normal:

- About 68% of values fall within 1 SD of the mean.
- About 95% fall within 2 SD.
- About 99.7% fall within 3 SD.

This rule depends on the normal shape. It can be badly wrong for skewed or clustered data, so check the distribution before using it.

Z-scores are also the basis for many test statistics and confidence intervals later. For now, treat them as a way to compare positions across variables.

```r
# Which is more unusual in this dataset: 30 mpg or a weight of 5.4?
(z1 <- (30 - mean(mtcars$mpg)) / sd(mtcars$mpg))
(z2 <- (5.4 - mean(mtcars$wt)) / sd(mtcars$wt))
```

The larger absolute z-score is farther from its variable's mean, though that does not by itself make it more important.

**Practice:** Standardize `mtcars$hp` and find the car with the largest z-score. Explain in one sentence what that score means.
