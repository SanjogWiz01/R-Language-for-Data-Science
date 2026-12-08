# Binomial Distribution
# Counts successes in n independent Bernoulli trials.
# P(X=k) = C(n,k) * p**k * (1-p)**(n-k)
# Mean = n*p; Variance = n*p*(1-p).

from math import comb

n = 5       # number of trials
p = 0.6     # probability of success
k = 3       # required number of successes

probability = comb(n, k) * (p ** k) * ((1 - p) ** (n - k))

print(f"P(X={k}) =", probability)
print("Mean:", n * p)
print("Variance:", n * p * (1 - p))

try:
    from scipy.stats import binom
    print("SciPy PMF:", binom.pmf(k, n, p))
except ImportError:
    print("Install SciPy with: pip install scipy")
