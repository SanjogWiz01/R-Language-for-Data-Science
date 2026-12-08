# Population Variance
# Variance measures the average squared distance from the mean.
# Population variance divides by N.

data = [10, 12, 14, 16, 18]
mean_value = sum(data) / len(data)

variance = sum((x - mean_value) ** 2 for x in data) / len(data)

print("Mean:", mean_value)
print("Population variance:", variance)

# For sample variance, divide by (N - 1), not N.
