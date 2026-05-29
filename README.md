# Heart Attack Risk Prediction using Logistic Regression

A project for demonstrating Heart Attack Risk Prediction using the R language and the Framingham Heart Study dataset.

## Project Objective
The goal is to determine which health-related factors (age, cholesterol, blood pressure, etc.) contribute most to the risk of a heart attack within 10 years and to build a predictive model using Logistic Regression.

##  Project Structure
```text
├── data/               # Contains the framingham.csv dataset
├── R/                  # Modular R scripts
│   ├── data_cleaning.R # Data cleaning & preprocessing
│   ├── visualization.R # EDA and result plotting
│   ├── logistic_model.R# Model training and evaluation
├── plots/              # Automated generated visualizations
├── reports/            # Project reports and documentation
├── main.R              # Orchestrator script to run everything
└── README.md           # Project documentation
```

##  How to Run
1. Ensure you have **R** installed.
2. Open your terminal or RStudio in this project directory.
3. Run the following command:
   ```bash
   Rscript main.R
   ```
   *Note: The script will automatically install any missing libraries (tidyverse, caret, pROC, etc.).*

##  Key Features
- **Data Preprocessing**: Handles missing values and outliers.
- **Class Balancing**: Uses up-sampling to handle imbalanced heart attack cases.
- **Visualization**: Correlation heatmaps, distribution plots, and feature importance graphs.
- **Model Tuning**: Optimizes the probability threshold for better clinical accuracy.

##  Key Findings
- **Dominant Factors**: Age, Systolic BP, and Glucose levels were found to be strong predictors.
- **Model Metric**: The model achieves a competitive AUC (Area Under Curve) score.

