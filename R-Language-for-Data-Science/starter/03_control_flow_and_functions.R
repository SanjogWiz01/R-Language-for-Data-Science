# ============================================================
# 03 - CONTROL FLOW, LOOPS & FUNCTIONS
# ============================================================

# ---------------- if / else ----------------
score <- 85
if (score >= 90) {
  print("Grade A")
} else if (score >= 80) {
  print("Grade B")
} else {
  print("Grade C")
}

# Vectorised version
ifelse(c(50, 75, 95) >= 70, "pass", "fail")

# Multi-case: switch
day_type <- function(d) {
  switch(d,
         "Sat" = , "Sun" = "Weekend",
         "Mon" = , "Tue" = , "Wed" = , "Thu" = , "Fri" = "Weekday",
         "Unknown")
}
day_type("Sat")

# ---------------- Loops ----------------
for (i in 1:3) print(paste("Iteration", i))

fruits <- c("apple", "banana", "mango")
for (f in fruits) cat("I like", f, "\n")

count <- 0
while (count < 3) {
  count <- count + 1
  print(count)
}

# next / break
for (i in 1:10) {
  if (i %% 2 == 0) next   # skip evens
  if (i > 7) break        # stop
  print(i)
}

# ---------------- Functions ----------------
add <- function(a, b = 10) {
  a + b           # last expression is returned
}
add(5)
add(5, 3)
add(b = 1, a = 2)

# Return multiple values with a list
describe <- function(x) {
  list(mean = mean(x), sd = sd(x), n = length(x))
}
describe(c(1, 2, 3, 4, 10))

# Input checks & errors
safe_sqrt <- function(x) {
  if (!is.numeric(x)) stop("x must be numeric")
  if (any(x < 0)) warning("negative values -> NaN")
  sqrt(x)
}

# Anonymous functions
(function(x) x^2)(4)
sq <- \(x) x^2            # R >= 4.1 shorthand
sq(5)

# ---------------- apply family (loop alternatives) ----------------
nums <- 1:5
sapply(nums, function(x) x^2)          # returns vector
lapply(nums, function(x) x^2)          # returns list
vapply(nums, function(x) x^2, numeric(1))
Map(function(a, b) a + b, 1:3, 4:6)
sapply(mtcars[, 1:3], mean)            # mean of each column

# ---------------- purrr (tidyverse) ----------------
library(purrr)
map_dbl(mtcars[, 1:3], mean)
map(1:3, ~ .x * 10)

# ---------------- Error handling ----------------
result <- tryCatch({
  log(-1)
}, warning = function(w) {
  message("Caught warning: ", conditionMessage(w)); NA
}, error = function(e) {
  message("Caught error: ", conditionMessage(e)); NA
}, finally = {
  message("Done.")
})

# ---------------- Pipes ----------------
# Native pipe |> (R >= 4.1)  or magrittr %>% (tidyverse)
c(1, 4, 9) |> sqrt() |> sum()
