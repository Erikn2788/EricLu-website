# ==========================================
# Blog Post 11
# Bayesian SVAR with Gibbs Sampling
# Monetary Policy Shock Analysis
# ==========================================

library(tidyverse)
library(coda)

stopifnot(file.exists("_quarto.yml"))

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

set.seed(2026)

# TRUE = use existing MCMC results
# FALSE = run MCMC from the beginning

USE_SAVED_DRAWS <- TRUE

posterior_path <- "data/derived/blog11_posterior_draws.rds"

variables <- c(
  "ip_growth",
  "inflation",
  "fed_funds"
)

tracked_names <- c(
  "ip_lag1",
  "inflation_lag1",
  "fedfunds_lag1",
  "rate_variance"
)

m <- length(variables)
horizons <- 24


# ==========================================
# 1. LOAD OR ESTIMATE BAYESIAN VAR
# ==========================================

if (
  USE_SAVED_DRAWS &&
  file.exists(posterior_path)
) {
  
  cat(
    "\nReading existing posterior draws.\n"
  )
  
  posterior <- readRDS(
    posterior_path
  )
  
  chain_traces <- posterior$chain_traces
  irf_draws <- posterior$irf_draws
  max_roots <- posterior$max_roots
  
} else {
  
  cat(
    "\nRunning MCMC from the beginning.\n"
  )
  
  data <- readr::read_csv(
    "data/derived/blog11_var_data.csv",
    show_col_types = FALSE
  )
  
  Z <- scale(
    as.matrix(data[, variables])
  )
  
  original_sd <- attr(
    Z,
    "scaled:scale"
  )
  
  T_total <- nrow(Z)
  
  p <- 2
  
  Y <- Z[
    (p + 1):T_total,
    ,
    drop = FALSE
  ]
  
  X <- cbind(
    intercept = rep(1, nrow(Y)),
    
    Z[
      p:(T_total - 1),
      ,
      drop = FALSE
    ],
    
    Z[
      (p - 1):(T_total - 2),
      ,
      drop = FALSE
    ]
  )
  
  k <- ncol(X)
  n <- nrow(Y)
  
  cat("\nBAYESIAN VAR SETUP\n")
  cat("Observations:", n, "\n")
  cat("Variables:", m, "\n")
  cat("Lags:", p, "\n")
  
  
  # ==========================================
  # 2. BAYESIAN PRIORS
  # ==========================================
  
  B0 <- matrix(
    0,
    nrow = k,
    ncol = m
  )
  
  V0_inverse <- diag(
    c(
      0.01,
      rep(4, k - 1)
    )
  )
  
  S0 <- diag(4, m)
  
  nu0 <- 8
  
  
  # ==========================================
  # 3. POSTERIOR PARAMETERS
  # ==========================================
  
  V_post <- solve(
    crossprod(X) + V0_inverse
  )
  
  B_post <- V_post %*% (
    crossprod(X, Y) +
      V0_inverse %*% B0
  )
  
  L_V <- t(
    chol(V_post)
  )
  
  
  # ==========================================
  # 4. GIBBS SAMPLING FUNCTIONS
  # ==========================================
  
  draw_sigma <- function(B) {
    
    E <- Y - X %*% B
    
    D <- B - B0
    
    S_post <- S0 +
      crossprod(E) +
      crossprod(
        D,
        V0_inverse %*% D
      )
    
    W <- stats::rWishart(
      n = 1,
      df = nu0 + n + k,
      Sigma = solve(S_post)
    )[, , 1]
    
    solve(W)
  }
  
  
  draw_B <- function(Sigma) {
    
    random_matrix <- matrix(
      rnorm(k * m),
      nrow = k,
      ncol = m
    )
    
    B_post +
      L_V %*%
      random_matrix %*%
      chol(Sigma)
  }
  
  
  # ==========================================
  # 5. IMPULSE RESPONSE FUNCTION
  # ==========================================
  
  calculate_irf <- function(
    B,
    Sigma
  ) {
    
    A1 <- t(
      B[
        2:(m + 1),
        ,
        drop = FALSE
      ]
    )
    
    A2 <- t(
      B[
        (m + 2):(2 * m + 1),
        ,
        drop = FALSE
      ]
    )
    
    # Cholesky identification
    
    P <- t(
      chol(Sigma)
    )
    
    # Normalize monetary policy shock
    # to +1 percentage point on impact
    
    shock <- P[, 3] /
      (P[3, 3] * original_sd[3])
    
    result <- matrix(
      NA_real_,
      nrow = horizons + 1,
      ncol = m
    )
    
    colnames(result) <- variables
    
    psi_previous <- diag(m)
    
    psi_previous2 <- matrix(
      0,
      nrow = m,
      ncol = m
    )
    
    # Impact response
    
    result[1, ] <-
      as.numeric(
        psi_previous %*% shock
      ) * original_sd
    
    # Future responses
    
    for (h in seq_len(horizons)) {
      
      psi_current <-
        A1 %*% psi_previous +
        A2 %*% psi_previous2
      
      result[h + 1, ] <-
        as.numeric(
          psi_current %*% shock
        ) * original_sd
      
      psi_previous2 <- psi_previous
      
      psi_previous <- psi_current
    }
    
    result
  }
  
  
  # ==========================================
  # 6. VAR STABILITY FUNCTION
  # ==========================================
  
  calculate_max_root <- function(B) {
    
    A1 <- t(
      B[
        2:(m + 1),
        ,
        drop = FALSE
      ]
    )
    
    A2 <- t(
      B[
        (m + 2):(2 * m + 1),
        ,
        drop = FALSE
      ]
    )
    
    companion <- rbind(
      cbind(A1, A2),
      
      cbind(
        diag(m),
        matrix(0, m, m)
      )
    )
    
    max(
      Mod(
        eigen(
          companion,
          only.values = TRUE
        )$values
      )
    )
  }
  
  
  # ==========================================
  # 7. RUN MCMC
  # ==========================================
  
  n_chains <- 3
  
  burn_in <- 750
  
  n_keep <- 1000
  
  chain_traces <- vector(
    "list",
    n_chains
  )
  
  irf_draws <- array(
    NA_real_,
    dim = c(
      n_chains * n_keep,
      horizons + 1,
      m
    )
  )
  
  max_roots <- rep(
    NA_real_,
    n_chains * n_keep
  )
  
  cat("\nRUNNING GIBBS SAMPLING\n")
  
  for (chain in seq_len(n_chains)) {
    
    B <- solve(
      crossprod(X),
      crossprod(X, Y)
    )
    
    Sigma <- crossprod(
      Y - X %*% B
    ) / n
    
    Sigma <- Sigma * (
      0.8 + 0.2 * chain
    )
    
    trace_matrix <- matrix(
      NA_real_,
      nrow = n_keep,
      ncol = length(tracked_names)
    )
    
    colnames(trace_matrix) <- tracked_names
    
    for (
      iteration in seq_len(
        burn_in + n_keep
      )
    ) {
      
      Sigma <- draw_sigma(B)
      
      B <- draw_B(Sigma)
      
      if (iteration > burn_in) {
        
        j <- iteration - burn_in
        
        index <-
          (chain - 1) * n_keep + j
        
        trace_matrix[j, ] <- c(
          B[2, 1],
          B[3, 2],
          B[4, 3],
          Sigma[3, 3]
        )
        
        irf_draws[index, , ] <-
          calculate_irf(
            B,
            Sigma
          )
        
        max_roots[index] <-
          calculate_max_root(B)
      }
    }
    
    chain_traces[[chain]] <- trace_matrix
    
    cat(
      "Chain",
      chain,
      "completed\n"
    )
  }
  
  
  # ==========================================
  # 8. SAVE MCMC RESULTS IMMEDIATELY
  # ==========================================
  
  saveRDS(
    list(
      chain_traces = chain_traces,
      irf_draws = irf_draws,
      max_roots = max_roots
    ),
    posterior_path
  )
  
  cat(
    "\nPosterior draws saved successfully.\n"
  )
}


