# Mean (Arithmetic Average)
# Formula: mean = sum(values) / number_of_values

data = [12, 15, 18, 20, 25]
mean_value = sum(data) / len(data)

print("Data:", data)
print("Mean:", mean_value)

# NumPy version (optional)
try:
    import numpy as np
    print("Mean using NumPy:", np.mean(data))
except ImportError:
    print("Install NumPy with: pip install numpy")
