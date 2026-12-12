# 2. Vectors and calculations

A vector is a one-dimensional sequence of values. It is one of R's most important building blocks. Create one with `c()`, short for combine:

```r
daily_steps <- c(3200, 5100, 4700, 6200)
```

Most basic vectors contain one kind of value. If you combine numbers and text, R converts the numbers to text so the vector can have one consistent type.

## Work with a whole vector

R applies many operations to each value in a vector. `daily_steps / 1000` converts every value to thousands of steps. `daily_steps >= 5000` returns a logical vector marking which days reached 5,000 steps.

Useful functions include `length()` for the number of values, `sum()` for their total, `mean()` for the arithmetic average, `median()` for the middle after sorting, `min()` and `max()` for the extremes, and `sort()` for ordering.

Use `seq()` to make a sequence and `rep()` to repeat values. R also has vectorized math such as `round()` and `sqrt()`.

## Summaries need context

The mean gives an overall average, but it can be pulled by unusually large or small values. The median is often a helpful comparison. Both describe only the values you collected; they do not explain why the values differ.

Run [`02_vectors_and_calculations.R`](02_vectors_and_calculations.R), then make a vector of your own and try the practice prompts.
