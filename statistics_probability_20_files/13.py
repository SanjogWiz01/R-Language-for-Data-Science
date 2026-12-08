# Conditional Probability
# P(A|B) = P(A intersection B) / P(B), when P(B) > 0

p_a_and_b = 0.12
p_b = 0.30

if p_b > 0:
    conditional_probability = p_a_and_b / p_b
    print("P(A given B):", conditional_probability)
else:
    print("Conditional probability is undefined because P(B) = 0.")
