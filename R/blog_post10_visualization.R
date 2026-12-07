
library(tidymodels)
library(ranger)
library(ggplot2)

stopifnot(file.exists("_quarto.yml"))

dir.create("images", showWarnings = FALSE)

# Load saved predictions and trained model
predictions <- readr::read_csv(
  "data/derived/blog10_predictions.csv",
  show_col_types = FALSE
)

rf_fit <- readRDS(
  "data/derived/blog10_random_forest_model.rds"
)

# --------------------------------
# 1. Random Forest feature importance
# --------------------------------

rf_engine <- workflows::extract_fit_engine(rf_fit)

importance_data <- tibble(
  feature = names(rf_engine$variable.importance),
  importance = as.numeric(rf_engine$variable.importance)
) |>
  arrange(desc(importance))

cat("\nTOP 10 IMPORTANT FEATURES\n")
print(head(importance_data, 10))

# Plot top 12 features
top_features <- importance_data |>
  slice_head(n = 12)

importance_plot <- ggplot(
  top_features,
  aes(
    x = reorder(feature, importance),
    y = importance
  )
) +
  geom_col(fill = "#285F92") +
  coord_flip() +
  labs(
    title = "Which Features Matter Most?",
    subtitle = "Random Forest permutation importance",
    x = NULL,
    y = "Permutation importance"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  "images/blog10_feature_importance.png",
  importance_plot,
  width = 8,
  height = 5,
  dpi = 160
)

# --------------------------------
# 2. ROC curves
# --------------------------------

model_predictions <- predictions |>
  filter(model != "Always predict no default") |>
  mutate(
    truth = factor(
      truth,
      levels = c("default", "no_default")
    )
  )

roc_data <- model_predictions |>
  group_by(model) |>
  roc_curve(
    truth,
    prob_default,
    event_level = "first"
  )

roc_plot <- ggplot(
  roc_data,
  aes(
    x = 1 - specificity,
    y = sensitivity,
    color = model
  )
) +
  geom_line(linewidth = 1.2) +
  geom_abline(
    slope = 1,
    intercept = 0,
    linetype = "dashed",
    color = "gray60"
  ) +
  coord_equal() +
  labs(
    title = "Predicting Credit Card Default",
    subtitle = "Out-of-sample ROC curves",
    x = "False Positive Rate",
    y = "True Positive Rate",
    color = "Model"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  "images/blog10_roc_curve.png",
  roc_plot,
  width = 7,
  height = 5,
  dpi = 160
)

# --------------------------------
# 3. Save importance results
# --------------------------------

readr::write_csv(
  importance_data,
  "data/derived/blog10_feature_importance.csv"
)

cat("\nFILES SAVED:\n")

print(normalizePath(c(
  "images/blog10_feature_importance.png",
  "images/blog10_roc_curve.png",
  "data/derived/blog10_feature_importance.csv"
)))
