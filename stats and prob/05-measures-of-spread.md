# 5. Measures of Spread

Center alone is incomplete. Two groups can share a mean while one is tightly clustered and the other is highly variable. Spread describes how far values typically sit from the center.

- **Range:** maximum minus minimum. Simple, but driven by two values.
- **Interquartile range (IQR):** the middle 50% of the data, from the 25th to the 75th percentile. Resistant to outliers.
- **Variance:** the average squared distance from the mean. Units are squared, which makes it hard to interpret directly.
- **Standard deviation (SD):** the square root of variance, back in the original units.
- **Coefficient of variation (CV):** SD divided by the mean, often shown as a percentage. Useful for comparing variability across variables with different units, but only when the mean is positive and meaningful.

```r
x <- c(12, 15, 18, 21, 24, 27, 95)

range(x)
diff(range(x))
IQR(x)
var(x)
sd(x)
sd(x) / mean(x) * 100
```

## Why divide by n - 1?

When you calculate a sample variance, you divide the sum of squared deviations by `n - 1` rather than `n`. The sample mean is estimated from the same data, so the deviations are slightly too small. Dividing by `n - 1` corrects for this and gives an unbiased estimate of the population variance under simple random sampling.

The SD has the same units as the data, which is why it is usually easier to explain than variance. It is sensitive to outliers; the IQR is more robust. Report the measure that matches the shape of the data and the question.

```r
data(mtcars)
sd(mtcars$mpg)
IQR(mtcars$mpg)
```

**Practice:** Compare the SD and IQR of a symmetric variable and a skewed one. Which summary changes more when you add an extreme value?
