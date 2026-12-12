# Lesson 1: syntax, variables, types, and functions
# Run a few lines at a time. Predict the result before running each example.

# R evaluates expressions and prints the result.
2 + 3
10 / 2
3 ^ 2

# A comment starts with # and is ignored by R.

# Assignment stores a value under a descriptive name.
learner_name <- "R learner"
study_hours <- 4
lesson_number <- 1L
ready_to_learn <- TRUE

learner_name
study_hours
lesson_number
ready_to_learn

# R is case-sensitive: these are two different objects.
score <- 82
Score <- 95
score
Score

# Inspect types and structure.
class(learner_name)
typeof(study_hours)
str(ready_to_learn)

# Functions take inputs and return results.
sqrt(81)
round(3.14159, digits = 2)

# Practice:
# 1. Make an object called my_goal and assign it a sentence in quotes.
# 2. Store your age as a number, then use class() to inspect it.
# 3. Calculate how many minutes are in study_hours (assume an hour is 60 min).
# 4. Change study_hours and rerun the calculation.
# 5. In the console, type ?round and find out what digits controls.
