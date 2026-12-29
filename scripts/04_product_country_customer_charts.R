# ==========================================================
# CodeAlpha Task 3 - Data Visualization: Online Retail
# Script 04: Chart 3 (top products), Chart 4 (countries),
#            Chart 5 (customer concentration)
# Input : data/processed/sales_clean.rds
# ==========================================================

library(tidyverse)
source("scripts/00_theme.R")

sales <- readRDS("data/processed/sales_clean.rds")
dir.create("visualizations", showWarnings = FALSE)
dir.create("reports/tables", showWarnings = FALSE, recursive = TRUE)
total_revenue <- sum(sales$revenue)

# ==========================================================
# CHART 3: Which products bring in the most revenue?
# ==========================================================
# Some product codes have more than one description over time (217 of them).
# We use the most frequent description for each code.
product_names <- sales %>%
  count(StockCode, Description) %>%
  group_by(StockCode) %>%
  slice_max(n, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  select(StockCode, product = Description)

products <- sales %>%
  group_by(StockCode) %>%
  summarise(revenue = sum(revenue), units = sum(Quantity), .groups = "drop") %>%
  left_join(product_names, by = "StockCode") %>%
  arrange(desc(revenue)) %>%
  mutate(share_pct = 100 * revenue / total_revenue)

top10_share     <- sum(head(products$share_pct, 10))
top20pct_share  <- sum(head(products$share_pct, ceiling(0.2 * nrow(products))))
cat("Products:", nrow(products), "\n")
cat("Top 10 products share of revenue:", round(top10_share, 1), "%\n")
cat("Top 20% of products share of revenue:", round(top20pct_share, 1), "%\n")
write_csv(mutate(head(products, 20), revenue = round(revenue), share_pct = round(share_pct, 2)),
          "reports/tables/top_products.csv")
print(head(mutate(products, revenue = round(revenue), share_pct = round(share_pct, 2)), 10))

# Tidy product names for the chart: "WHITE HANGING HEART" -> "White Hanging Heart"
top10 <- head(products, 10) %>%
  mutate(label = str_to_title(product) %>% str_replace_all("'S", "'s") %>% str_wrap(30))

p3 <- ggplot(top10, aes(x = revenue, y = fct_reorder(label, revenue))) +
  geom_col(fill = retail_colours["primary"], width = 0.7) +
  geom_text(aes(label = paste0(gbp, round(revenue / 1000), "k")),
            hjust = -0.15, size = 3.6, colour = "grey20") +
  scale_x_continuous(labels = label_number(prefix = gbp, scale = 1e-3, suffix = "k"),
                     breaks = seq(0, 150000, 50000),
                     expand = expansion(mult = c(0, 0.15))) +
  labs(title = paste0("No single product dominates: the top 10 earn only ",
                      round(top10_share), "% of revenue"),
       subtitle = paste0("Ten best-selling products by revenue, out of ",
                         format(nrow(products), big.mark = ","), " products"),
       x = "Revenue (GBP)", y = NULL,
       caption = paste0(source_note, "\nThe top 20% of products together earn ",
                        round(top20pct_share), "% of revenue.")) +
  theme_retail() +
  theme(panel.grid.major.y = element_blank())

ggsave("visualizations/03_top_products.png", p3, width = 9, height = 5.8, dpi = 200)

# ==========================================================
# CHART 4: Which countries matter outside the UK?
# ==========================================================
countries <- sales %>%
  group_by(Country) %>%
  summarise(revenue = sum(revenue),
            customers = n_distinct(CustomerID, na.rm = TRUE),   # customers with an ID
            .groups = "drop") %>%
  arrange(desc(revenue)) %>%
  mutate(share_pct = 100 * revenue / total_revenue)

uk       <- filter(countries, Country == "United Kingdom")
non_uk   <- filter(countries, Country != "United Kingdom")
top_non_uk <- head(non_uk, 10)
cat("\nUK share of revenue:", round(uk$share_pct, 1), "% | non-UK:",
    round(100 - uk$share_pct, 1), "% across", nrow(non_uk), "countries\n")
write_csv(mutate(countries, revenue = round(revenue), share_pct = round(share_pct, 2)),
          "reports/tables/country_revenue.csv")
print(mutate(top_non_uk, revenue = round(revenue), share_pct = round(share_pct, 1)))

p4 <- ggplot(top_non_uk, aes(x = revenue, y = fct_reorder(Country, revenue))) +
  geom_col(fill = retail_colours["primary"], width = 0.7) +
  geom_text(aes(label = paste0(gbp, round(revenue / 1000), "k  |  ",
                               customers, if_else(customers == 1, " customer", " customers"))),
            hjust = -0.05, size = 3.5, colour = "grey20") +
  scale_x_continuous(labels = label_number(prefix = gbp, scale = 1e-3, suffix = "k"),
                     expand = expansion(mult = c(0, 0.4))) +
  labs(title = "Outside the UK, the Netherlands, Ireland, Germany and France lead",
       subtitle = paste0("Top 10 countries excluding the UK. The UK alone brings in ",
                         round(uk$share_pct), "% of revenue (", gbp,
                         round(uk$revenue / 1e6, 2), "M)."),
       x = "Revenue (GBP)", y = NULL,
       caption = paste0(source_note, "\nCustomer counts include only customers with an ID, ",
                        "so they understate the true number.")) +
  theme_retail() +
  theme(panel.grid.major.y = element_blank())

ggsave("visualizations/04_revenue_by_country_excl_uk.png", p4, width = 9, height = 5.6, dpi = 200)

# ==========================================================
# CHART 5: How concentrated is customer value?
# Only rows with a CustomerID can be used here.
# ==========================================================
customers <- sales %>%
  filter(has_customer_id) %>%
  group_by(CustomerID) %>%
  summarise(revenue = sum(revenue), invoices = n_distinct(InvoiceNo), .groups = "drop") %>%
  arrange(desc(revenue)) %>%
  mutate(customer_pct = 100 * row_number() / n(),
         cum_revenue_pct = 100 * cumsum(revenue) / sum(revenue))

n_cust <- nrow(customers)
identified_share <- sum(customers$revenue) / total_revenue
share_at <- function(p) {
  100 * sum(head(customers$revenue, ceiling(p * n_cust))) / sum(customers$revenue)
}
marks <- tibble(customer_pct = c(10, 20),
                cum_revenue_pct = c(share_at(0.10), share_at(0.20)))
cat("\nCustomers with an ID:", n_cust, "| share of all revenue:", round(100 * identified_share, 1), "%\n")
cat("Top 1% share:", round(share_at(0.01), 1), "| top 10%:", round(share_at(0.10), 1),
    "| top 20%:", round(share_at(0.20), 1), "| top 50%:", round(share_at(0.50), 1), "\n")
cat("Median customer revenue:", round(median(customers$revenue)),
    "| mean:", round(mean(customers$revenue)), "\n")
cat("Customers with only one invoice:", sum(customers$invoices == 1),
    "(", round(100 * mean(customers$invoices == 1), 1), "%)\n")
write_csv(tibble(top_pct_of_customers = c(1, 5, 10, 20, 50),
                 share_of_identified_revenue_pct = round(map_dbl(c(.01, .05, .10, .20, .50), share_at), 1)),
          "reports/tables/customer_concentration.csv")

p5 <- ggplot(customers, aes(x = customer_pct, y = cum_revenue_pct)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = retail_colours["grey"]) +
  geom_area(fill = retail_colours["light"], alpha = 0.7) +
  geom_line(colour = retail_colours["primary"], linewidth = 1.2) +
  geom_point(data = marks, colour = retail_colours["accent"], size = 3.5) +
  geom_text(data = marks,
            aes(label = paste0("Top ", customer_pct, "% of customers: ",
                               round(cum_revenue_pct), "% of revenue")),
            hjust = -0.08, vjust = 1.6, size = 3.6, colour = retail_colours["accent"],
            fontface = "bold") +
  annotate("text", x = 62, y = 52, label = "If every customer spent the same",
           colour = retail_colours["grey"], size = 3.4, angle = 33) +
  scale_x_continuous(labels = label_number(suffix = "%"), limits = c(0, 100),
                     expand = expansion(mult = c(0.01, 0.05))) +
  scale_y_continuous(labels = label_number(suffix = "%"), limits = c(0, 101),
                     expand = expansion(mult = c(0, 0.02))) +
  labs(title = paste0("A small group of customers drives most revenue: the top 20% bring in ",
                      round(share_at(0.20)), "%"),
       subtitle = "Cumulative share of revenue, customers ranked from highest to lowest spender",
       x = "Share of customers (ranked by spending)", y = "Cumulative share of revenue",
       caption = paste0(source_note, "\nBased on the ", format(n_cust, big.mark = ","),
                        " customers with an ID, who account for ",
                        round(100 * identified_share), "% of all revenue.")) +
  theme_retail()

ggsave("visualizations/05_customer_concentration.png", p5, width = 9, height = 5.6, dpi = 200)
cat("\nCharts saved in visualizations/\n")
