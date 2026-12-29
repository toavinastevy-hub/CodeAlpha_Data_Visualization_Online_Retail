# ==========================================================
# CodeAlpha Task 3 - Data Visualization: Online Retail
# Script 02: Clean the data
# Input : data/raw/Online_Retail.xlsx
# Output: data/processed/sales_clean.rds, returns_clean.rds,
#         cleaning_log.csv
# ==========================================================

library(tidyverse)
library(readxl)
library(lubridate)   # date helpers (installed with tidyverse)

# ---- 1. Import the raw data (the raw file is never changed) ----
retail_raw <- read_excel("data/raw/Online_Retail.xlsx")

# A small helper that records how many rows each cleaning step removes
cleaning_log <- tibble(step = character(), rows_removed = integer(), rows_left = integer())
log_step <- function(log, label, before, after) {
  add_row(log, step = label, rows_removed = before - after, rows_left = after)
}
cleaning_log <- add_row(cleaning_log, step = "Raw data",
                        rows_removed = 0L, rows_left = nrow(retail_raw))

# ---- 2. Remove exact duplicate rows -----------------------
# Identical in every column, including the invoice and the minute.
retail <- distinct(retail_raw)
cleaning_log <- log_step(cleaning_log, "Remove exact duplicate rows",
                         nrow(retail_raw), nrow(retail))

# ---- 3. Relabel three country names -----------------------
# EIRE = Republic of Ireland, RSA = South Africa, USA = United States.
retail <- retail %>%
  mutate(Country = recode(Country, "EIRE" = "Ireland",
                          "RSA" = "South Africa", "USA" = "United States"))

# ---- 4. Add helper columns ---------------------------------
retail <- retail %>%
  mutate(
    is_cancellation = str_starts(InvoiceNo, "C"),   # "C" = cancelled / returned
    is_product      = str_detect(StockCode, "^[0-9]{5}[A-Za-z]*$"),
    revenue         = Quantity * UnitPrice
  )

# ---- 5. Split cancellations (returns) from normal sales -----
returns_all <- filter(retail, is_cancellation)
sales       <- filter(retail, !is_cancellation)

# ---- 6. Sales: remove rows that are not real sales ----------
# Zero or negative quantity or price = stock adjustments, damaged goods,
# free items, "Adjust bad debt".
n0 <- nrow(sales)
sales <- filter(sales, Quantity > 0, UnitPrice > 0)
cleaning_log <- log_step(cleaning_log, "Sales: remove zero/negative quantity or price", n0, nrow(sales))

# Non-product lines: POST (postage), DOT, M (manual), D (discount),
# BANK CHARGES, AMAZONFEE, gift vouchers, etc.
n0 <- nrow(sales)
sales <- filter(sales, is_product)
cleaning_log <- log_step(cleaning_log, "Sales: remove non-product lines (postage, fees, etc.)", n0, nrow(sales))

# Three large orders that were cancelled within minutes of being placed:
#   541431 (74,215 jars)           cancelled by C541433 after 16 minutes,
#   581483 (80,995 paper birdies)  cancelled by C581484 after 12 minutes,
#   556444 (60 picnic baskets, GBP 38,970) cancelled by C556445 after 3 minutes
#          (that cancellation is a "Manual" line, so it has a non-product code).
# Together they would add about GBP 284,600 of revenue that never happened.
cancelled_at_once <- c("541431", "581483", "556444")
n0 <- nrow(sales)
sales <- filter(sales, !InvoiceNo %in% cancelled_at_once)
cleaning_log <- log_step(cleaning_log, "Sales: remove 3 orders cancelled within minutes", n0, nrow(sales))

# ---- 7. Returns: keep product returns only -----------------
returns <- returns_all %>%
  filter(is_product, !InvoiceNo %in% c("C541433", "C581484")) %>%
  mutate(returned_value = -revenue)     # positive money value of goods returned

# ---- 8. Add date and time columns to both tables ------------
add_time_columns <- function(df) {
  df %>% mutate(
    invoice_date = as_date(InvoiceDate),
    month        = floor_date(InvoiceDate, "month") %>% as_date(),
    weekday      = wday(InvoiceDate, label = TRUE, abbr = FALSE, week_start = 1,
                        locale = "C"),
    hour         = hour(InvoiceDate),
    partial_month = month == as_date("2011-12-01")   # data stops on 9 Dec 2011
  )
}
sales   <- add_time_columns(sales)   %>%
  mutate(has_customer_id = !is.na(CustomerID))
returns <- add_time_columns(returns)

# ---- 9. Save the cleaned tables ------------------------------
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
saveRDS(sales,   "data/processed/sales_clean.rds")
saveRDS(returns, "data/processed/returns_clean.rds")
write_csv(cleaning_log, "data/processed/cleaning_log.csv")

# ---- 10. Checks -------------------------------------------------
print(as.data.frame(cleaning_log))
cat("\nSales rows:", nrow(sales), "| Return rows:", nrow(returns), "\n")
cat("Total sales revenue (GBP):", format(round(sum(sales$revenue)), big.mark = ","), "\n")
cat("Total returned value (GBP):", format(round(sum(returns$returned_value)), big.mark = ","), "\n")
cat("Invoices:", n_distinct(sales$InvoiceNo),
    "| Customers:", n_distinct(sales$CustomerID, na.rm = TRUE),
    "| Products:", n_distinct(sales$StockCode),
    "| Countries:", n_distinct(sales$Country), "\n")
cat("Sales rows without CustomerID:", sum(!sales$has_customer_id),
    "(", round(100 * mean(!sales$has_customer_id), 1), "%) \n")
cat("Revenue from rows without CustomerID (GBP):",
    format(round(sum(sales$revenue[!sales$has_customer_id])), big.mark = ","), "\n")
cat("Missing Description in sales:", sum(is.na(sales$Description)), "\n")
cat("Date range:", format(min(sales$invoice_date)), "to", format(max(sales$invoice_date)), "\n")
cat("Weekdays present:", paste(levels(droplevels(sales$weekday)), collapse = ", "), "\n")
