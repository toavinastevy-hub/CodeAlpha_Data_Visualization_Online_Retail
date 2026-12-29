# ==========================================================
# CodeAlpha Task 3 - Data Visualization: Online Retail
# Script 05: Chart 6 (monthly return rate) and Chart 7 (order value)
# Input : data/processed/sales_clean.rds, returns_clean.rds
# ==========================================================

library(tidyverse)
library(lubridate)
source("scripts/00_theme.R")

sales   <- readRDS("data/processed/sales_clean.rds")
returns <- readRDS("data/processed/returns_clean.rds")
dir.create("visualizations", showWarnings = FALSE)
dir.create("reports/tables", showWarnings = FALSE, recursive = TRUE)

# ==========================================================
# CHART 6: How much of sales comes back as returns?
# Return rate = value of cancelled (returned) goods in a month
#               divided by sales revenue in the same month.
# Note: a return may relate to a purchase made in an earlier month.
# ==========================================================
monthly <- sales %>%
  group_by(month) %>% summarise(sales = sum(revenue), .groups = "drop") %>%
  left_join(returns %>% group_by(month) %>%
              summarise(returned = sum(returned_value), .groups = "drop"),
            by = "month") %>%
  mutate(return_rate = 100 * returned / sales,
         partial = month == as_date("2011-12-01"))

overall_rate <- 100 * sum(returns$returned_value) / sum(sales$revenue)
cat("Overall return rate:", round(overall_rate, 2), "%\n")

# The single largest return invoice, and what the rate would be without it
invoice_returns <- returns %>%
  group_by(month, InvoiceNo, CustomerID) %>%
  summarise(value = sum(returned_value), .groups = "drop")
biggest <- slice_max(invoice_returns, value, n = 1)
month_total <- monthly$returned[monthly$month == biggest$month]
month_sales <- monthly$sales[monthly$month == biggest$month]
rate_without <- 100 * (month_total - biggest$value) / month_sales
cat("Largest return invoice:", biggest$InvoiceNo, "| value:", round(biggest$value),
    "| share of that month's returns:", round(100 * biggest$value / month_total), "%",
    "| month rate without it:", round(rate_without, 2), "%\n")

cat("Median return invoice value:", round(median(invoice_returns$value), 1), "\n")
rate_excl_big <- 100 * sum(invoice_returns$value[invoice_returns$value < 5000]) / sum(sales$revenue)
cat("Return rate excluding invoices of 5,000 or more:", round(rate_excl_big, 2), "%\n")

monthly <- monthly %>%
  mutate(bar_type = case_when(partial ~ "Incomplete month",
                              month == biggest$month ~ "Spike",
                              TRUE ~ "Normal"))
write_csv(mutate(monthly, sales = round(sales), returned = round(returned),
                 return_rate = round(return_rate, 2)),
          "reports/tables/monthly_return_rate.csv")
print(mutate(monthly, return_rate = round(return_rate, 2)) %>% select(month, return_rate, bar_type))

p6 <- ggplot(monthly, aes(x = month, y = return_rate, fill = bar_type)) +
  geom_col(width = 20, colour = retail_colours["primary"],
           linewidth = 0.3) +
  geom_hline(yintercept = overall_rate, linetype = "dashed", colour = retail_colours["grey"]) +
  geom_text(aes(label = sprintf("%.1f%%", return_rate)), vjust = -0.5, size = 3.3,
            colour = "grey20") +
  annotate("text", x = biggest$month + 20, y = 6.1,
           label = paste0("One return invoice (", gbp, round(biggest$value / 1000, 1),
                          "k, customer ", biggest$CustomerID, ")\nmakes up ",
                          round(100 * biggest$value / month_total), "% of that month's returns.\nWithout it the rate would be ",
                          round(rate_without, 1), "%."),
           hjust = 0, size = 3.3, colour = retail_colours["accent"], fontface = "bold") +
  scale_fill_manual(values = c("Normal" = unname(retail_colours["primary"]),
                               "Spike" = unname(retail_colours["accent"]),
                               "Incomplete month" = "white"), guide = "none") +
  scale_y_continuous(labels = label_number(suffix = "%", accuracy = 1),
                     limits = c(0, 7.5), expand = expansion(mult = c(0, 0.02))) +
  scale_x_date(date_breaks = "1 month", date_labels = "%b\n%Y") +
  labs(title = paste0("Returns average ", round(overall_rate, 1),
                      "% of sales; April's spike comes from one large return"),
       subtitle = paste0("Value of returned goods as a percentage of sales revenue, by month. ",
                         "Dashed line: average (", round(overall_rate, 1), "%)"),
       x = NULL, y = "Return rate (% of sales)",
       caption = paste0(source_note, "\nReturns are cancelled invoices and may relate to earlier purchases. ",
                        "December 2011 covers 1-9 December only (white bar).")) +
  theme_retail()

