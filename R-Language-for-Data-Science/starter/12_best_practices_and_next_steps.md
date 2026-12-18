# Best Practices & Next Steps

## Good habits
- Use **RStudio Projects** and relative paths (`here::here()`).
- Start scripts with `library()` calls; keep one script = one purpose.
- Use `set.seed()` for anything random.
- Name things clearly: `snake_case`, e.g. `clean_sales_data`.
- Comment the *why*, not the *what*.
- Never overwrite raw data: save cleaned data separately.
- Use the pipe (`|>`) to make code read top to bottom.
- Version control with Git, commit often.
- Style code with `styler::style_file()` and `lintr`.

## Common errors & fixes
| Error | Usual cause |
|---|---|
| `could not find function "x"` | Package not loaded: `library(pkg)` |
| `object 'x' not found` | Typo or code not run yet |
| `there is no package called 'x'` | `install.packages("x")` |
| `non-numeric argument to binary operator` | Column is character; use `as.numeric()` |
| `NAs introduced by coercion` | Bad text values when converting to numbers |
| `replacement has X rows, data has Y` | Length mismatch when adding a column |
| `cannot open file` | Wrong working directory / path |

## Debugging tools
`print()`, `str()`, `traceback()`, `browser()`, `debug(fn)`, RStudio breakpoints.

## Reporting
- **R Markdown / Quarto** for reproducible reports
- **Shiny** for interactive apps
- **flexdashboard** for dashboards

## Suggested learning path
1. Finish scripts 01 to 11 here, run line by line.
2. Redo the mini project on a **Kaggle** dataset.
3. Learn **SQL** (juniors are expected to know it).
4. Learn **Git/GitHub** and **Quarto**.
5. Learn **tidymodels** for ML.
6. Build 3 portfolio projects, each with a README, a question, and insights.

## Free resources
- *R for Data Science (2e)* by Wickham et al.: https://r4ds.hadley.nz
- *Advanced R*: https://adv-r.hadley.nz
- *Hands-On Programming with R*
- Tidyverse docs: https://www.tidyverse.org
- Posit cheatsheets: https://posit.co/resources/cheatsheets/
- Practice: Kaggle, TidyTuesday, Swirl (`install.packages("swirl")`)
