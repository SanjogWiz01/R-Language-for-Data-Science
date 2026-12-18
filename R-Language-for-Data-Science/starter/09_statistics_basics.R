# ============================================================
# 09 - STATISTICS FOR DATA SCIENCE
# Descriptive stats, distributions, hypothesis tests, regression
# ============================================================
library(tidyverse)

# ---------------- Descriptive ----------------
x <- mtcars$mpg
mean(x); median(x); sd(x); var(x); IQR(x)
quantile(x, c(.1, .25, .5, .75, .9))
# Mode (R has no built-in)
get_mode <- function(v) { u <- unique(v); u[which.max(tabulate(match(v, u)))] }
get_mode(mtcars$cyl)

# Skewness idea: mean > median -> right skew
# z-score
z <- (x - mean(x)) / sd(x)

# ---------------- Distributions ----------------
set.seed(42)                       # reproducibility!
rnorm(5, mean = 0, sd = 1)         # random normal
dnorm(0)                           # density
pnorm(1.96)                        # P(Z <= 1.96) ~ 0.975
qnorm(0.975)                       # quantile ~ 1.96
runif(3); rbinom(5, size = 10, prob = 0.5); rpois(5, lambda = 3)
sample(1:10, 4)                    # random sample

# ---------------- Normality ----------------
shapiro.test(x)                    # p > 0.05 -> looks normal
qqnorm(x); qqline(x)

# ---------------- Hypothesis tests ----------------
# t-test: compare two means
t.test(mpg ~ am, data = mtcars)
# paired t-test: t.test(before, after, paired = TRUE)
# Chi-square: relationship between 2 categorical variables
chisq.test(table(mtcars$cyl, mtcars$am))
# ANOVA: compare 3+ means
a <- aov(Sepal.Length ~ Species, data = iris)
summary(a)
TukeyHSD(a)
# Non-parametric alternative
wilcox.test(mpg ~ am, data = mtcars)
# Correlation test
cor.test(mtcars$wt, mtcars$mpg)

# HOW TO READ: p < 0.05 -> evidence against the null hypothesis.
# Also report effect size & confidence interval, not just p.

# ---------------- Confidence interval ----------------
t.test(x)$conf.int

# ---------------- Linear regression ----------------
fit <- lm(mpg ~ wt + hp, data = mtcars)
summary(fit)          # coefficients, R-squared, p-values
coef(fit); confint(fit)
predict(fit, newdata = data.frame(wt = 3, hp = 120))
par(mfrow = c(2, 2)); plot(fit); par(mfrow = c(1, 1))   # diagnostics

# tidy output
# install.packages("broom")
broom::tidy(fit); broom::glance(fit)

# ---------------- Logistic regression (binary target) ----------------
logit <- glm(am ~ wt + hp, data = mtcars, family = binomial)
summary(logit)
exp(coef(logit))                                    # odds ratios
probs <- predict(logit, type = "response")
pred  <- ifelse(probs > 0.5, 1, 0)
table(Predicted = pred, Actual = mtcars$am)         # confusion matrix
mean(pred == mtcars$am)                             # accuracy
