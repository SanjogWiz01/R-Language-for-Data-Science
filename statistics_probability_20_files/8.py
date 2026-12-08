# IQR and Outlier Detection
# IQR = Q3 - Q1
# Common rule: outliers are below Q1 - 1.5*IQR or above Q3 + 1.5*IQR.

data = [10, 12, 13, 14, 15, 16, 18, 100]

try:
    import numpy as np
    q1, q3 = np.percentile(data, [25, 75])
    iqr = q3 - q1
    lower = q1 - 1.5 * iqr
    upper = q3 + 1.5 * iqr
    outliers = [x for x in data if x < lower or x > upper]

    print("Q1:", q1, "Q3:", q3)
    print("IQR:", iqr)
    print("Lower fence:", lower, "Upper fence:", upper)
    print("Outliers:", outliers)
except ImportError:
    print("Install NumPy with: pip install numpy")
