# ============================================================
# 01 - R BASICS
# Topics: console, assignment, data types, operators, packages
# ============================================================

# ---- Comments start with # ----

# ---- Arithmetic ----
5 + 3; 10 - 4; 6 * 7; 20 / 3
20 %/% 3     # integer division -> 6
20 %% 3      # modulo (remainder) -> 2
2 ^ 10       # power -> 1024
sqrt(16); abs(-5); round(3.14159, 2); exp(1); log(100, base = 10)

# ---- Assignment (use <- by convention) ----
x <- 10
y = 5            # works, but <- is the R style
name <- "Sanjog"
is_student <- TRUE

# ---- Data types (atomic) ----
class(42)          # numeric
class(42L)         # integer
class("hello")     # character
class(TRUE)        # logical
class(3 + 2i)      # complex
class(NULL)        # NULL
NA                 # missing value
typeof(x); is.numeric(x); is.character(name)

# ---- Type conversion ----
as.numeric("3.14")
as.integer(7.9)        # 7 (truncates)
as.character(100)
as.logical("TRUE")
as.numeric("abc")      # NA with a warning

# ---- Comparison & logical operators ----
5 == 5; 5 != 3; 5 > 3; 5 <= 3
TRUE & FALSE           # AND
TRUE | FALSE           # OR
!TRUE                  # NOT
5 %in% c(1, 5, 9)      # membership

# ---- Getting help ----
# ?mean            # help page for a function
# help("mean")
# example(mean)    # run examples
# ??regression     # search help

# ---- Packages ----
# install.packages("tidyverse")   # install ONCE
library(tidyverse)                # load EVERY session
# Core packages used in this folder:
# install.packages(c("tidyverse", "lubridate", "janitor", "skimr", "caret", "corrplot"))

# ---- Working directory ----
getwd()
# setwd("path/to/folder")   # prefer RStudio Projects (.Rproj) instead

# ---- Print / paste ----
print("Hello, Data Science!")
cat("My name is", name, "\n")
paste("Value of x is", x)
paste0("no", "space")
sprintf("Pi is approximately %.3f", pi)

# ---- Useful environment commands ----
ls()          # list objects
rm(y)         # remove object
# rm(list = ls())   # clear everything