# ==========================================
# 9. VALIDATE POSTERIOR DRAWS
# ==========================================

stopifnot(
  length(chain_traces) == 3,
  all(
    vapply(
      chain_traces,
      ncol,
      integer(1)
    ) == 4
  ),
  length(dim(irf_draws)) == 3,
  dim(irf_draws)[1] == length(max_roots),
  dim(irf_draws)[2] == horizons + 1,
  dim(irf_draws)[3] == m,
  all(is.finite(max_roots)),
  all(is.finite(irf_draws))
)

cat(
  "\nSaved posterior draws:",
  dim(irf_draws)[1],
  "\n"
)


# ==========================================
# 10. MCMC CONVERGENCE DIAGNOSTICS
# ==========================================

mcmc_chains <- do.call(
  coda::mcmc.list,
  lapply(
    chain_traces,
    coda::mcmc
  )
)

psrf <- coda::gelman.diag(
  mcmc_chains,
  autoburnin = FALSE,
  multivariate = FALSE
)$psrf

rhat <- as.numeric(
  psrf[tracked_names, 1]
)


# Calculate ESS separately for each parameter

ess <- vapply(
  seq_along(tracked_names),
  
  function(j) {
    
    sum(
      vapply(
        chain_traces,
        
        function(x) {
          
          as.numeric(
            coda::effectiveSize(
              coda::mcmc(
                x[, j]
              )
            )
          )[1]
          
        },
        
        numeric(1)
      )
    )
  },
  
  numeric(1)
)


