# ==========================================================
# CodeAlpha Task 3 - Data Visualization: Online Retail
# Script 03: Chart 1 (monthly revenue) and Chart 2 (when customers buy)
# Input : data/processed/sales_clean.rds
# ==========================================================

library(tidyverse)
library(lubridate)
source("scripts/00_theme.R")

sales <- readRDS("data/processed/sales_clean.rds")
dir.create("visualizations", showWarnings = FALSE)
dir.create("reports/tables", showWarnings = FALSE, recursive = TRUE)

# ==========================================================
# CHART 1: Monthly revenue
# Question: How did revenue change over the year?
# ==========================================================
monthly <- sales %>%
  group_by(month) %>%
  summarise(revenue = sum(revenue),
            invoices = n_distinct(InvoiceNo), .groups = "drop") %>%
  mutate(partial = month == as_date("2011-12-01"))   # data stops on 9 Dec 2011

write_csv(mutate(monthly, revenue = round(revenue)), "reports/tables/monthly_revenue.csv")
print(mutate(monthly, revenue = round(revenue)))

full_months <- filter(monthly, !partial)
dec_2011    <- filter(monthly, partial)
peak        <- slice_max(full_months, revenue, n = 1)

# Fair comparison for the incomplete month: 1-9 December in both years
dec_1_9 <- sales %>%
  filter(month(invoice_date) == 12, day(invoice_date) <= 9) %>%
  group_by(year = year(invoice_date)) %>%
  summarise(revenue = round(sum(revenue)), .groups = "drop")
print(dec_1_9)

# Share of January-November 2011 revenue earned in September-November
jan_nov_2011 <- filter(full_months, month >= as_date("2011-01-01"))
autumn_share <- sum(filter(jan_nov_2011, month(month) >= 9)$revenue) / sum(jan_nov_2011$revenue)
cat("Sep-Nov share of Jan-Nov 2011 revenue:", round(100 * autumn_share, 1), "%\n")

p1 <- ggplot(monthly, aes(x = month, y = revenue)) +
  # solid line for complete months
  geom_line(data = full_months, colour = retail_colours["primary"], linewidth = 1.1) +
  geom_point(data = full_months, colour = retail_colours["primary"], size = 2.5) +
  # hollow point (no connecting line) for the incomplete month, so the chart
  # does not suggest a sales collapse
  geom_point(data = dec_2011, shape = 21, fill = "white",
             colour = retail_colours["primary"], size = 3.2, stroke = 1.2) +
  annotate("text", x = peak$month, y = peak$revenue,
           label = paste0("Peak: ", gbp, round(peak$revenue / 1e6, 2), "M"),
           vjust = -1, fontface = "bold", size = 3.6,
           colour = retail_colours["primary"]) +
  annotate("text", x = dec_2011$month + 12, y = dec_2011$revenue,
           label = paste0("Dec 2011: data stops on 9 Dec.\n",
                          "1-9 Dec revenue: ", gbp, round(dec_1_9$revenue[dec_1_9$year == 2011] / 1000), "k\n",
                          "(", gbp, round(dec_1_9$revenue[dec_1_9$year == 2010] / 1000),
                          "k in 1-9 Dec 2010)"),
           hjust = 1, vjust = 1.6, size = 3.2, colour = "grey30") +
  scale_y_continuous(labels = label_number(prefix = gbp, scale = 1e-6,
                                           suffix = "M", accuracy = 0.1),
                     limits = c(0, 1.7e6), expand = expansion(mult = c(0, 0.02))) +
  scale_x_date(date_breaks = "1 month", date_labels = "%b\n%Y") +
  labs(title = "Revenue rose sharply in autumn and peaked in November 2011",
       subtitle = "Monthly sales revenue, December 2010 to December 2011",
       x = NULL, y = "Revenue (GBP)",
       caption = paste0(source_note, "\nSeptember to November made up ",
                        round(100 * autumn_share), "% of January to November 2011 revenue.")) +
  theme_retail()

ggsave("visualizations/01_monthly_revenue.png", p1, width = 9, height = 5.2, dpi = 200)

# ==========================================================
# CHART 2: When do customers buy?
# Question: Which weekdays and hours bring the most revenue?
# We use AVERAGE revenue per trading day, because some weekdays
# have more trading days in the data than others.
# ==========================================================
trading_days <- sales %>%
  distinct(invoice_date, weekday) %>%
  count(weekday, name = "trading_days")
print(trading_days)

cells <- sales %>%
  group_by(weekday, hour) %>%
  summarise(total = sum(revenue), .groups = "drop")

# Build the full grid so that Saturday appears (as "no data")
grid <- expand_grid(
  weekday = factor(levels(sales$weekday), levels = levels(sales$weekday), ordered = TRUE),
  hour    = 6:20
) %>%
  left_join(cells, by = c("weekday", "hour")) %>%
  left_join(trading_days, by = "weekday") %>%
  mutate(avg_revenue = if_else(is.na(trading_days), NA_real_,
                               replace_na(total, 0) / trading_days))

# Summary numbers used in the chart title and the report
share_10_to_16 <- sum(sales$revenue[sales$hour >= 10 & sales$hour <= 15]) / sum(sales$revenue)
cat("Share of revenue between 10:00 and 15:59:", round(100 * share_10_to_16, 1), "%\n")

weekday_summary <- sales %>%
  group_by(weekday) %>%
  summarise(revenue = round(sum(revenue)), .groups = "drop") %>%
  left_join(trading_days, by = "weekday") %>%
  mutate(avg_per_trading_day = round(revenue / trading_days),
         share_of_revenue_pct = round(100 * revenue / sum(revenue), 1))
write_csv(weekday_summary, "reports/tables/weekday_summary.csv")
print(weekday_summary)

p2 <- ggplot(grid, aes(x = hour, y = fct_rev(weekday), fill = avg_revenue)) +
  geom_tile(colour = "white", linewidth = 0.6) +
  annotate("text", x = 13, y = "Saturday",
           label = "No transactions recorded on Saturdays",
           colour = "grey35", size = 3.4) +
  scale_fill_gradient(low = "#EAF1F8", high = retail_colours["primary"],
                      na.value = "grey90",
                      labels = label_number(prefix = gbp, big.mark = ","),
                      name = "Average revenue\nper trading day") +
  scale_x_continuous(breaks = seq(6, 20, 2), labels = paste0(seq(6, 20, 2), ":00"),
                     expand = c(0, 0)) +
  labs(title = paste0("About ", round(100 * share_10_to_16),
                      "% of revenue arrives between 10am and 4pm"),
       subtitle = "Average sales revenue per trading day, by weekday and hour of the day",
       x = "Hour the order was placed (10:00 means 10:00 to 10:59)", y = NULL,
       caption = source_note) +
  theme_retail() +
  theme(panel.grid = element_blank())

ggsave("visualizations/02_weekday_hour_heatmap.png", p2, width = 9, height = 5, dpi = 200)
cat("\nCharts saved in visualizations/\n")
