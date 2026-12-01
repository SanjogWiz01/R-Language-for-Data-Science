# 1. What Statistics Is

Statistics is the study of collecting, summarizing, and drawing conclusions from data. It gives you a disciplined way to answer questions when the answer is not obvious and when the data are incomplete.

Two broad branches matter:

- **Descriptive statistics** summarize the data you actually observed: tables, plots, averages, spread, and percentages.
- **Inferential statistics** use a sample to say something about a larger population, always with uncertainty.

Probability connects the two. It is the language for describing chance and uncertainty, which is why probability models appear throughout statistics.

## A simple workflow

1. Ask a clear question.
2. Decide what data would help answer it.
3. Inspect the data for errors and missing values.
4. Summarize and plot the data.
5. Choose a method and state its assumptions.
6. Explain the result in plain language, including limits.

## A first example

```r
scores <- c(72, 85, 91, 68, 94)

mean(scores)     # center
median(scores)   # middle value
sd(scores)       # spread
range(scores)    # minimum and maximum
```

These numbers describe the five scores. They do not tell you who took the test, how the scores were produced, or whether the group is representative of anyone else. A summary is a tool, not a conclusion.

Always ask how the data were collected. A precise calculation from a biased sample is still biased.

**Practice:** Run the code, then change one score to `0` and to `100`. Which summaries change the most? Which change the least? Write a sentence explaining why.
