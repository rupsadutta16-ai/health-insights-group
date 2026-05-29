# visualization.R
# This script creates plots to understand the data before and after modeling.

library(ggplot2)
library(corrplot)
library(dplyr)

generate_plots <- function(df_original) {
  cat("Generating EDA plots...\n")
  
  # 1. Target Distribution
  p1 <- ggplot(df_original, aes(x = TenYearCHD, fill = TenYearCHD)) +
    geom_bar() +
    labs(title = "Distribution of Heart Attack Risk (Target Variable)",
         subtitle = "0 = No Risk, 1 = High Risk",
         x = "10 Year CHD Risk", y = "Count") +
    scale_fill_manual(values = c("#4DBBD5FF", "#E64B35FF")) +
    theme_minimal()
  ggsave("plots/target_distribution.png", p1, width = 8, height = 6)

  # 2. Age Distribution by Risk
  p2 <- ggplot(df_original, aes(x = age, fill = TenYearCHD)) +
    geom_histogram(bins = 30, alpha = 0.6, position = "identity") +
    labs(title = "Age Distribution vs Heart Attack Risk",
         x = "Age", y = "Frequency") +
    scale_fill_manual(values = c("#4DBBD5FF", "#E64B35FF")) +
    theme_minimal()
  ggsave("plots/age_distribution.png", p2, width = 8, height = 6)

  # 3. Correlation Heatmap
  # Only select numeric columns for correlation
  numeric_cols <- df_original %>% 
    select_if(is.numeric)
  
  cor_matrix <- cor(numeric_cols)
  png("plots/correlation_heatmap.png", width = 800, height = 800)
  corrplot(cor_matrix, method = "color", type = "upper", 
           tl.col = "black", tl.srt = 45, 
           addCoef.col = "black", number.cex = 0.7)
  dev.off()
  
  # 4. Boxplot for Systolic BP vs Risk
  p4 <- ggplot(df_original, aes(x = TenYearCHD, y = sysBP, fill = TenYearCHD)) +
    geom_boxplot() +
    labs(title = "Systolic Blood Pressure vs Heart Attack Risk",
         x = "10 Year CHD Risk", y = "Systolic BP") +
    scale_fill_manual(values = c("#4DBBD5FF", "#E64B35FF")) +
    theme_minimal()
  ggsave("plots/blood_pressure_risk.png", p4, width = 8, height = 6)
  
  cat("All EDA plots saved in 'plots/' directory.\n")
}

plot_feature_importance <- function(model) {
  cat("Generating Feature Importance plot...\n")
  
  # Extract coefficients (log-odds)
  coefs <- summary(model)$coefficients
  coef_df <- data.frame(
    Variable = rownames(coefs),
    Effect = coefs[, "Estimate"],
    PValue = coefs[, "Pr(>|z|)"]
  )
  
  # Remove (Intercept)
  coef_df <- coef_df[coef_df$Variable != "(Intercept)", ]
  
  p_imp <- ggplot(coef_df, aes(x = reorder(Variable, Effect), y = Effect, fill = Effect > 0)) +
    geom_col(width = 0.7) +
    coord_flip() +
    scale_fill_manual(values = c("#4F81BD", "#E46726"), guide = "none") +
    labs(title = "Predictors of Heart Attack Risk (Model Coefficients)",
         subtitle = "Positive values (orange) increase risk; Blue decreases it",
         x = "Variable", y = "Effect Strength (Log-Odds)") +
    theme_minimal()
    
  ggsave("plots/feature_importance.png", p_imp, width = 10, height = 8)
  cat("Feature importance plot saved.\n")
}
