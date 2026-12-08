# Addition Rule of Probability
# P(A union B) = P(A) + P(B) - P(A intersection B)
# If A and B are mutually exclusive, intersection probability is 0.

p_a = 0.40
p_b = 0.30
p_a_and_b = 0.10

p_a_or_b = p_a + p_b - p_a_and_b

print("P(A or B):", p_a_or_b)
