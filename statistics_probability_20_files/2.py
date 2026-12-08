# Median
# The median is the middle value after sorting the data.

data = [12, 7, 19, 4, 15]
sorted_data = sorted(data)
n = len(sorted_data)

if n % 2 == 1:
    median = sorted_data[n // 2]
else:
    median = (sorted_data[n // 2 - 1] + sorted_data[n // 2]) / 2

print("Sorted data:", sorted_data)
print("Median:", median)

# Try an even-sized dataset too.
