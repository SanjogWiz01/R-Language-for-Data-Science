# 1. R syntax and your first variables

R is a programming language that can calculate, organize information, and help answer questions with data. You can type a line into the R console, or save many lines in an `.R` script and run them in order.

## Expressions, comments, and assignment

An expression asks R to do something. If you type `2 + 3`, R calculates it and prints `5`. A comment begins with `#`; it is a note for people and is not run as code.

Use the assignment arrow `<-` to keep a value in an object (a named piece of information):

```r
hours_studied <- 4
hours_studied
```

The first line assigns the number `4` to `hours_studied`. The second line asks R to show that value. You can update an object by assigning it again.

## Names and types

Choose names that describe the information. R is case-sensitive, so `score` and `Score` are separate names. Names can contain letters, numbers, dots, and underscores, but should start with a letter or a dot that is not followed by a number. Use `<-` for assignment rather than `=` while learning; `=` is also used to name function arguments.

Common basic types:

- Numeric values such as `3.5` (and whole numbers such as `3`).
- Integers explicitly marked with `L`, such as `3L`.
- Text (character values) inside quotes, such as `"R learner"`.
- Logical values `TRUE` and `FALSE`.

Use `class()` to see an object's broad type and `typeof()` to inspect its underlying storage type. Use `str()` to get a compact look at its structure.

## Functions and help

A function performs an operation. Put its inputs inside parentheses: `sqrt(9)` returns the square root of 9. Function arguments can be named, as in `round(3.14159, digits = 2)`. Read a function's help page by typing `?round` in the R console.

Run [`01_syntax_and_variables.R`](01_syntax_and_variables.R), then change the values and try the prompts at the bottom.
