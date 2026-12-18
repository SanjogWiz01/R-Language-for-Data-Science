# ============================================================
# 05 - DATA WRANGLING & CLEANING (dplyr + tidyr + janitor)
# This is the skill juniors use MOST. Master it.
# ============================================================
library(tidyverse)
library(janitor)

# Messy demo data
raw <- tibble(
  `Employee Name` = c("Ram ", "sita", "HARI", "Gita", "Gita", NA),
  Dept            = c("HR", "IT", "IT", "Sales", "Sales", "HR"),
  `Salary ($)`    = c(500, 700, NA, 650, 650, 480),
  Joined          = c("2020-01-15", "2019-06-01", "2021-03-20",
                      "2018-11-11", "2018-11-11", "2022-07-30")
)

# ---------------- Clean names ----------------
df <- raw |> clean_names()        # employee_name, dept, salary, joined
names(df)

# ---------------- Inspect ----------------
glimpse(df)
summary(df)
colSums(is.na(df))                # missing values per column
get_dupes(df)                     # find duplicate rows

# ---------------- The 6 core dplyr verbs ----------------
df |> filter(dept == "IT", salary > 600)          # rows
df |> select(employee_name, salary)               # columns
df |> select(-joined)                             # drop column
df |> arrange(desc(salary))                       # sort
df |> mutate(salary_k = salary / 1000)            # new column
df |> group_by(dept) |> summarise(
  n = n(), avg_salary = mean(salary, na.rm = TRUE)
)

# ---------------- More dplyr ----------------
df |> rename(name = employee_name)
df |> distinct()
df |> count(dept, sort = TRUE)
df |> slice_max(salary, n = 2)
df |> mutate(level = case_when(
  salary >= 650 ~ "High",
  salary >= 500 ~ "Medium",
  TRUE          ~ "Low"
))
df |> mutate(across(where(is.character), str_trim))
df |> mutate(rank = row_number(desc(salary)))
df |> group_by(dept) |> mutate(pct_of_dept = salary / sum(salary, na.rm = TRUE))

# ---------------- Missing values ----------------
df |> drop_na()                                   # remove rows with NA
df |> drop_na(salary)                             # only check one column
df |> mutate(salary = replace_na(salary, median(salary, na.rm = TRUE)))
df |> filter(!is.na(employee_name))

# ---------------- Full cleaning pipeline ----------------
clean <- raw |>
  clean_names() |>
  distinct() |>
  drop_na(employee_name) |>
  mutate(
    employee_name = str_to_title(str_trim(employee_name)),
    salary        = replace_na(salary, median(salary, na.rm = TRUE)),
    joined        = ymd(joined)
  )
clean

# ---------------- Joins ----------------
depts <- tibble(dept = c("HR", "IT", "Sales"),
                head = c("Asha", "Bikash", "Chitra"))
left_join(clean, depts, by = "dept")      # keep all rows on the left
inner_join(clean, depts, by = "dept")     # only matches
full_join(clean, depts, by = "dept")
anti_join(clean, depts, by = "dept")      # rows with no match
# Different key names: by = c("id" = "emp_id")

# ---------------- Reshaping (tidyr) ----------------
wide <- tibble(student = c("A", "B"), math = c(90, 80), sci = c(85, 95))
long <- wide |> pivot_longer(cols = c(math, sci),
                             names_to = "subject", values_to = "score")
long
long |> pivot_wider(names_from = subject, values_from = score)

# Split / combine columns
tibble(full = c("Ram Sharma", "Sita Thapa")) |>
  separate(full, into = c("first", "last"), sep = " ")
tibble(a = "x", b = "y") |> unite("ab", a, b, sep = "-")

# ---------------- Binding ----------------
bind_rows(clean, clean)    # stack rows
bind_cols(clean, id = 1:nrow(clean))
