# CodeAlpha_Data_Visualization_Online_Retail

**Turning one year of online retail transactions into business insight**
CodeAlpha Data Analytics Internship, Task 3 (Data Visualization), completed in R.

## What this project does

This project uses about 540,000 transaction lines from a UK online gift retailer (December 2010 to December 2011). It builds seven charts with ggplot2, and each chart answers one business question:

1. How did revenue change month by month?
2. When do customers buy (weekday and hour)?
3. Which products bring in the most revenue?
4. Which countries matter outside the UK?
5. How concentrated is customer value?
6. How much of sales comes back as returns?
7. How big is a typical order?

## Main findings

- Revenue peaked at **£1.45M in November 2011**. September to November made up 41% of January to November 2011 revenue.
- About **75%** of revenue arrives between 10:00 and 15:59.
- The top 10 products earn only 8.1% of revenue, but the top 20% of products earn 78%.
- The UK accounts for 84.7% of revenue. The Netherlands and Ireland lead the other countries but rely on very few customers.
- The top 20% of customers bring in about 74% of revenue (among customers with an ID).
- Returns are 2.3% of sales. April's spike comes mainly from one £23k return invoice.
- Orders of £1,000 or more are 8.8% of orders and 45% of revenue.

The full explanation of every chart, with recommendations and limitations, is in [`reports/Visualization_Report.md`](reports/Visualization_Report.md).

## Charts

| | |
|---|---|
| ![Monthly revenue](visualizations/01_monthly_revenue.png) | ![Weekday and hour](visualizations/02_weekday_hour_heatmap.png) |
| ![Top products](visualizations/03_top_products.png) | ![Countries](visualizations/04_revenue_by_country_excl_uk.png) |
| ![Customers](visualizations/05_customer_concentration.png) | ![Returns](visualizations/06_monthly_return_rate.png) |
| ![Order value](visualizations/07_order_value_distribution.png) | |

## Dataset

- **Name:** Online Retail
- **Author:** Chen, D. (2015)
- **Source:** UCI Machine Learning Repository, https://archive.ics.uci.edu/dataset/352/online+retail
- **DOI:** https://doi.org/10.24432/C5BW33
- **Licence:** CC BY 4.0 (credit the author)
- **Size:** 541,909 rows and 8 columns

The raw data file is **not included** in this repository, because of its size. To reproduce the analysis, download the dataset from the link above and save the Excel file as `data/raw/Online_Retail.xlsx` (rename it if needed).

## Project structure

```
CodeAlpha_Data_Visualization_Online_Retail/
  ├── data/
  │   ├── raw/                 put Online_Retail.xlsx here (not included)
  │   └── processed/           cleaned data (created by the scripts)
  ├── scripts/
  │   ├── 00_run_all.R         runs everything in order
  │   ├── 00_theme.R           shared colours and chart theme
  │   ├── 01_import_and_inspect.R
  │   ├── 02_clean_data.R
  │   ├── 03_trend_and_timing_charts.R
  │   ├── 04_product_country_customer_charts.R
  │   └── 05_returns_and_order_charts.R
  ├── visualizations/          7 charts (PNG)
  ├── reports/
  │   ├── Visualization_Report.md
  │   ├── tables/              result tables (CSV)
  │   └── results/             printed output of each script
  └── README.md
```

## How to reproduce the analysis

1. Install R (version 4.3 or later) and RStudio.
2. Download or clone this repository.
3. Download the dataset (see above) and save it as `data/raw/Online_Retail.xlsx`.
4. Open the folder as an RStudio project, so that the working directory is the main project folder.
5. Install the required packages (once):
   ```r
   install.packages(c("tidyverse", "readxl"))
   ```
6. Run the whole project:
   ```r
   source("scripts/00_run_all.R")
   ```
   Reading the Excel file takes about a minute. The scripts recreate the cleaned data, all seven charts and the result tables.

## Data preparation in brief

Exact duplicates, zero or negative quantities and prices, non-product lines (postage, fees) and three orders cancelled within minutes were removed from sales. Returns (cancelled invoices) are analysed separately. Rows without a customer ID are kept, except in the customer chart. See the report for every decision and the row count at each step.

## Limitations

The data has no cost or profit information, no product category and covers only one year (December 2011 is incomplete). About 85% of revenue is from the UK, and 25% of sales rows have no customer ID. No Saturday transactions are recorded. Findings describe this retailer's data and show patterns, not causes. See section 7 of the report.

## Author

Andrianaivosolo Toavina Dylan Stevy

