# Quartiles and Percentiles
# Quartiles divide sorted data into four parts.
# Q1 = 25th percentile, Q2 = median, Q3 = 75th percentile.

data = [5, 8, 10, 12, 15, 18, 20, 25]

try:
    import numpy as np
    print("Q1:", np.percentile(data, 25))
    print("Q2 / Median:", np.percentile(data, 50))
    print("Q3:", np.percentile(data, 75))
    print("90th percentile:", np.percentile(data, 90))
except ImportError:
    print("Install NumPy with: pip install numpy")
