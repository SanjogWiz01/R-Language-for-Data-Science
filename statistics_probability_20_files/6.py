# Standard Deviation
# Standard deviation is the square root of variance.

data = [10, 20, 30, 40, 50]
mean_value = sum(data) / len(data)
population_variance = sum((x - mean_value) ** 2 for x in data) / len(data)
std_dev = population_variance ** 0.5

print("Mean:", mean_value)
print("Population variance:", population_variance)
print("Population standard deviation:", std_dev)

try:
    import numpy as np
    print("NumPy population SD:", np.std(data))
    print("NumPy sample SD:", np.std(data, ddof=1))
except ImportError:
    print("Install NumPy with: pip install numpy")
