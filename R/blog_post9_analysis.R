library(tidyverse)
library(slider)
library(tidymodels)
library(xgboost)

market_data <- readRDS("data/raw/blog9_market_data.rds")
prices <- market_data$prices
spy <- market_data$spy

# Use SPY dates as the trading calendar
calendar <- spy |>
  arrange(date) |>
  transmute(date, spy_ret, day = row_number())

# Keep the classroom predictors and return target
stock_data <- prices |>
  inner_join(calendar, by = "date") |>
  arrange(symbol, date) |>
  group_by(symbol) |>
  mutate(
    return = adjusted / dplyr::lag(adjusted) - 1,
    mom_1m = dplyr::lag(adjusted, 21) / dplyr::lag(adjusted, 1) - 1,
    mom_3m = dplyr::lag(adjusted, 63) / dplyr::lag(adjusted, 1) - 1,
    mom_6m = dplyr::lag(adjusted, 126) / dplyr::lag(adjusted, 1) - 1,
    vol_1m = slide_dbl(
      dplyr::lag(return), sd, .before = 21, .complete = TRUE
    ),
    ret_5d = dplyr::lag(adjusted, 5) / dplyr::lag(adjusted, 1) - 1,
    excess_ret = return - spy_ret,
    entry_date = dplyr::lead(date, 1),
    exit_date = dplyr::lead(date, 20),
    target = dplyr::lead(adjusted, 20) / dplyr::lead(adjusted, 1) - 1
  ) |>
  filter(
    dplyr::lead(day, 1) == day + 1,
    dplyr::lead(day, 20) == day + 20
  ) |>
  ungroup() |>
  drop_na()

cutoff <- as.Date("2024-01-01")

# Only train on returns that were known before the test period
train <- stock_data |>
  filter(exit_date < cutoff)

test <- stock_data |>
  filter(date >= cutoff)

cat("Training rows:", nrow(train), "\n")
cat("Test rows:", nrow(test), "\n")
cat("Last training exit:", format(max(train$exit_date)), "\n")
cat("First test prediction:", format(min(test$date)), "\n")

model_formula <- target ~ open + high + low + close + volume + adjusted +
  spy_ret + return + mom_1m + mom_3m + mom_6m + vol_1m + ret_5d + excess_ret

fit_xgb <- function(depth) {
  model <- boost_tree(
    trees = 300,
    tree_depth = depth,
    learn_rate = 0.05,
    loss_reduction = 0,
    min_n = 10
  ) |>
    set_engine("xgboost") |>
    set_mode("regression")
  
  set.seed(123)
  fit(model, model_formula, data = train)
}

cat("\nTraining depth 5...\n")
model_5 <- fit_xgb(5)

cat("Training depth 2...\n")
model_2 <- fit_xgb(2)

cat("Training depth 8...\n")
model_8 <- fit_xgb(8)

predictions <- test |>
  mutate(
    pred_5 = predict(model_5, new_data = test)$.pred,
    pred_2 = predict(model_2, new_data = test)$.pred,
    pred_8 = predict(model_8, new_data = test)$.pred
  )

prediction_results <- tibble(
  model = c("Depth 2", "Depth 5 (classroom)", "Depth 8", "Always predict 0%"),
  mae_pp = 100 * c(
    mean(abs(predictions$pred_2 - predictions$target)),
    mean(abs(predictions$pred_5 - predictions$target)),
    mean(abs(predictions$pred_8 - predictions$target)),
    mean(abs(predictions$target))
  )
)

cat("\nPrediction results\n")
print(prediction_results)

# A signal every 19 trading days keeps holding periods from overlapping
rebalance_days <- seq(min(predictions$day), max(predictions$day), by = 19)

rebalance <- predictions |>
  filter(day %in% rebalance_days)

model_returns <- rebalance |>
  select(symbol, entry_date, exit_date, target, pred_5, pred_2, pred_8) |>
  pivot_longer(
    c(pred_5, pred_2, pred_8),
    names_to = "portfolio",
    values_to = "prediction"
  ) |>
  group_by(portfolio, entry_date, exit_date) |>
  arrange(desc(prediction), symbol, .by_group = TRUE) |>
  slice_head(n = 10) |>
  mutate(
    positive = pmax(prediction, 0),
    weight = if (sum(positive) > 0) positive / sum(positive) else 1 / n()
  ) |>
  summarise(gross_return = sum(weight * target), .groups = "drop")

spy_returns <- rebalance |>
  distinct(entry_date, exit_date) |>
  mutate(
    portfolio = "SPY",
    buy_price = spy$spy_price[match(entry_date, spy$date)],
    sell_price = spy$spy_price[match(exit_date, spy$date)],
    gross_return = sell_price / buy_price - 1
  ) |>
  select(portfolio, entry_date, exit_date, gross_return)

# Charge 0.10% per buy or sell
fee <- 0.001

backtest <- bind_rows(model_returns, spy_returns) |>
  arrange(portfolio, exit_date) |>
  group_by(portfolio) |>
  mutate(
    trades = if (first(portfolio) == "SPY") {
      (row_number() == 1) + (row_number() == n())
    } else {
      2L
    },
    gross_value = cumprod(1 + gross_return),
    net_value = cumprod((1 + gross_return) * (1 - fee)^trades)
  ) |>
  ungroup()

portfolio_results <- backtest |>
  group_by(portfolio) |>
  summarise(
    periods = n(),
    first_buy = min(entry_date),
    last_sell = max(exit_date),
    gross_return_pct = 100 * (last(gross_value) - 1),
    net_return_pct = 100 * (last(net_value) - 1),
    .groups = "drop"
  )

cat("\nPortfolio results\n")
print(portfolio_results, width = Inf)

# Start each line at $1 on the first buy date
plot_data <- backtest |>
  arrange(portfolio, exit_date) |>
  group_by(portfolio) |>
  reframe(
    date = c(first(entry_date), exit_date),
    value = c(1, net_value)
  ) |>
  mutate(
    portfolio = recode(
      portfolio,
      pred_2 = "Shallower XGBoost (depth 2)",
      pred_5 = "Classroom XGBoost (depth 5)",
      pred_8 = "Deeper XGBoost (depth 8)"
    )
  )

backtest_plot <- ggplot(plot_data, aes(date, value, color = portfolio)) +
  geom_line(linewidth = 1) +
  scale_y_continuous(labels = scales::label_dollar()) +
  guides(color = guide_legend(nrow = 2)) +
  labs(
    title = "Did Shallower Trees Pick Better Stocks?",
    subtitle = "Comparing three tree depths after assumed trading costs",
    x = NULL,
    y = "Growth of $1",
    color = NULL,
    caption = "Source: Yahoo Finance. Hypothetical backtest with a 0.10% cost per buy or sell."
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

dir.create("data/derived", recursive = TRUE, showWarnings = FALSE)
dir.create("images", showWarnings = FALSE)

write_csv(prediction_results, "data/derived/blog9_prediction_results.csv")
write_csv(portfolio_results, "data/derived/blog9_portfolio_results.csv")

ggsave(
  "images/blog9_stock_backtest.png",
  plot = backtest_plot,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nSaved files\n")
print(normalizePath(c(
  "data/derived/blog9_prediction_results.csv",
  "data/derived/blog9_portfolio_results.csv",
  "images/blog9_stock_backtest.png"
), mustWork = TRUE))