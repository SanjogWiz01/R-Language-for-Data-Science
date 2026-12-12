# Lesson 3: data frames, inspection, selection, and missing values

# Each row is a fictional learner; each column is one variable.
learners <- data.frame(
  name = c("Ari", "Bea", "Cam", "Dev", "Eli"),
  study_hours = c(2, 5, 3, NA, 4),
  quiz_score = c(68, 91, 77, 84, NA),
  completed = c(FALSE, TRUE, TRUE, TRUE, FALSE)
)

# Inspect the table before working with it.
learners
head(learners)
dim(learners)
nrow(learners)
ncol(learners)
names(learners)
str(learners)
summary(learners)

# Select columns and rows.
learners$name
learners[1, ]                 # first row, all columns
learners[, "quiz_score"]      # all rows, one column
learners[learners$completed, ] # rows where completed is TRUE
learners[learners$study_hours >= 3, ] # missing comparisons are NA

# Locate missing values and summarize while handling them explicitly.
is.na(learners$quiz_score)
sum(is.na(learners$quiz_score))
mean(learners$quiz_score) # NA appears because one score is missing.
mean(learners$quiz_score, na.rm = TRUE)

# Add a logical column: R compares each score with 70.
learners$passed <- learners$quiz_score >= 70
learners$passed
learners

# Practice:
# 1. Add a fictional learner with a name, study hours, score, and completion.
# 2. Select only learners who completed the course and have a score >= 75.
# 3. Check missing values in study_hours and quiz_score.
# 4. Why might a score be missing? Write one possible explanation as a comment.
