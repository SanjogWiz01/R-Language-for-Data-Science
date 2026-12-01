# 2. Populations, Samples, and Variables

The **population** is the complete group you want to learn about. The **sample** is the part you actually observe. Because measuring a whole population is often impossible, we use samples and report uncertainty.

- A **parameter** describes a population, such as the true mean income of a city.
- A **statistic** describes a sample, such as the mean income of 500 surveyed households.

The sample mean is an estimate of the population mean. A good sample is collected in a way that represents the population; a large but biased sample can still be badly wrong.

## Cases and variables

Each row of a dataset is usually a **case** or **observational unit**: a person, car, store, or day. Each column is a **variable**: a characteristic measured for every case.

Variables come in types:

- **Categorical:** labels or groups, such as `cyl` (4, 6, 8 cylinders) or `am` (automatic, manual).
- **Numeric:** quantities you can add and average, such as `mpg` or `wt`.
  - **Discrete:** countable values, often whole numbers.
  - **Continuous:** values on a smooth scale, limited only by measurement precision.

Variables can also be **explanatory** (used to explain or predict) or **response** (the outcome of interest). The same variable can play either role depending on the question.

## Inspecting a dataset in R

```r
data(mtcars)

str(mtcars)          # structure and types
head(mtcars)         # first rows
nrow(mtcars)         # number of cases
ncol(mtcars)         # number of variables
table(mtcars$cyl)    # counts for a categorical variable
class(mtcars$cyl)    # numeric in this dataset, though it is a group label
```

Notice that `cyl` is stored as a number but represents groups. Treating it as numeric would be a modeling choice, not a neutral one.

**Practice:** Pick a dataset you know. Write down its population, one case, one categorical variable, one numeric variable, and the question you would ask.
