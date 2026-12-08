# Mode
# Mode is the most frequently occurring value.

from collections import Counter

data = [2, 3, 3, 4, 4, 4, 5, 6]
counts = Counter(data)
highest_frequency = max(counts.values())
modes = [value for value, count in counts.items()
         if count == highest_frequency]

print("Frequency:", dict(counts))
print("Mode(s):", modes)
print("Frequency of mode:", highest_frequency)
