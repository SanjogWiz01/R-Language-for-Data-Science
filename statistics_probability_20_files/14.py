# Independent and Dependent Events
# A and B are independent if P(A|B) = P(A).
# Otherwise, they may be dependent.

p_a = 0.4
p_b = 0.5
p_a_and_b = 0.2

independent_expected = p_a * p_b
print("Observed P(A and B):", p_a_and_b)
print("If independent, P(A and B) should be:", independent_expected)
print("Independent?", abs(p_a_and_b - independent_expected) < 1e-9)
