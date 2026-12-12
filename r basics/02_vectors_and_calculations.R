# Lesson 2: vectors, element-wise operations, and summaries

# c() combines several values into one vector.
daily_steps <- c(3200, 5100, 4700, 6200, 8100, 3900)
daily_steps

# Basic inspection and summaries.
length(daily_steps)
sum(daily_steps)
mean(daily_steps)
median(daily_steps)
min(daily_steps)
max(daily_steps)
sort(daily_steps)

# Arithmetic and comparisons happen value by value.
steps_in_thousands <- daily_steps / 1000
steps_in_thousands
reached_goal <- daily_steps >= 5000
reached_goal
sum(reached_goal) # TRUE counts as 1, FALSE as 0 in this sum.

# Build simple vectors from patterns.
weekdays <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat")
1:6
seq(from = 0, to = 10, by = 2)
rep("practice", times = 3)

# When different types are combined, R coerces them to a common type.
mixed_values <- c(1, 2, "three")
mixed_values
typeof(mixed_values)

# Practice:
# 1. Create a vector of five quiz scores.
# 2. Calculate its mean and median. Which better represents your scores?
# 3. Count how many scores are at least 70.
# 4. Convert scores to percentages if they were out of 120.
# 5. Try c(1, TRUE, "hello") and inspect typeof() to see type conversion.
