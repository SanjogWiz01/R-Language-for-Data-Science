# ============================================================
# 10 - MACHINE LEARNING BASICS (caret / tidymodels style)
# Workflow: split -> preprocess -> train -> evaluate -> improve
# ============================================================
# install.packages(c("caret", "randomForest", "rpart", "rpart.plot"))
library(tidyverse)
library(caret)

set.seed(123)

# ---------------- 1. Classification: predict iris species ----------------
idx   <- createDataPartition(iris$Species, p = 0.8, list = FALSE)
train <- iris[idx, ]
test  <- iris[-idx, ]

# Cross-validation setup
ctrl <- trainControl(method = "cv", number = 5)

# Decision tree
tree <- train(Species ~ ., data = train, method = "rpart", trControl = ctrl)
# Random forest
rf   <- train(Species ~ ., data = train, method = "rf",    trControl = ctrl)
# k-NN (scale features first!)
knn  <- train(Species ~ ., data = train, method = "knn",
              preProcess = c("center", "scale"), trControl = ctrl)

# Evaluate on unseen test data
pred <- predict(rf, test)
confusionMatrix(pred, test$Species)      # accuracy, sensitivity, etc.
varImp(rf)                               # feature importance

# Compare models
resamples(list(tree = tree, rf = rf, knn = knn)) |> summary()

# ---------------- 2. Regression: predict mpg ----------------
idx2   <- createDataPartition(mtcars$mpg, p = 0.8, list = FALSE)
train2 <- mtcars[idx2, ]; test2 <- mtcars[-idx2, ]
lm_fit <- train(mpg ~ ., data = train2, method = "lm", trControl = ctrl)
p2 <- predict(lm_fit, test2)
RMSE(p2, test2$mpg); MAE(p2, test2$mpg); R2(p2, test2$mpg)

# ---------------- 3. Unsupervised: k-means clustering ----------------
scaled <- scale(iris[, 1:4])
km <- kmeans(scaled, centers = 3, nstart = 25)
table(km$cluster, iris$Species)
# Choose k with the elbow method
wss <- sapply(1:8, function(k) kmeans(scaled, k, nstart = 10)$tot.withinss)
plot(1:8, wss, type = "b", xlab = "k", ylab = "Within-cluster SS")

# PCA (dimensionality reduction)
pca <- prcomp(iris[, 1:4], scale. = TRUE)
summary(pca)                      # variance explained
biplot(pca)

# ---------------- KEY ML RULES ----------------
# 1. NEVER evaluate on training data      2. Split BEFORE preprocessing
# 3. Set a seed for reproducibility       4. Start simple (baseline first)
# 5. Pick metrics that match the problem:
#    classification -> accuracy, precision, recall, F1, AUC
#    regression     -> RMSE, MAE, R-squared
# 6. Watch for class imbalance and data leakage
# Next step: learn tidymodels (recipes, parsnip, workflows) -> https://www.tidymodels.org
