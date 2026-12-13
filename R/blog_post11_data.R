library(tidyverse)
library(quantmod)

# ==========================================
# Blog Post 11
# Bayesian SVAR: Monetary Policy Shocks
# Data Preparation
# ==========================================

stopifnot(file.exists("_quarto.yml"))

# ------------------------------------------
# 1. Create folders
# ------------------------------------------

dir.create(
  "data/raw",
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  "data/derived",
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  "images",
  recursive = TRUE,
  showWarnings = FALSE
)

# ------------------------------------------
# 2. Download data from FRED
# ------------------------------------------

get_fred <- function(series_id) {
  
  x <- quantmod::getSymbols(
    series_id,
    src = "FRED",
    auto.assign = FALSE
  )
  
  tibble(
    date = as.Date(zoo::index(x)),
    value = as.numeric(x[, 1])
  )
}

cat("Downloading FRED data...\n")

ip <- get_fred("INDPRO") |>
  rename(INDPRO = value)

cpi <- get_fred("CPIAUCSL") |>
  rename(CPIAUCSL = value)

ffr <- get_fred("FEDFUNDS") |>
  rename(FEDFUNDS = value)

# ------------------------------------------
# 3. Merge monthly data
# ------------------------------------------

raw_data <- ip |>
  inner_join(cpi, by = "date") |>
  inner_join(ffr, by = "date") |>
  arrange(date) |>
  filter(
    date >= as.Date("1989-12-01"),
    date <= as.Date("2019-12-01")
  )

# Save original monthly observations
readr::write_csv(
  raw_data,
  "data/raw/blog11_fred_monthly.csv"
)

# ------------------------------------------
# 4. Create variables for VAR
# ------------------------------------------

var_data <- raw_data |>
  mutate(
    
    # Monthly industrial production growth (%)
    ip_growth = 100 * (
      log(INDPRO) -
        log(lag(INDPRO))
    ),
    
    # Monthly CPI inflation (%)
    inflation = 100 * (
      log(CPIAUCSL) -
        log(lag(CPIAUCSL))
    ),
    
    # Federal funds rate (percentage points)
    fed_funds = FEDFUNDS
    
  ) |>
  filter(
    date >= as.Date("1990-01-01")
  ) |>
  select(
    date,
    ip_growth,
    inflation,
    fed_funds
  ) |>
  drop_na()

# ------------------------------------------
# 5. Save cleaned dataset
# ------------------------------------------

readr::write_csv(
  var_data,
  "data/derived/blog11_var_data.csv"
)

# ------------------------------------------
# 6. Data checks
# ------------------------------------------

cat("\nBLOG 11 DATA SUMMARY\n")

cat(
  "Observations:",
  nrow(var_data),
  "\n"
)

cat(
  "Start date:",
  as.character(min(var_data$date)),
  "\n"
)

cat(
  "End date:",
  as.character(max(var_data$date)),
  "\n"
)

cat(
  "Missing values:",
  sum(is.na(var_data)),
  "\n"
)

cat("\nSUMMARY STATISTICS\n")

print(
  var_data |>
    summarise(
      across(
        -date,
        list(
          mean = mean,
          sd = sd
        )
      )
    ),
  width = Inf
)

# ------------------------------------------
# 7. Plot macroeconomic variables
# ------------------------------------------

plot_data <- var_data |>
  pivot_longer(
    cols = c(
      ip_growth,
      inflation,
      fed_funds
    ),
    names_to = "variable",
    values_to = "value"
  ) |>
  mutate(
    variable = recode(
      variable,
      ip_growth = "Industrial Production Growth (%)",
      inflation = "Monthly Inflation (%)",
      fed_funds = "Federal Funds Rate (%)"
    )
  )

macro_plot <- ggplot(
  plot_data,
  aes(
    x = date,
    y = value
  )
) +
  geom_line(
    color = "#285F92",
    linewidth = 0.6
  ) +
  facet_wrap(
    ~variable,
    scales = "free_y",
    ncol = 1
  ) +
  labs(
    title = "U.S. Macroeconomic Indicators",
    subtitle = "Monthly data, 1990–2019",
    x = "Year",
    y = NULL
  ) +
  theme_minimal(base_size = 12)

ggsave(
  filename = "images/blog11_macro_variables.png",
  plot = macro_plot,
  width = 9,
  height = 7,
  dpi = 160
)

# ------------------------------------------
# 8. Show saved file locations
# ------------------------------------------

cat("\nFILES SAVED:\n")

print(
  normalizePath(
    c(
      "data/raw/blog11_fred_monthly.csv",
      "data/derived/blog11_var_data.csv",
      "images/blog11_macro_variables.png"
    ),
    mustWork = TRUE
  )
)