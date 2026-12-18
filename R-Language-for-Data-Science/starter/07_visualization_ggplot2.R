# ============================================================
# 07 - DATA VISUALISATION WITH ggplot2
# Grammar: ggplot(data, aes(x, y)) + geom_*() + labs() + theme_*()
# ============================================================
library(tidyverse)

# ---------------- Scatter ----------------
ggplot(mtcars, aes(x = wt, y = mpg)) +
  geom_point(aes(color = factor(cyl)), size = 3) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(title = "Weight vs Fuel Efficiency",
       subtitle = "mtcars dataset",
       x = "Weight (1000 lbs)", y = "Miles per gallon",
       color = "Cylinders") +
  theme_minimal()

# ---------------- Histogram & density ----------------
ggplot(mtcars, aes(mpg)) +
  geom_histogram(bins = 10, fill = "steelblue", color = "white")
ggplot(mtcars, aes(mpg)) + geom_density(fill = "tomato", alpha = 0.5)

# ---------------- Bar charts ----------------
ggplot(mtcars, aes(x = factor(cyl))) + geom_bar()           # counts
mtcars |> group_by(cyl) |> summarise(avg = mean(mpg)) |>
  ggplot(aes(x = factor(cyl), y = avg)) + geom_col(fill = "darkgreen")

# ---------------- Box / violin ----------------
ggplot(iris, aes(Species, Sepal.Length, fill = Species)) +
  geom_boxplot(show.legend = FALSE)
ggplot(iris, aes(Species, Sepal.Length)) + geom_violin() + geom_jitter(width = .1, alpha = .4)

# ---------------- Line chart ----------------
ggplot(economics, aes(date, unemploy)) + geom_line(color = "firebrick")

# ---------------- Facets (small multiples) ----------------
ggplot(mtcars, aes(wt, mpg)) + geom_point() + facet_wrap(~ cyl)
ggplot(mpg, aes(displ, hwy)) + geom_point() + facet_grid(drv ~ cyl)

# ---------------- Heatmap / correlation ----------------
cor_df <- as.data.frame(as.table(cor(mtcars)))
ggplot(cor_df, aes(Var1, Var2, fill = Freq)) +
  geom_tile() +
  scale_fill_gradient2(low = "blue", mid = "white", high = "red") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

# ---------------- Customisation ----------------
p <- ggplot(mpg, aes(class)) + geom_bar(fill = "skyblue") +
  coord_flip() +
  labs(title = "Cars by class", x = NULL, y = "Count") +
  theme_classic(base_size = 14)
p

# ---------------- Save ----------------
dir.create("plots", showWarnings = FALSE)
ggsave("plots/cars_by_class.png", p, width = 7, height = 5, dpi = 300)

# ---------------- Base R quick plots (good for fast checks) ----------------
plot(mtcars$wt, mtcars$mpg)
hist(mtcars$mpg)
boxplot(mpg ~ cyl, data = mtcars)
pairs(mtcars[, 1:4])

# ---------------- Extras to explore ----------------
# plotly::ggplotly(p)        -> interactive charts
# patchwork::(p1 | p2)       -> combine plots
# scales::percent_format()   -> nice axis labels
# shiny                      -> interactive dashboards
