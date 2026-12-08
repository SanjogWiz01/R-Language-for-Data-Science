# Law of Total Probability
# If B1, B2, ... partition the sample space:
# P(A) = sum(P(A|Bi) * P(Bi))

p_b1 = 0.6
p_b2 = 0.4
p_a_given_b1 = 0.02
p_a_given_b2 = 0.05

p_a = p_a_given_b1 * p_b1 + p_a_given_b2 * p_b2

print("Overall probability of A:", p_a)
