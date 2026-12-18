# ============================================================
# 02 - DATA STRUCTURES
# Vectors, factors, matrices, lists, data frames
# ============================================================

# ---------------- VECTORS ----------------
nums <- c(10, 20, 30, 40, 50)
chars <- c("a", "b", "c")
1:10
seq(0, 100, by = 25)
seq_len(5)
rep(c("x", "y"), times = 3)
rep(c("x", "y"), each = 2)

length(nums)
nums[1]            # R is 1-indexed!
nums[2:4]
nums[-1]           # all but first
nums[nums > 25]    # logical filtering
nums * 2           # vectorised operations
sum(nums); mean(nums); median(nums); sd(nums); var(nums)
min(nums); max(nums); range(nums); cumsum(nums)
sort(c(3, 1, 2), decreasing = TRUE)
rev(nums); which(nums > 25); which.max(nums)

# Named vector
ages <- c(Ram = 25, Sita = 30, Hari = 22)
ages["Sita"]
names(ages)

# ---------------- FACTORS ----------------
sizes <- factor(c("small", "large", "medium", "small"),
                levels = c("small", "medium", "large"), ordered = TRUE)
levels(sizes)
table(sizes)
as.integer(sizes)

# ---------------- MATRICES ----------------
m <- matrix(1:6, nrow = 2, ncol = 3)
m
dim(m); t(m)
m[1, ]       # first row
m[, 2]       # second column
m[2, 3]
m %*% t(m)   # matrix multiplication
rownames(m) <- c("r1", "r2")
apply(m, 1, sum)   # row sums
apply(m, 2, mean)  # column means

# ---------------- LISTS ----------------
person <- list(name = "Sanjog", age = 22, skills = c("R", "SQL", "Excel"))
person$name
person[["age"]]
person$skills[2]
person$city <- "Pokhara"    # add element
str(person)                 # structure of any object

# ---------------- DATA FRAMES ----------------
df <- data.frame(
  id     = 1:5,
  name   = c("Ram", "Sita", "Hari", "Gita", "Shyam"),
  score  = c(88, 92, 79, 95, 60),
  passed = c(TRUE, TRUE, TRUE, TRUE, FALSE)
)
df
str(df)          # types of each column
summary(df)      # quick stats
head(df, 3); tail(df, 2)
nrow(df); ncol(df); dim(df); names(df)

df$score               # one column
df[2, ]                # one row
df[df$score > 80, ]    # filter rows
df[, c("name", "score")]
df$grade <- ifelse(df$score >= 90, "A", ifelse(df$score >= 80, "B", "C"))
df[order(-df$score), ]   # sort descending

# Tibble = modern data frame (prints nicer)
library(tibble)
tb <- as_tibble(df)
tb
glimpse(tb)
