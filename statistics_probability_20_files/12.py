# Multiplication Rule of Probability
# P(A and B) = P(A) * P(B|A)
# For independent events: P(A and B) = P(A) * P(B)

p_a = 0.5
p_b_given_a = 0.2

p_a_and_b = p_a * p_b_given_a
print("P(A and B):", p_a_and_b)

# Independent-event example
p_heads = 0.5
p_six = 1 / 6
print("P(heads and rolling six):", p_heads * p_six)
