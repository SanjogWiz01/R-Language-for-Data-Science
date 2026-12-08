# Random Variables
# A random variable assigns a numerical value to each outcome.

# Example: X = number of heads in two fair coin tosses.
outcomes = ["HH", "HT", "TH", "TT"]
x_values = [outcome.count("H") for outcome in outcomes]

for outcome, x in zip(outcomes, x_values):
    print(outcome, "-> X =", x)

# Probability distribution for X:
from collections import Counter
counts = Counter(x_values)
total = len(outcomes)

for value in sorted(counts):
    print(f"P(X={value}) = {counts[value] / total:.2f}")
