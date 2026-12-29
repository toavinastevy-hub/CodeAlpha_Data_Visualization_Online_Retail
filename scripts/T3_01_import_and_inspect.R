# ==========================================================
# CodeAlpha Task 3 - Data Visualization: Online Retail
# Script 01: Import and inspect the raw data
# ==========================================================

# ---- 1. Load packages ------------------------------------
library(tidyverse)   # data handling and ggplot2
library(readxl)      # reads Excel (.xlsx) files

# ---- 2. Import the raw data (this can take about a minute) ----
# The raw file is never edited. Cleaning will happen later, on a copy.
retail_raw <- read_excel("data/raw/Online_Retail.xlsx")

# ---- 3. Size and structure -------------------------------
dim(retail_raw)         # rows and columns
glimpse(retail_raw)     # column names, types and first values

# ---- 4. Missing values per column ------------------------
colSums(is.na(retail_raw))

# ---- 5. Period covered ------------------------------------
range(retail_raw$InvoiceDate)

# ---- 6. Cancellations, odd quantities and prices ----------
# Invoice numbers starting with "C" are cancellations (returns).
sum(str_starts(retail_raw$InvoiceNo, "C"))
sum(retail_raw$Quantity <= 0)     # zero or negative quantities
sum(retail_raw$UnitPrice <= 0)    # zero or negative prices
sum(duplicated(retail_raw))       # identical rows

# ---- 7. How many invoices, customers, products, countries? ----
n_distinct(retail_raw$InvoiceNo)
n_distinct(retail_raw$CustomerID, na.rm = TRUE)
n_distinct(retail_raw$StockCode)
n_distinct(retail_raw$Country)

# ---- 8. Where are the customers? --------------------------
retail_raw %>%
  count(Country, sort = TRUE) %>%
  mutate(percent = round(100 * n / sum(n), 1)) %>%
  head(8)

# ---- 9. Rows per month -------------------------------------
retail_raw %>%
  mutate(month = format(InvoiceDate, "%Y-%m")) %>%
  count(month)
