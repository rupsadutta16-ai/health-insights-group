# data_cleaning.R
# This script handles loading, cleaning, and preparing the heart study data.

library(tidyverse)
library(caret)

clean_and_preprocess <- function(file_path) {
  # 1. LOAD DATA
  cat("Loading data from:", file_path, "\n")
  df <- read.csv(file_path)
  
  # 2. HANDLE MISSING VALUES
  # We remove NA values to ensure the model runs smoothly
  before_na <- nrow(df)
  df <- na.omit(df)
  after_na <- nrow(df)
  cat("Removed", before_na - after_na, "rows with missing values.\n")
  
  # 3. OUTLIER CAPPING (99th percentile)
  # Keeping the data within realistic limits
  cap_99 <- function(x) {
    q99 <- quantile(x, 0.99, na.rm = TRUE)
    ifelse(x > q99, q99, x)
  }
  
  df_ready <- df %>%
    mutate(
      totChol = cap_99(totChol),
      sysBP = cap_99(sysBP),
      glucose = cap_99(glucose)
    )
    
  # 4. CONVERT TO FACTORS
  # Categorical variables must be treated as factors for Logistic Regression
  factor_cols <- c(
    "male", "currentSmoker", "BPMeds", "prevalentStroke", 
    "prevalentHyp", "diabetes", "TenYearCHD"
  )
  
  df_ready <- df_ready %>%
    mutate(across(all_of(factor_cols), as.factor))
  
  # Education is ordinal, we'll keep it numeric for simplicity
  df_ready$education <- as.numeric(df_ready$education)
  
  # 5. SCALE CONTINUOUS VARIABLES
  # Scaling helps the model converge faster and makes coefficients comparable
  continuous_vars <- c(
    "age", "cigsPerDay", "totChol", "sysBP", "diaBP", 
    "BMI", "heartRate", "glucose", "education"
  )
  
  # Save original data for visualization, and scaled data for modeling
  df_cleaned <- df_ready # original Scale
  
  df_scaled <- df_ready
  df_scaled[continuous_vars] <- lapply(
    df_scaled[continuous_vars], 
    function(x) as.numeric(scale(x))
  )
  
  return(list(scaled = df_scaled, original = df_cleaned))
}

split_data <- function(df_scaled) {
  # 6. TRAIN TEST SPLIT
  set.seed(123) # For reproducibility
  train_index <- createDataPartition(
    df_scaled$TenYearCHD, 
    p = 0.8, 
    list = FALSE
  )
  
  train_data <- df_scaled[train_index, ]
  test_data <- df_scaled[-train_index, ]
  
  # 7. HANDLE CLASS IMBALANCE
  # Heart attack cases are usually fewer than healthy cases
  # We use upSample to balance the classes in training data
  train_data_balanced <- upSample(
    x = train_data[, !(names(train_data) %in% "TenYearCHD")],
    y = train_data$TenYearCHD,
    yname = "TenYearCHD"
  )
  
  cat("Class Balance after Up-sampling:\n")
  print(table(train_data_balanced$TenYearCHD))
  
  return(list(train = train_data_balanced, test = test_data))
}
