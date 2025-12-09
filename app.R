# Portfolio Risk Analytics Dashboard
# ===================================
# Interactive Shiny application for portfolio risk analysis
#
# DISCLAIMER: This project contains synthetic data and analysis created
# for demonstration purposes only.

library(shiny)
library(bslib)
library(tidyverse)
library(plotly)
library(gt)

# Check if data exists, generate if needed
if (!file.exists("data/synthetic-portfolio-holdings.csv")) {
  message("Data not found. Generating synthetic data...")
  source("data/generate_data.R", local = TRUE)
}

# Load data
holdings_df <- read_csv("data/synthetic-portfolio-holdings.csv", show_col_types = FALSE)
risk_metrics_df <- read_csv("data/synthetic-risk-metrics.csv", show_col_types = FALSE)
returns_df <- read_csv("data/synthetic-historical-returns.csv", show_col_types = FALSE)
market_df <- read_csv("data/synthetic-market-data.csv", show_col_types = FALSE)

# Merge holdings with risk metrics
portfolio_data <- holdings_df |>
  left_join(risk_metrics_df, by = c("ticker", "security_name"))

# UI Definition
ui <- page_sidebar(
  theme = bs_theme(brand = "_brand.yml"),
  title = "Portfolio Risk Analytics",
  sidebar = sidebar(
    title = "Filters",
    selectInput("asset_class", "Asset Class",
                choices = c("All", unique(holdings_df$asset_class)),
                selected = "All"),
    selectInput("sector", "Sector",
                choices = c("All", unique(holdings_df$sector)),
                selected = "All"),
    selectInput("region", "Region",
                choices = c("All", unique(holdings_df$region)),
                selected = "All"),
    hr(),
    helpText("⚠️ This dashboard contains synthetic data for demonstration purposes only.")
  ),

  # Main content
  navset_card_tab(
    title = "Sentinel Risk Partners - Risk Management Dashboard",

    # Tab 1: Overview
    nav_panel(
      title = "Overview",
      layout_column_wrap(
        width = 1/4,
        value_box(
          title = "Total Portfolio Value",
          value = textOutput("total_value"),
          showcase = icon("dollar-sign"),
          theme = "primary"
        ),
        value_box(
          title = "Number of Holdings",
          value = textOutput("n_holdings"),
          showcase = icon("list"),
          theme = "info"
        ),
        value_box(
          title = "Avg Volatility",
          value = textOutput("avg_volatility"),
          showcase = icon("chart-line"),
          theme = "warning"
        ),
        value_box(
          title = "Avg Sharpe Ratio",
          value = textOutput("avg_sharpe"),
          showcase = icon("trophy"),
          theme = "success"
        )
      ),
      layout_column_wrap(
        width = 1/2,
        card(
          card_header("Asset Allocation"),
          plotlyOutput("asset_allocation_plot", height = "350px")
        ),
        card(
          card_header("Top 10 Sector Exposures"),
          plotlyOutput("sector_plot", height = "350px")
        )
      ),
      card(
        card_header("Regional Distribution"),
        plotlyOutput("regional_plot", height = "300px")
      )
    ),

    # Tab 2: Risk Metrics
    nav_panel(
      title = "Risk Metrics",
      layout_column_wrap(
        width = 1/2,
        card(
          card_header("Volatility Distribution"),
          plotlyOutput("volatility_dist", height = "300px")
        ),
        card(
          card_header("Beta Distribution"),
          plotlyOutput("beta_dist", height = "300px")
        )
      ),
      card(
        card_header("Risk-Return Profile"),
        plotlyOutput("risk_return_plot", height = "400px")
      ),
      card(
        card_header("Top 15 Risk Contributors"),
        plotlyOutput("risk_contributors", height = "400px")
      )
    ),

    # Tab 3: Holdings
    nav_panel(
      title = "Holdings",
      card(
        card_header("Portfolio Holdings Table"),
        gt_output("holdings_table")
      )
    )
  )
)

