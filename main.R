# main.R
# ==============================================================================
# HEART ATTACK RISK PREDICTION PROJECT
# Using Logistic Regression and the Framingham Heart Study Dataset
# ==============================================================================

# 1. SETUP & LIBRARIES
cat("\n--- HEART ATTACK RISK PREDICTION PROJECT ---\n")
cat("Initializing libraries and sourcing scripts...\n")

# Use a local folder for packages to avoid permission issues
lib_dir <- file.path(getwd(), "R_libraries")
if(!dir.exists(lib_dir)) dir.create(lib_dir)
.libPaths(c(lib_dir, .libPaths()))

# Check for required packages
required_packages <- c("tidyverse", "caret", "pROC", "ggplot2", "corrplot", "dplyr")
new_packages <- required_packages[!(required_packages %in% installed.packages()[,"Package"])]

if(length(new_packages)) {
  cat("Installing missing packages to:", lib_dir, "\n")
  install.packages(new_packages, lib = lib_dir, repos = "https://cloud.r-project.org")
}

library(tidyverse)
library(caret)
library(pROC)
library(ggplot2)
library(corrplot)

source("R/data_cleaning.R")
source("R/visualization.R")
source("R/logistic_model.R")

# Create folder for saved models if it doesn't exist
if(!dir.exists("models")) dir.create("models")

# 2. DATA PREPROCESSING
cat("\n[STEP 1] Data Preprocessing\n")
data_list <- clean_and_preprocess("data/framingham.csv")
df_scaled <- data_list$scaled
df_original <- data_list$original

# 3. EXPLORATORY DATA ANALYSIS (EDA)
cat("\n[STEP 2] Exploratory Data Analysis\n")
generate_plots(df_original)

# 4. TRAIN-TEST SPLITTING
cat("\n[STEP 3] Splitting Data and Handling Class Imbalance\n")
split_list <- split_data(df_scaled)
train_data <- split_list$train
test_data <- split_list$test

# 5. MODEL TRAINING
cat("\n[STEP 4] Training Logistic Regression Model\n")
chd_model <- train_logistic_model(train_data)
cat("Model Summary:\n")
print(summary(chd_model))

# 6. EVALUATION
cat("\n[STEP 5] Model Evaluation\n")
evaluation_results <- evaluate_model(chd_model, test_data)

# Print Final Metrics
cat("\n============================================\n")
cat("FINAL PROJECT RESULTS\n")
cat("============================================\n")
print(evaluation_results$confusion_matrix)
cat("\nArea Under Curve (AUC):", round(evaluation_results$auc, 3), "\n")
cat("Best Cut-off Threshold:", evaluation_results$threshold, "\n")
cat("============================================\n")

# 7. FEATURE IMPORTANCE
cat("\n[STEP 6] Analyzing Feature Importance\n")
plot_feature_importance(chd_model)

# 8. SAVE MODEL FOR DEMONSTRATION
cat("\n[STEP 7] Saving Model for Live Demonstration\n")
saveRDS(chd_model, "models/heart_model.rds")

# Save scaling parameters (important for new predictions)
# We need to scaling info to process new patient data correctly
continuous_vars <- c("age", "cigsPerDay", "totChol", "sysBP", "diaBP", "BMI", "heartRate", "glucose", "education")
scale_params <- lapply(df_original[continuous_vars], function(x) list(mean = mean(x, na.rm=T), sd = sd(x, na.rm=T)))
saveRDS(scale_params, "models/scale_params.rds")

cat("\nProject Execution Complete! All results are saved.\n")
cat("You can now run 'predict_demo.R' for a live demo.\n")
