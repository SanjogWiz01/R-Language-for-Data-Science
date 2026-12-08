# Bayes' Theorem
# P(A|B) = P(B|A) * P(A) / P(B)
# Example: probability a person has a condition given a positive test.

prior = 0.01                 # P(condition)
sensitivity = 0.95           # P(positive | condition)
false_positive_rate = 0.05   # P(positive | no condition)

p_positive = (sensitivity * prior +
              false_positive_rate * (1 - prior))

posterior = sensitivity * prior / p_positive

print("P(positive):", p_positive)
print("P(condition | positive):", posterior)
print("As percentage:", posterior * 100, "%")
