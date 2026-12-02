
# ==========================================
# 1. Load Libraries
# ==========================================

library(datasets)
library(caret)
library(pROC)

# ==========================================
# 2. Load Dataset
# ==========================================

data(iris)

# ==========================================
# 3. Create Binary Target
# ==========================================

# Setosa = 0
# Versicolor and Virginica = 1

iris$target_binary <- ifelse(
  iris$Species == "setosa", 0, 1
)

# Features
X <- iris[, 1:4]

# Target as factor for classification
y <- factor(
  iris$target_binary,
  levels = c(0, 1)
)

# ==========================================
# 4. Split Dataset (75% Training, 25% Testing)
# ==========================================

set.seed(123)

train_index <- createDataPartition(
  y,
  p = 0.75,
  list = FALSE
)

trX <- X[train_index, ]
teX <- X[-train_index, ]

trY <- y[train_index]
teY <- y[-train_index]

# ==========================================
# 5. Train KNN Model
# ==========================================

model_knn <- train(
  x = trX,
  y = trY,
  method = "knn",
  tuneGrid = data.frame(k = 5:10),
  trControl = trainControl(
    method = "cv",
    number = 5,
    classProbs = TRUE
  ),
  preProcess = c("center", "scale"),
  metric = "Accuracy"
)

print(model_knn)

# ==========================================
# 6. Train Logistic Regression
# ==========================================

model_lr <- train(
  x = trX,
  y = trY,
  method = "glm",
  family = "binomial",
  trControl = trainControl(
    method = "cv",
    number = 5,
    classProbs = TRUE
  ),
  metric = "Accuracy"
)

print(model_lr)

# ==========================================
# 7. Predictions
# ==========================================

# Predicted classes
pred_knn <- predict(model_knn, newdata = teX)

pred_lr <- predict(model_lr, newdata = teX)

# Predicted probabilities for positive class (1)
prob_knn <- predict(
  model_knn,
  newdata = teX,
  type = "prob"
)

prob_lr <- predict(
  model_lr,
  newdata = teX,
  type = "prob"
)

# ==========================================
# 8. Confusion Matrices
# ==========================================

confusionMatrix(pred_knn, teY, positive = "1")

confusionMatrix(pred_lr, teY, positive = "1")

# ==========================================
# 9. Calculate AUC-ROC
# ==========================================

roc_knn <- roc(
  response = teY,
  predictor = prob_knn[, "1"],
  levels = c("0", "1")
)

roc_lr <- roc(
  response = teY,
  predictor = prob_lr[, "1"],
  levels = c("0", "1")
)

# Display AUC
cat("KNN AUC:", auc(roc_knn), "\n")

cat("Logistic Regression AUC:", auc(roc_lr), "\n")

# ==========================================
# 10. Plot ROC Curves
# ==========================================

plot(
  roc_knn,
  col = "blue",
  main = "ROC Curve Comparison"
)

plot(
  roc_lr,
  col = "red",
  add = TRUE
)

legend(
  "bottomright",
  legend = c("KNN", "Logistic Regression"),
  col = c("blue", "red"),
  lwd = 2
)
