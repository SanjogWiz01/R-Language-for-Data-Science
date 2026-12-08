# Bernoulli Distribution
# One trial with two outcomes: success (1) or failure (0).
# P(X=1)=p and P(X=0)=1-p.
# Mean = p; Variance = p(1-p).

p = 0.7
probability_success = p
probability_failure = 1 - p
mean = p
variance = p * (1 - p)

print("P(success):", probability_success)
print("P(failure):", probability_failure)
print("Mean:", mean)
print("Variance:", variance)

try:
    from scipy.stats import bernoulli
    print("P(X=1) using SciPy:", bernoulli.pmf(1, p))
except ImportError:
    print("Install SciPy with: pip install scipy")