diagnostics <- tibble(
  parameter = tracked_names,
  rhat = rhat,
  effective_sample_size = ess
)

cat("\nMCMC CONVERGENCE DIAGNOSTICS\n")

print(
  diagnostics,
  width = Inf
)

readr::write_csv(
  diagnostics,
  "data/derived/blog11_mcmc_diagnostics.csv"
)


# ==========================================
# 11. CHECK VAR STABILITY
# ==========================================

stable <- max_roots < 1

stable_count <- sum(stable)

total_count <- length(stable)

stable_share <- mean(stable) * 100

cat("\nVAR STABILITY\n")

cat(
  "Stable draws:",
  stable_count,
  "of",
  total_count,
  "\n"
)

cat(
  "Share of stable VAR draws:",
  round(stable_share, 2),
  "%\n"
)

if (stable_count < 100) {
  
  stop(
    "Too few stable posterior draws."
  )
}


# ==========================================
# 12. MCMC TRACE PLOTS
# ==========================================

trace_data <- purrr::map_dfr(
  seq_along(chain_traces),
  
  function(i) {
    
    as_tibble(
      chain_traces[[i]]
    ) |>
      mutate(
        iteration = row_number(),
        chain = paste(
          "Chain",
          i
        )
      )
  }
)

trace_long <- trace_data |>
  pivot_longer(
    cols = all_of(tracked_names),
    names_to = "parameter",
    values_to = "value"
  )

trace_plot <- ggplot(
  trace_long,
  aes(
    x = iteration,
    y = value,
    color = chain
  )
) +
  geom_line(
    linewidth = 0.35,
    alpha = 0.65
  ) +
  facet_wrap(
    ~parameter,
    scales = "free_y",
    ncol = 2
  ) +
  labs(
    title = "MCMC Trace Plots",
    subtitle = "Three Gibbs chains after burn-in",
    x = "Saved iteration",
    y = "Posterior draw",
    color = "Chain"
  ) +
  theme_minimal(base_size = 12)

ggsave(
  "images/blog11_mcmc_trace.png",
  trace_plot,
  width = 10,
  height = 7,
  dpi = 160
)


# ==========================================
# 13. SUMMARIZE IMPULSE RESPONSES
# ==========================================

summarize_irfs <- function(draws) {
  
  purrr::map_dfr(
    seq_len(m),
    
    function(v) {
      
      purrr::map_dfr(
        0:horizons,
        
        function(h) {
          
          values <- draws[
            ,
            h + 1,
            v
          ]
          
          tibble(
            variable = variables[v],
            horizon = h,
            
            lower = as.numeric(
              quantile(
                values,
                0.05
              )
            ),
            
            median = median(values),
            
            upper = as.numeric(
              quantile(
                values,
                0.95
              )
            )
          )
        }
      )
    }
  )
}


