# Portfolio Risk Analytics API
# =============================
# Plumber REST service for portfolio risk data and analytics
#
# DISCLAIMER: This project contains synthetic data and analysis created
# for demonstration purposes only.

library(plumber)
library(tidyverse)

# Check if data exists
if (!file.exists("data/synthetic-portfolio-holdings.csv")) {
  source("data/generate_data.R", local = TRUE)
}

# Load data
holdings_df <- read_csv("data/synthetic-portfolio-holdings.csv", show_col_types = FALSE)
risk_metrics_df <- read_csv("data/synthetic-risk-metrics.csv", show_col_types = FALSE)
market_df <- read_csv("data/synthetic-market-data.csv", show_col_types = FALSE)

#* @apiTitle Sentinel Risk Partners API
#* @apiDescription Portfolio Risk Analytics REST API - **DISCLAIMER:** This project contains synthetic data for demonstration purposes only.
#* @apiVersion 1.0.0

#* Health check endpoint
#* @get /health
#* @response 200 API health status
function() {
  list(
    status = "healthy",
    message = "Portfolio Risk Analytics API is running",
    version = "1.0.0"
  )
}

#* Get portfolio holdings
#* @param asset_class:character Filter by asset class (optional)
#* @param sector:character Filter by sector (optional)
#* @param limit:int Maximum number of records (default: 50)
#* @get /data/holdings
#* @response 200 List of portfolio holdings
function(asset_class = NULL, sector = NULL, limit = 50) {
  data <- holdings_df

  if (!is.null(asset_class) && asset_class != "") {
    data <- data |> filter(asset_class == !!asset_class)
  }
  if (!is.null(sector) && sector != "") {
    data <- data |> filter(sector == !!sector)
  }

  data |>
    head(as.numeric(limit)) |>
    as.list() |>
    purrr::transpose()
}

#* Get risk metrics
#* @param ticker:character Filter by specific ticker (optional)
#* @param min_volatility:numeric Minimum volatility threshold (optional)
#* @param max_volatility:numeric Maximum volatility threshold (optional)
#* @param limit:int Maximum number of records (default: 50)
#* @get /data/risk-metrics
#* @response 200 List of risk metrics
function(ticker = NULL, min_volatility = NULL, max_volatility = NULL, limit = 50) {
  data <- risk_metrics_df

  if (!is.null(ticker) && ticker != "") {
    data <- data |> filter(ticker == !!ticker)
  }
  if (!is.null(min_volatility)) {
    data <- data |> filter(volatility >= as.numeric(min_volatility))
  }
  if (!is.null(max_volatility)) {
    data <- data |> filter(volatility <= as.numeric(max_volatility))
  }

  data |>
    head(as.numeric(limit)) |>
    as.list() |>
    purrr::transpose()
}

#* Get market benchmark data
#* @param index_name:character Filter by specific index (optional)
#* @param limit:int Maximum number of records (default: 100)
#* @get /data/market
#* @response 200 List of market data points
function(index_name = NULL, limit = 100) {
  data <- market_df

  if (!is.null(index_name) && index_name != "") {
    data <- data |> filter(index_name == !!index_name)
  }

  data |>
    head(as.numeric(limit)) |>
    mutate(date = as.character(date)) |>
    as.list() |>
    purrr::transpose()
}

#* Get portfolio summary statistics
#* @get /summary
#* @response 200 Portfolio summary metrics
function() {
  portfolio_data <- holdings_df |>
    left_join(risk_metrics_df, by = c("ticker", "security_name"))

  list(
    total_holdings = nrow(holdings_df),
    total_market_value = sum(holdings_df$market_value),
    avg_volatility = mean(risk_metrics_df$volatility, na.rm = TRUE),
    median_volatility = median(risk_metrics_df$volatility, na.rm = TRUE),
    avg_sharpe_ratio = mean(risk_metrics_df$sharpe_ratio, na.rm = TRUE),
    avg_beta = mean(risk_metrics_df$beta, na.rm = TRUE),
    avg_var_95 = mean(risk_metrics_df$var_95, na.rm = TRUE),
    avg_var_99 = mean(risk_metrics_df$var_99, na.rm = TRUE),
    avg_max_drawdown = mean(risk_metrics_df$max_drawdown, na.rm = TRUE)
  )
}

#* Get top risk contributors
#* @param top_n:int Number of top contributors to return (default: 10)
#* @get /analysis/risk-contributors
#* @response 200 Top risk contributors
function(top_n = 10) {
  portfolio_data <- holdings_df |>
    left_join(risk_metrics_df, by = c("ticker", "security_name")) |>
    mutate(risk_contribution = weight * volatility) |>
    arrange(desc(risk_contribution)) |>
    head(as.numeric(top_n)) |>
    select(ticker, security_name, asset_class, weight, volatility, risk_contribution)

  portfolio_data |>
    as.list() |>
    purrr::transpose()
}

#* Get asset allocation
#* @get /analysis/asset-allocation
#* @response 200 Portfolio allocation by asset class
function() {
  holdings_df |>
    group_by(asset_class) |>
    summarise(
      total_value = sum(market_value),
      total_weight = sum(weight),
      .groups = "drop"
    ) |>
    arrange(desc(total_value)) |>
    as.list() |>
    purrr::transpose()
}

#* Root endpoint
#* @get /
function() {
  list(
    message = "Welcome to Sentinel Risk Partners Portfolio Analytics API",
    disclaimer = "This project contains synthetic data for demonstration purposes only.",
    documentation = "/docs",
    version = "1.0.0"
  )
}
