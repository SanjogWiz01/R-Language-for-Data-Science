# 4. Your first data science workflow

Data science starts with a question, not a complicated function. This lesson uses R's built-in `mtcars` data so there is no file to download or package to install. The data describe fuel use and other characteristics for 32 car models from a historical dataset.

## A simple workflow

1. **Ask a focused question.** Here: in this small dataset, how are engine size and fuel efficiency related?
2. **Inspect the data.** Check the number of rows and columns, names, structure, and a few values.
3. **Summarize.** Calculate the mean and median miles per gallon (mpg), then compare mpg across the number of cylinders.
4. **Visualize.** Make a scatterplot of engine displacement (`disp`) and mpg.
5. **Describe carefully.** The plot may show an association. It does not prove that engine size alone causes a change in fuel use. These are a small set of older car models, not a random sample of all cars today.

In base R, `aggregate()` can calculate a summary by group, and `plot()` creates a basic scatterplot. `cor()` calculates a linear correlation when its inputs have no missing values; correlation describes a pattern, not a cause.

Run [`04_first_data_workflow.R`](04_first_data_workflow.R). Read the comments, then change the question or grouping variable and describe what changes.
