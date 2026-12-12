# Lesson 4: ask, inspect, summarize, visualize, explain
# mtcars is included with base R; no download or package is required.

# Question: in this small historical dataset, how are engine size and mpg related?
data(mtcars)

# Inspect the data before calculating.
dim(mtcars)
names(mtcars)
str(mtcars)
head(mtcars)
summary(mtcars)

# Overall summaries for miles per gallon (mpg).
mean(mtcars$mpg)
median(mtcars$mpg)

# Compare average mpg for cars with different cylinder counts.
aggregate(mpg ~ cyl, data = mtcars, FUN = mean)
aggregate(mpg ~ cyl, data = mtcars, FUN = median)

# A scatterplot helps us see whether larger engine displacement tends to
# appear alongside higher or lower mpg in these observations.
plot(
  x = mtcars$disp,
  y = mtcars$mpg,
  xlab = "Engine displacement",
  ylab = "Fuel efficiency (miles per gallon)",
  main = "Engine displacement and fuel efficiency",
  pch = 19,
  col = "steelblue"
)

# Correlation summarizes the direction and strength of a linear association.
cor(mtcars$disp, mtcars$mpg)

# Write your interpretation in plain language:
# What pattern do you see? What does this dataset let you say?
# What can it not establish about all cars or cause and effect?

# Practice:
# 1. Compare average horsepower (hp) by cylinder count using aggregate().
# 2. Plot horsepower against mpg and label both axes.
# 3. Write one sentence describing an observed pattern and one limitation.