ggsave("visualizations/06_monthly_return_rate.png", p6, width = 9.5, height = 5.4, dpi = 200)

# Table: most returned products (value). Use with care: returns can relate
# to purchases made before the data starts, so product return rates may be overstated.
returned_products <- returns %>%
  group_by(StockCode) %>%
  summarise(product = first(Description), returned_value = round(sum(returned_value)),
            returned_units = -sum(Quantity), .groups = "drop") %>%
  left_join(sales %>% group_by(StockCode) %>%
              summarise(sales_revenue = round(sum(revenue)), .groups = "drop"),
            by = "StockCode") %>%
  arrange(desc(returned_value)) %>% head(10)
write_csv(returned_products, "reports/tables/top_returned_products.csv")

# ==========================================================
# CHART 7: How big is a typical order?
# ==========================================================
orders <- sales %>%
  group_by(InvoiceNo) %>%
  summarise(value = sum(revenue), .groups = "drop")

median_order <- median(orders$value)
big_threshold <- 1000
big_orders <- filter(orders, value >= big_threshold)
share_orders  <- 100 * nrow(big_orders) / nrow(orders)
share_revenue <- 100 * sum(big_orders$value) / sum(orders$value)
cat("\nOrders:", nrow(orders), "| median:", round(median_order, 1),
    "| mean:", round(mean(orders$value), 1), "\n")
cat("Orders of", big_threshold, "or more:", nrow(big_orders),
    "(", round(share_orders, 1), "% of orders) =", round(share_revenue, 1), "% of revenue\n")
write_csv(tibble(median_order = round(median_order, 1), mean_order = round(mean(orders$value), 1),
                 p90 = round(quantile(orders$value, 0.9)),
                 orders_1000_plus = nrow(big_orders),
                 share_of_orders_pct = round(share_orders, 1),
                 share_of_revenue_pct = round(share_revenue, 1)),
          "reports/tables/order_value_summary.csv")

p7 <- ggplot(orders, aes(x = value)) +
  geom_histogram(bins = 60, fill = retail_colours["primary"], colour = "white") +
  geom_vline(xintercept = median_order, linetype = "dashed", colour = retail_colours["accent"],
             linewidth = 0.7) +
  geom_vline(xintercept = big_threshold, linetype = "dashed", colour = retail_colours["grey"],
             linewidth = 0.8) +
  annotate("text", x = median_order, y = Inf, vjust = 1.6, hjust = 1.15, size = 3.6,
           colour = retail_colours["accent"], fontface = "bold",
           label = paste0("Median order:\n", gbp, round(median_order))) +
  annotate("text", x = big_threshold, y = Inf, vjust = 1.6, hjust = -0.06, size = 3.6,
           colour = "grey30", fontface = "bold",
           label = paste0("Orders of ", gbp, "1,000+:\n", round(share_orders, 1),
                          "% of orders,\n", round(share_revenue), "% of revenue")) +
  scale_x_log10(labels = label_number(prefix = gbp, big.mark = ","),
                breaks = c(10, 100, 1000, 10000)) +
  scale_y_continuous(labels = label_comma(), expand = expansion(mult = c(0, 0.05))) +
  labs(title = paste0("A typical order is about ", gbp, round(median_order, -1),
                      ", but orders over ", gbp, "1,000 bring in ", round(share_revenue),
                      "% of revenue"),
       subtitle = "Distribution of order value per invoice (horizontal axis on a logarithmic scale)",
       x = "Order value (GBP, log scale)", y = "Number of orders",
       caption = source_note) +
  theme_retail()

ggsave("visualizations/07_order_value_distribution.png", p7, width = 9, height = 5.4, dpi = 200)
cat("\nCharts saved in visualizations/\n")
