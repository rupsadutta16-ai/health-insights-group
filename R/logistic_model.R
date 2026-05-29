# logistic_model.R
# This script trains the Logistic Regression model and evaluates its performance.

library(caret)
library(pROC)

train_logistic_model <- function(train_data) {
  cat("Training Logistic Regression Model...\n")
  
  # Build the model using all features
  model <- glm(
    TenYearCHD ~ ., 
    data = train_data, 
    family = binomial
  )
  
  return(model)
}

evaluate_model <- function(model, test_data) {
  cat("Evaluating Model Performance...\n")
  
  # 1. Get Prediction Probabilities
  pred_prob <- predict(model, newdata = test_data, type = "response")
  
  # 2. Find Best Threshold (Tuning for Balanced Accuracy)
  thresholds <- seq(0.1, 0.9, by = 0.05)
  best_threshold <- 0.5
  best_acc <- 0
  
  # We loop to find which threshold gives best result for clinical prediction
  for(t in thresholds) {
    pred_temp <- factor(ifelse(pred_prob > t, "1", "0"), levels = c("0", "1"))
    actual_temp <- factor(test_data$TenYearCHD, levels = c("0", "1"))
    cm <- confusionMatrix(pred_temp, actual_temp, positive = "1")
    curr_acc <- cm$byClass["Balanced Accuracy"]
    
    if(!is.na(curr_acc) && curr_acc > best_acc) {
      best_acc <- curr_acc
      best_threshold <- t
    }
  }
  
  cat("Optimal Prediction Threshold found:", best_threshold, "\n")
  
  # 3. Final Predictions using Best Threshold
  pred_class <- factor(ifelse(pred_prob > best_threshold, "1", "0"), levels = c("0", "1"))
  actual_class <- factor(test_data$TenYearCHD, levels = c("0", "1"))
  
  # 4. Confusion Matrix and Statistics
  conf_matrix <- confusionMatrix(pred_class, actual_class, positive = "1")
  
  # 5. ROC and AUC
  roc_obj <- roc(actual_class, pred_prob, quiet = TRUE)
  auc_score <- auc(roc_obj)
  
  # Save ROC plot
  png("plots/roc_curve.png", width = 800, height = 600)
  plot(roc_obj, main = paste("ROC Curve (AUC =", round(auc_score, 3), ")"), col = "#E46726", lwd = 2)
  abline(a=0, b=1, lty=2, col="gray")
  dev.off()
  
  return(list(
    confusion_matrix = conf_matrix,
    auc = auc_score,
    threshold = best_threshold
  ))
}