# All posterior draws

irf_all <- summarize_irfs(
  irf_draws
)


# Stable posterior draws only

irf_stable <- summarize_irfs(
  irf_draws[
    stable,
    ,
    ,
    drop = FALSE
  ]
)


# ==========================================
# 14. SAVE IRF RESULTS
# ==========================================

# Main results use stable draws

readr::write_csv(
  irf_stable,
  "data/derived/blog11_irf_summary.csv"
)

# Original results using all draws

readr::write_csv(
  irf_all,
  "data/derived/blog11_irf_all_draws.csv"
)


# ==========================================
# 15. STABILITY SENSITIVITY CHECK
# ==========================================

sensitivity <- bind_rows(
  
  mutate(
    irf_all,
    sample = "All draws"
  ),
  
  mutate(
    irf_stable,
    sample = "Stable draws only"
  )
  
) |>
  filter(
    horizon %in% c(
      0, 3, 6, 12, 24
    )
  ) |>
  select(
    sample,
    variable,
    horizon,
    lower,
    median,
    upper
  )

readr::write_csv(
  sensitivity,
  "data/derived/blog11_irf_stability_check.csv"
)


# ==========================================
# 16. PLOT IMPULSE RESPONSES
# ==========================================

irf_plot_data <- irf_stable |>
  mutate(
    variable = factor(
      variable,
      levels = variables,
      labels = c(
        "Industrial Production Growth",
        "Monthly Inflation",
        "Federal Funds Rate"
      )
    )
  )

irf_plot <- ggplot(
  irf_plot_data,
  aes(x = horizon)
) +
  geom_ribbon(
    aes(
      ymin = lower,
      ymax = upper
    ),
    fill = "#91B5D8",
    alpha = 0.45
  ) +
  geom_line(
    aes(y = median),
    color = "#174A7E",
    linewidth = 1
  ) +
  geom_hline(
    yintercept = 0,
    linetype = "dashed",
    color = "gray50"
  ) +
  facet_wrap(
    ~variable,
    scales = "free_y",
    ncol = 1
  ) +
  labs(
    title = "Responses to a Monetary Policy Shock",
    subtitle = paste(
      "+1 pp rate shock;",
      "stable draws;",
      "pointwise 90% credible intervals"
    ),
    x = "Months after shock",
    y = "Response (percentage points)"
  ) +
  theme_minimal(base_size = 12)

ggsave(
  "images/blog11_monetary_policy_irf.png",
  irf_plot,
  width = 9,
  height = 8,
  dpi = 160
)


# ==========================================
# 17. PRINT MAIN RESULTS
# ==========================================

cat(
  "\nMAIN IRF RESULTS (STABLE DRAWS)\n"
)

print(
  irf_stable |>
    filter(
      horizon %in% c(
        0, 3, 6, 12, 24
      )
    ),
  n = Inf,
  width = Inf
)


# ==========================================
# 18. PRINT SENSITIVITY COMPARISON
# ==========================================

cat(
  "\nSTABILITY SENSITIVITY CHECK (ALL vs STABLE)\n"
)

print(
  sensitivity |>
    filter(
      variable %in% c(
        "ip_growth",
        "inflation"
      )
    ),
  n = Inf,
  width = Inf
)


# ==========================================
# 19. VERIFY SAVED FILES
# ==========================================

outputs <- c(
  posterior_path,
  
  "data/derived/blog11_mcmc_diagnostics.csv",
  
  "data/derived/blog11_irf_summary.csv",
  
  "data/derived/blog11_irf_all_draws.csv",
  
  "data/derived/blog11_irf_stability_check.csv",
  
  "images/blog11_mcmc_trace.png",
  
  "images/blog11_monetary_policy_irf.png"
)

cat("\nFILES SAVED:\n")

print(
  normalizePath(
    outputs,
    mustWork = TRUE
  )
)