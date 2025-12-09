# Synthetic Data Generation for Sentinel Risk Partners
# =====================================================
# This script generates synthetic investment portfolio and risk analytics data
# for demonstration purposes only. All data is artificially generated using AI.
#
# Generated datasets:
# - synthetic-portfolio-holdings.csv: Current portfolio positions
# - synthetic-historical-returns.csv: Historical daily returns
# - synthetic-risk-metrics.csv: Portfolio risk metrics
# - synthetic-market-data.csv: Market benchmark data

library(tidyverse)
library(lubridate)

# Set random seed for reproducibility
set.seed(42)

# Generate portfolio holdings
generate_portfolio_holdings <- function(n_holdings = 50) {

  # Asset categories
  asset_classes <- c('Equity', 'Fixed Income', 'Alternative', 'Real Estate', 'Commodities')
  asset_class_probs <- c(0.45, 0.30, 0.15, 0.07, 0.03)

  sectors <- c('Technology', 'Healthcare', 'Financial', 'Energy', 'Consumer',
               'Industrial', 'Materials', 'Utilities', 'Real Estate', 'Communications')

  regions <- c('North America', 'Europe', 'Asia Pacific', 'Emerging Markets', 'Global')

  # Generate holdings
  holdings <- tibble(
    holding_id = sprintf("H%04d", 1:n_holdings),
    security_name = sprintf("Security-%s%d", LETTERS[(1:n_holdings - 1) %% 26 + 1], 1:n_holdings),
    ticker = sprintf("SYN%03d", 1:n_holdings),
    asset_class = sample(asset_classes, n_holdings, replace = TRUE, prob = asset_class_probs),
    sector = sample(sectors, n_holdings, replace = TRUE),
    region = sample(regions, n_holdings, replace = TRUE),
    quantity = sample(100:10000, n_holdings, replace = TRUE),
    price = runif(n_holdings, 10, 500),
    currency = "USD"
  ) |>
    mutate(
      market_value = quantity * price
    )

  # Calculate weights
  total_value <- sum(holdings$market_value)
  holdings <- holdings |>
    mutate(weight = market_value / total_value)

  return(holdings)
}

# Generate historical returns
generate_historical_returns <- function(holdings_df, n_days = 252 * 3) {

  end_date <- Sys.Date()
  start_date <- end_date - days(n_days)
  dates <- seq.Date(start_date, end_date - days(1), by = "day")

  tickers <- holdings_df$ticker
  n_assets <- length(tickers)

  # Create correlation matrix
  correlation <- matrix(0.3, n_assets, n_assets)
  diag(correlation) <- 1.0

  # Generate returns with correlation
  mean_returns <- runif(n_assets, -0.001, 0.002)
  volatilities <- runif(n_assets, 0.01, 0.03)

  # Cholesky decomposition
  L <- chol(correlation)

  # Generate returns for each date
  returns_data <- map_dfr(dates, function(date) {
    # Generate correlated random returns
    uncorrelated <- rnorm(n_assets)
    correlated <- t(L) %*% uncorrelated

    tibble(
      date = date,
      ticker = tickers,
      daily_return = mean_returns + volatilities * as.vector(correlated)
    )
  })

  # Calculate cumulative returns per ticker
  returns_data <- returns_data |>
    group_by(ticker) |>
    arrange(date) |>
    mutate(
      cumulative_return = cumprod(1 + daily_return) - 1
    ) |>
    ungroup()

  return(returns_data)
}

# Generate risk metrics
generate_risk_metrics <- function(holdings_df, returns_df) {

  risk_metrics <- holdings_df |>
    select(ticker, security_name) |>
    rowwise() |>
    mutate(
      ticker_returns = list(returns_df |> filter(ticker == .data$ticker) |> pull(daily_return)),
      volatility = sd(unlist(ticker_returns)) * sqrt(252),  # Annualized
      var_95 = quantile(unlist(ticker_returns), 0.05),  # 95% VaR
      var_99 = quantile(unlist(ticker_returns), 0.01),  # 99% VaR
      sharpe_ratio = runif(1, 0.5, 2.5),
      beta = runif(1, 0.5, 1.5),
      max_drawdown = runif(1, -0.15, -0.05),
      tracking_error = runif(1, 0.01, 0.05),
      information_ratio = runif(1, -0.5, 1.5)
    ) |>
    select(-ticker_returns) |>
    ungroup()

  return(risk_metrics)
}

# Generate market data
generate_market_data <- function(n_days = 252 * 3) {

  end_date <- Sys.Date()
  start_date <- end_date - days(n_days)
  dates <- seq.Date(start_date, end_date - days(1), by = "day")

  indices <- c('Broad Market Index', 'Equity Index', 'Bond Index', 'Alternative Index')

  market_data <- map_dfr(indices, function(index_name) {
    # Generate index returns
    base_return <- runif(1, 0.0005, 0.0015)
    volatility <- runif(1, 0.008, 0.015)

    cumulative_value <- 100

    map_dfr(dates, function(date) {
      daily_return <- rnorm(1, base_return, volatility)
      cumulative_value <<- cumulative_value * (1 + daily_return)

      tibble(
        date = date,
        index_name = index_name,
        daily_return = daily_return,
        index_value = cumulative_value
      )
    })
  })

  return(market_data)
}

# Main function
main <- function() {
  cat("Generating synthetic data for Sentinel Risk Partners...\n")
  cat(strrep("=", 60), "\n\n")

  # Create data directory if it doesn't exist
  dir.create("data", showWarnings = FALSE)

  # Generate portfolio holdings
  cat("1. Generating portfolio holdings...\n")
  holdings_df <- generate_portfolio_holdings(n_holdings = 50)
  write_csv(holdings_df, "data/synthetic-portfolio-holdings.csv")
  cat("   ✓ Generated", nrow(holdings_df), "holdings\n\n")

  # Generate historical returns
  cat("2. Generating historical returns (3 years daily data)...\n")
  returns_df <- generate_historical_returns(holdings_df, n_days = 252 * 3)
  write_csv(returns_df, "data/synthetic-historical-returns.csv")
  cat("   ✓ Generated", nrow(returns_df), "return observations\n\n")

  # Generate risk metrics
  cat("3. Generating risk metrics...\n")
  risk_metrics_df <- generate_risk_metrics(holdings_df, returns_df)
  write_csv(risk_metrics_df, "data/synthetic-risk-metrics.csv")
  cat("   ✓ Generated risk metrics for", nrow(risk_metrics_df), "securities\n\n")

  # Generate market data
  cat("4. Generating market benchmark data...\n")
  market_df <- generate_market_data(n_days = 252 * 3)
  write_csv(market_df, "data/synthetic-market-data.csv")
  cat("   ✓ Generated", nrow(market_df), "market data points\n\n")

  cat(strrep("=", 60), "\n")
  cat("✓ All synthetic data generated successfully!\n\n")
  cat("Generated files:\n")
  cat("  - data/synthetic-portfolio-holdings.csv\n")
  cat("  - data/synthetic-historical-returns.csv\n")
  cat("  - data/synthetic-risk-metrics.csv\n")
  cat("  - data/synthetic-market-data.csv\n\n")
  cat("Note: All data is synthetic and generated for demonstration purposes only.\n")
}

# Run main function
if (!interactive()) {
  main()
}
