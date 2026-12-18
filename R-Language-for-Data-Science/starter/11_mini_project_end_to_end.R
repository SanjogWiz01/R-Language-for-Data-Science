# ============================================================
# 11 - MINI PROJECT: END-TO-END ANALYSIS
# Question: What drives fuel efficiency (mpg) in cars?
# Shows the whole junior data scientist workflow in one file.
# ============================================================
library(tidyverse)
library(broom)

# 1. LOAD ------------------------------------------------------------
cars <- mtcars |> rownames_to_column("model") |> as_tibble()

# 2. CLEAN -----------------------------------------------------------
cars <- cars |>
  mutate(
    cyl = factor(cyl),
    am  = factor(am, labels = c("Automatic", "Manual")),
    wt_kg = wt * 453.6
  )
stopifnot(!anyNA(cars))     # sanity check

# 3. EXPLORE ---------------------------------------------------------
cars |> group_by(cyl) |>
  summarise(n = n(), avg_mpg = mean(mpg), avg_hp = mean(hp))

ggplot(cars, aes(wt, mpg, color = cyl)) +
  geom_point(size = 3) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(title = "Heavier cars are less fuel efficient",
       x = "Weight (1000 lbs)", y = "MPG", color = "Cylinders") +
  theme_minimal()

# 4. TEST A HYPOTHESIS ----------------------------------------------
t.test(mpg ~ am, data = cars)     # do manual cars get better mpg?

# 5. MODEL -----------------------------------------------------------
model <- lm(mpg ~ wt + hp + am, data = cars)
tidy(model, conf.int = TRUE)
glance(model)

# 6. COMMUNICATE -----------------------------------------------------
# - Weight has the strongest negative effect on mpg.
# - After controlling for weight & hp, transmission type matters less.
# - Limitation: only 32 cars, so don't over-generalise.
# TIP: turn this into a report with R Markdown / Quarto (.qmd) -> HTML or PDF.
