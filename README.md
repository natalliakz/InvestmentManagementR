# Sentinel Risk Partners - Portfolio Risk Analytics (R)

A comprehensive portfolio risk analytics demonstration showcasing Posit's data science platform using R, Shiny, Plumber, and tidymodels.

**Created for**: Twelve Securis (Prospect)
**Industry**: Investment Management
**Focus**: Risk Analytics

## Overview

This project demonstrates portfolio risk analytics using R and the tidyverse ecosystem. It includes interactive Shiny dashboards, Plumber REST APIs, and comprehensive analysis capabilities - all powered by synthetic data.

## Quick Start

### Prerequisites
- R 4.4+
- RStudio or Positron (recommended)

### Installation

```r
# Install renv if not already installed
install.packages("renv")

# Restore project dependencies
renv::restore()
```

### Generate Data

```r
# Generate synthetic data (required first step)
source("data/generate_data.R")
```

### Running the Applications

**Shiny Dashboard:**
```r
shiny::runApp("app.R")
```
Then visit `http://localhost:XXXX` (port shown in console)

**Plumber API:**
```r
library(plumber)
pr("api.R") |> pr_run(port = 8000)
```
Then visit `http://localhost:8000/__docs__/` for interactive API documentation

## Project Structure

```
├── data/
│   ├── generate_data.R             # Synthetic data generation
│   └── synthetic-*.csv              # Generated datasets (not in git)
├── ml/                              # ML artifacts (if generated)
├── app.R                            # Shiny dashboard application
├── api.R                            # Plumber REST API
├── _brand.yml                       # Sentinel Risk Partners branding
├── renv.lock                        # R dependency lock file
└── renv/                            # R environment directory
```

## Features

### 📊 Interactive Dashboard (Shiny)

- **Portfolio Overview**: Key metrics, asset allocation, sector exposure
- **Risk Metrics**: Volatility, beta, VaR distributions, risk-return profiles
- **Holdings Table**: Detailed portfolio positions with filtering

Features branded theme using `bslib` and `_brand.yml`.

### 🔌 REST API (Plumber)

**Endpoints:**
- `GET /health` - Health check
- `GET /data/holdings` - Portfolio holdings with filtering
- `GET /data/risk-metrics` - Risk metrics by security
- `GET /data/market` - Market benchmark data
- `GET /summary` - Portfolio summary statistics
- `GET /analysis/risk-contributors` - Top risk contributors
- `GET /analysis/asset-allocation` - Asset allocation breakdown
- `GET /__docs__/` - Interactive API documentation

## Data

### Synthetic Datasets

All data is **synthetic and AI-generated** for demonstration:

1. **Portfolio Holdings** (`synthetic-portfolio-holdings.csv`)
   - 50 securities across 5 asset classes
   - Sectors, regions, quantities, prices, weights

2. **Historical Returns** (`synthetic-historical-returns.csv`)
   - 3 years of daily returns
   - Cumulative return calculations

3. **Risk Metrics** (`synthetic-risk-metrics.csv`)
   - Volatility, VaR, Sharpe ratio, beta
   - Max drawdown, tracking error

4. **Market Data** (`synthetic-market-data.csv`)
   - 4 benchmark indices
   - Daily returns and index values

### Regenerating Data

```r
source("data/generate_data.R")
```

Data is automatically generated if missing when running applications.

## Customization

### Branding

Edit `_brand.yml` to customize colors, fonts, and company information. The Shiny app automatically applies branding via `bslib`.

### Data Parameters

Modify `data/generate_data.R` to adjust:
- Number of holdings: `n_holdings` parameter
- Time periods: `n_days` parameter
- Asset allocation probabilities
- Risk parameters

## Deployment on Posit Connect

### Publishing the Dashboard

From RStudio/Positron:
1. Open `app.R`
2. Click the Publish button
3. Select Posit Connect
4. Configure deployment settings

Or use `rsconnect`:
```r
library(rsconnect)
deployApp(appFiles = "app.R")
```

### Publishing the API

```r
library(rsconnect)
deployAPI("api.R")
```

## Dependencies

Key R packages (managed by `renv`):
- `tidyverse` - Data manipulation and visualization
- `shiny` - Interactive dashboard framework
- `bslib` - Bootstrap theming
- `plumber` - REST API framework
- `plotly` - Interactive visualizations
- `gt` - Beautiful tables
- `tidymodels` - Machine learning toolkit

All dependencies are locked in `renv.lock` for reproducibility.

## Development

### Environment Management

```r
# Install new package
install.packages("package-name")

# Snapshot dependencies
renv::snapshot()

# Restore dependencies
renv::restore()

# Update packages
renv::update()
```

### Adding New Features

1. Install required packages
2. Update code
3. Test locally
4. Run `renv::snapshot()` to update `renv.lock`
5. Deploy to Connect

## Troubleshooting

**Data not found error:**
```r
source("data/generate_data.R")
```

**Package load errors:**
```r
renv::restore()
```

**Port already in use:**
```r
# Shiny
shiny::runApp("app.R", port = 3838)

# Plumber
pr("api.R") |> pr_run(port = 8001)
```

**renv out of sync:**
```r
renv::status()
renv::restore()
```

## Next Steps

1. **Explore the Dashboard**: Run `shiny::runApp("app.R")` and explore different views
2. **Test the API**: Visit `/__docs__/` endpoint for interactive testing
3. **Customize**: Modify `_brand.yml` and data parameters
4. **Deploy**: Publish to Posit Connect

## Support

- **Posit Documentation**: https://docs.posit.co
- **Shiny Docs**: https://shiny.posit.co
- **Plumber Docs**: https://www.rplumber.io
- **Contact**: Your Posit account team

## Important Disclaimer

**This project contains synthetic data and analysis created for demonstration purposes only.**

All data, insights, business scenarios, and analytics presented in this demonstration project have been artificially generated using AI. The data does not represent actual business information, performance metrics, customer data, or operational statistics.

### Key Points:

- **Synthetic Data**: All datasets are computer-generated and designed to illustrate analytical capabilities
- **Illustrative Analysis**: Insights and recommendations are examples of the types of analysis possible with Posit tools
- **No Actual Business Data**: No real business information or data was used or accessed in creating this demonstration
- **Educational Purpose**: This project serves as a technical demonstration of data science workflows and reporting capabilities
- **AI-Generated Content**: Analysis, commentary, and business scenarios were created by AI for illustration purposes
- **No Real-World Implications**: The scenarios and insights presented should not be interpreted as actual business advice or strategies

This demonstration showcases how Posit's data science platform and open-source tools can be applied to the Investment Management industry. The synthetic data and analysis provide a foundation for understanding the potential value of implementing similar analytical workflows with actual business data.

For questions about adapting these techniques to your real business scenarios, please contact your Posit representative.

---

*This demonstration was created using Posit's commercial data science tools and open-source packages. All synthetic data and analysis are provided for evaluation purposes only.*
