
library(tidymodels)
library(ranger)

stopifnot(file.exists("_quarto.yml"))

set.seed(2026)

# Read the same training and test split
data_split <- readRDS("data/derived/blog10_data_split.rds")

train <- training(data_split)
test <- testing(data_split)

cat("Training rows:", nrow(train), "\n")
cat("Test rows:", nrow(test), "\n")

# Cross-validation uses training data only
folds <- vfold_cv(
  train,
  v = 3,
  strata = default_next_month
)

# Logistic regression
log_recipe <- recipe(default_next_month ~ ., data = train) |>
  step_dummy(all_nominal_predictors()) |>
  step_zv(all_predictors())

log_model <- logistic_reg() |>
  set_engine("glm") |>
  set_mode("classification")

log_workflow <- workflow() |>
  add_recipe(log_recipe) |>
  add_model(log_model)

cat("\nTraining logistic regression...\n")

log_fit <- fit(log_workflow, data = train)

# Random forest
rf_recipe <- recipe(default_next_month ~ ., data = train) |>
  step_zv(all_predictors())

rf_model <- rand_forest(
  trees = 200,
  mtry = tune(),
  min_n = tune()
) |>
  set_engine("ranger", importance = "permutation") |>
  set_mode("classification")

rf_workflow <- workflow() |>
  add_recipe(rf_recipe) |>
  add_model(rf_model)

# Try six parameter combinations
rf_grid <- tidyr::crossing(
  mtry = c(4L, 8L, 12L),
  min_n = c(5L, 20L)
)

cat("\nTuning random forest...\n")

rf_tuned <- tune_grid(
  rf_workflow,
  resamples = folds,
  grid = rf_grid,
  metrics = metric_set(roc_auc, pr_auc)
)

best_params <- select_best(
  rf_tuned,
  metric = "roc_auc"
)

cat("\nSelected random forest parameters:\n")
print(best_params)

# Train the selected random forest
final_rf_workflow <- finalize_workflow(
  rf_workflow,
  best_params
)

rf_fit <- fit(final_rf_workflow, data = train)

# Predict default probabilities on the test set
log_prob <- predict(
  log_fit,
  new_data = test,
  type = "prob"
)$.pred_default

rf_prob <- predict(
  rf_fit,
  new_data = test,
  type = "prob"
)$.pred_default

# Put all three approaches in one table
make_predictions <- function(model_name, probabilities) {
  tibble(
    model = model_name,
    truth = test$default_next_month,
    prob_default = probabilities,
    predicted_class = factor(
      ifelse(probabilities >= 0.5, "default", "no_default"),
      levels = c("default", "no_default")
    )
  )
}

all_predictions <- bind_rows(
  make_predictions(
    "Always predict no default",
    rep(0, nrow(test))
  ),
  make_predictions(
    "Logistic Regression",
    log_prob
  ),
  make_predictions(
    "Random Forest",
    rf_prob
  )
)

# Evaluate predictions
model_results <- all_predictions |>
  group_by(model) |>
  summarise(
    accuracy = mean(predicted_class == truth),
    recall = sum(
      predicted_class == "default" & truth == "default"
    ) / sum(truth == "default"),
    roc_auc = roc_auc_vec(
      truth,
      prob_default,
      event_level = "first"
    ),
    pr_auc = pr_auc_vec(
      truth,
      prob_default,
      event_level = "first"
    ),
    .groups = "drop"
  )

cat("\nMODEL COMPARISON\n")
print(model_results, width = Inf)

# Save the results
dir.create(
  "data/derived",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  model_results,
  "data/derived/blog10_model_comparison.csv"
)

write_csv(
  all_predictions,
  "data/derived/blog10_predictions.csv"
)

write_csv(
  collect_metrics(rf_tuned),
  "data/derived/blog10_random_forest_tuning.csv"
)

cat("\nSaved files:\n")

print(normalizePath(c(
  "data/derived/blog10_model_comparison.csv",
  "data/derived/blog10_predictions.csv",
  "data/derived/blog10_random_forest_tuning.csv"
), mustWork = TRUE))