# Server Logic
server <- function(input, output, session) {

  # Reactive filtered data
  filtered_data <- reactive({
    data <- portfolio_data

    if (input$asset_class != "All") {
      data <- data |> filter(asset_class == input$asset_class)
    }
    if (input$sector != "All") {
      data <- data |> filter(sector == input$sector)
    }
    if (input$region != "All") {
      data <- data |> filter(region == input$region)
    }

    data
  })

  # Value boxes
  output$total_value <- renderText({
    scales::dollar(sum(filtered_data()$market_value), accuracy = 1)
  })

  output$n_holdings <- renderText({
    nrow(filtered_data())
  })

  output$avg_volatility <- renderText({
    scales::percent(mean(filtered_data()$volatility, na.rm = TRUE), accuracy = 0.01)
  })

  output$avg_sharpe <- renderText({
    sprintf("%.2f", mean(filtered_data()$sharpe_ratio, na.rm = TRUE))
  })

  # Asset allocation plot
  output$asset_allocation_plot <- renderPlotly({
    asset_data <- filtered_data() |>
      group_by(asset_class) |>
      summarise(total_value = sum(market_value), .groups = "drop")

    plot_ly(asset_data, labels = ~asset_class, values = ~total_value,
            type = "pie", textposition = "inside",
            textinfo = "label+percent") |>
      layout(showlegend = FALSE)
  })

  # Sector plot
  output$sector_plot <- renderPlotly({
    sector_data <- filtered_data() |>
      group_by(sector) |>
      summarise(total_weight = sum(weight), .groups = "drop") |>
      arrange(desc(total_weight)) |>
      head(10)

    plot_ly(sector_data, x = ~total_weight, y = ~reorder(sector, total_weight),
            type = "bar", orientation = "h") |>
      layout(yaxis = list(title = ""), xaxis = list(title = "Portfolio Weight"))
  })

  # Regional plot
  output$regional_plot <- renderPlotly({
    regional_data <- filtered_data() |>
      group_by(region) |>
      summarise(total_weight = sum(weight), .groups = "drop")

    plot_ly(regional_data, x = ~region, y = ~total_weight,
            type = "bar", marker = list(color = "steelblue")) |>
      layout(xaxis = list(title = "Region"), yaxis = list(title = "Portfolio Weight"))
  })

  # Volatility distribution
  output$volatility_dist <- renderPlotly({
    plot_ly(filtered_data(), x = ~volatility, type = "histogram",
            marker = list(color = "steelblue")) |>
      add_vline(x = mean(filtered_data()$volatility, na.rm = TRUE),
                line = list(color = "red", dash = "dash")) |>
      layout(xaxis = list(title = "Annualized Volatility"),
             yaxis = list(title = "Frequency"))
  })

  # Beta distribution
  output$beta_dist <- renderPlotly({
    plot_ly(filtered_data(), x = ~beta, type = "histogram",
            marker = list(color = "purple")) |>
      add_vline(x = 1.0, line = list(color = "black", dash = "dot")) |>
      layout(xaxis = list(title = "Beta"),
             yaxis = list(title = "Frequency"))
  })

  # Risk-return plot
  output$risk_return_plot <- renderPlotly({
    data <- filtered_data() |>
      mutate(expected_return = 0.02 + sharpe_ratio * volatility)

    plot_ly(data, x = ~volatility, y = ~expected_return,
            size = ~weight, color = ~asset_class,
            type = "scatter", mode = "markers",
            text = ~paste0(ticker, "<br>", security_name),
            hoverinfo = "text") |>
      layout(xaxis = list(title = "Volatility (Risk)"),
             yaxis = list(title = "Expected Return"))
  })

  # Risk contributors
  output$risk_contributors <- renderPlotly({
    risk_data <- filtered_data() |>
      mutate(risk_contribution = weight * volatility) |>
      arrange(desc(risk_contribution)) |>
      head(15)

    plot_ly(risk_data, x = ~risk_contribution,
            y = ~reorder(ticker, risk_contribution),
            type = "bar", orientation = "h",
            marker = list(color = "coral")) |>
      layout(yaxis = list(title = ""), xaxis = list(title = "Risk Contribution"))
  })

  # Holdings table
  output$holdings_table <- render_gt({
    filtered_data() |>
      select(ticker, security_name, asset_class, sector,
             market_value, weight, volatility, sharpe_ratio, beta) |>
      head(20) |>
      gt() |>
      fmt_currency(market_value, currency = "USD") |>
      fmt_percent(c(weight, volatility), decimals = 2) |>
      fmt_number(c(sharpe_ratio, beta), decimals = 2) |>
      tab_header(
        title = "Portfolio Holdings",
        subtitle = "Top 20 Holdings"
      )
  })
}

# Run the application
shinyApp(ui = ui, server = server)
