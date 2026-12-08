# Sample Space and Events
# Sample space contains every possible outcome.
# An event is a subset of the sample space.

sample_space = {1, 2, 3, 4, 5, 6}  # rolling a fair die
even_event = {2, 4, 6}

probability_even = len(even_event) / len(sample_space)

print("Sample space:", sample_space)
print("Even-number event:", even_event)
print("P(even):", probability_even)
