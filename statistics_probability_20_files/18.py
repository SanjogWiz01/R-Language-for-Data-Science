# Discrete and Continuous Random Variables
# Discrete: countable values, e.g. number of customer visits.
# Continuous: any value in an interval, e.g. height or time.

discrete_values = [0, 1, 2, 3, 4]  # number of daily errors
continuous_measurements = [1.72, 1.68, 1.81, 1.75]  # height in metres

print("Discrete observations:", discrete_values)
print("Continuous observations:", continuous_measurements)

print("Mean count:", sum(discrete_values) / len(discrete_values))
print("Mean measurement:", sum(continuous_measurements) /
      len(continuous_measurements))
