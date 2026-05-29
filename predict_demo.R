# predict_demo.R
# ==============================================================================
# INTERACTIVE HEART ATTACK RISK PREDICTION (DEMONSTRATION)
# ==============================================================================

# 1. LOAD LIBRARIES & MODEL
cat("\n--- Heart Attack Risk Prediction: Live Demo ---\n")

# Use local library if it exists
if(dir.exists("R_libraries")) .libPaths(c(file.path(getwd(), "R_libraries"), .libPaths()))
suppressPackageStartupMessages(library(dplyr))

if(!file.exists("models/heart_model.rds")) {
  stop("Error: Model not found. Please run 'main.R' first to train the model.")
}

model <- readRDS("models/heart_model.rds")
scale_params <- readRDS("models/scale_params.rds")

# 2. INTERACTIVE INPUT FUNCTION
get_input <- function(prompt_text, default_val) {
  cat(paste0(prompt_text, " [Default ", default_val, "]: "))
  
  # Read from standard input (stdin) 
  val <- readLines("stdin", n = 1)
  
  # Remove whitespace
  val <- trimws(val)
  
  if (length(val) == 0 || val == "") return(as.numeric(default_val))
  return(as.numeric(val))
}

# 3. COLLECT PATIENT DATA
cat("\nPlease enter patient details (Press Enter to use default values):\n")

age           <- get_input("Age (years)", 55)
male          <- get_input("Gender (1 = Male, 0 = Female)", 1)
education     <- get_input("Education (1-4)", 2)
currentSmoker <- get_input("Current Smoker (1 = Yes, 0 = No)", 1)
cigsPerDay    <- get_input("Cigarettes per day", 20)
BPMeds        <- get_input("On Blood Pressure Meds (1 = Yes, 0 = No)", 0)
prevalentStr  <- get_input("Prevalent Stroke (1 = Yes, 0 = No)", 0)
prevalentHyp  <- get_input("Prevalent Hypertension (1 = Yes, 0 = No)", 1)
diabetes      <- get_input("Diabetes (1 = Yes, 0 = No)", 0)
totChol       <- get_input("Total Cholesterol (mg/dL)", 250)
sysBP         <- get_input("Systolic Blood Pressure (mmHg)", 140)
diaBP         <- get_input("Diastolic Blood Pressure (mmHg)", 90)
BMI           <- get_input("Body Mass Index (BMI)", 28)
heartRate     <- get_input("Heart Rate (bpm)", 80)
glucose       <- get_input("Glucose levels (mg/dL)", 100)

# Create a data frame for processing
new_patient <- data.frame(
  male = factor(male, levels = c("0", "1")),
  age = age,
  education = education,
  currentSmoker = factor(currentSmoker, levels = c("0", "1")),
  cigsPerDay = cigsPerDay,
  BPMeds = factor(BPMeds, levels = c("0", "1")),
  prevalentStroke = factor(prevalentStr, levels = c("0", "1")),
  prevalentHyp = factor(prevalentHyp, levels = c("0", "1")),
  diabetes = factor(diabetes, levels = c("0", "1")),
  totChol = totChol,
  sysBP = sysBP,
  diaBP = diaBP,
  BMI = BMI,
  heartRate = heartRate,
  glucose = glucose
)

# 4. APPLY SCALING (Must match training data)
continuous_vars <- names(scale_params)
for(var in continuous_vars) {
  new_patient[[var]] <- (new_patient[[var]] - scale_params[[var]]$mean) / scale_params[[var]]$sd
}

# 5. PREDICTION
prob <- predict(model, newdata = new_patient, type = "response")
threshold <- 0.5 # Default threshold

cat("\n============================================\n")
cat("PREDICTION RESULT\n")
cat("============================================\n")
cat("Probability of Heart Attack Risk (10 Years):", round(prob * 100, 2), "%\n")

if(prob > threshold) {
  cat("RESULT: HIGH RISK identified.\n")
  cat("ADVICE: Patient should consult a cardiologist and monitor blood pressure/lifestyle.\n")
} else {
  cat("RESULT: LOW RISK identified.\n")
  cat("ADVICE: Maintain a healthy diet and regular exercise.\n")
}
cat("============================================\n")
