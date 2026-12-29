# Turning One Year of Online Retail Transactions into Business Insight: A Data Visualization Project in R

**Author:** Andrianaivosolo Toavina Dylan STevy
**Tools:** R (tidyverse, ggplot2, readxl, scales)


---

## 1. Summary

This project turns about 540,000 transaction lines from a UK online gift retailer into seven charts. Each chart answers one business question. After cleaning, the data covers **£9.96 million of sales** from 19,770 orders, 4,333 identified customers, 3,899 products and 38 countries, between 1 December 2010 and 9 December 2011.

The main messages are:

1. **Revenue is strongly seasonal.** Monthly revenue stayed between £0.5M and £0.8M until August 2011, then rose to a peak of **£1.45M in November**. September to November made up 41% of January to November 2011 revenue.
2. **Customers buy during working hours.** About **75%** of revenue arrives between 10:00 and 15:59. Thursday and Tuesday are the strongest days. Sunday is the quietest, and no Saturday transactions are recorded.
3. **No single product dominates.** The top 10 products earn only 8.1% of revenue, but the top 20% of products earn 78%.
4. **The UK is 85% of revenue.** Outside the UK, the Netherlands, Ireland, Germany and France lead, but the Netherlands and Ireland depend on very few customers (9 and 3 identified customers).
5. **A small group of customers drives revenue.** The top 10% of customers bring in 60% of revenue, and the top 20% bring in 74%.
6. **Returns are a small cost.** They are 2.3% of sales, and the April spike (6.5%) comes mainly from one return invoice.
7. **Order size is uneven.** The typical order is £302, but the 8.8% of orders worth £1,000 or more bring in 45% of revenue.

The data has no cost or profit information, so every conclusion is about revenue, not profit.

---

## 2. Dataset

**Source:** Chen, D. (2015). *Online Retail* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33
**Link:** https://archive.ics.uci.edu/dataset/352/online+retail
**Licence:** Creative Commons Attribution 4.0 (CC BY 4.0).
**Content:** all transactions between 1 December 2010 and 9 December 2011 for a UK-based online retailer that sells gifts. Many customers are wholesalers.

| Variable | Meaning |
|---|---|
| `InvoiceNo` | Invoice number. A leading "C" means a cancellation (return). |
| `StockCode` | Product code |
| `Description` | Product name |
| `Quantity` | Number of units |
| `InvoiceDate` | Date and time of the invoice |
| `UnitPrice` | Price per unit in pounds sterling |
| `CustomerID` | Customer number |
| `Country` | Customer country |

The raw file has 541,909 rows and 8 columns. The UCI page says there are no missing values, but the file has **135,080 missing customer IDs and 1,454 missing descriptions**. The analysis follows the file, not the page.

---

## 3. Data preparation

Revenue is `Quantity x UnitPrice`. The raw file was never changed. Each cleaning step is recorded in `data/processed/cleaning_log.csv`.

| Step | Rows removed | Rows left |
|---|---|---|
| Raw data | | 541,909 |
| Remove exact duplicate rows | 5,268 | 536,641 |
| Sales: remove zero or negative quantity or price | 2,512 | 524,878 |
| Sales: remove non-product lines (postage, bank charges, fees, manual entries) | 2,374 | 522,504 |
| Sales: remove 3 orders cancelled within minutes | 3 | 522,501 |

Cancellations (invoices starting with "C") were moved to a separate returns table: 8,666 product return lines worth £230,248.

**Judgement calls**

- **Duplicates.** Identical rows were removed (5,268). Some could be genuine repeated lines, but several invoices contain dozens of identical rows, which suggests entry duplicates.
- **Three orders cancelled within minutes** were removed together with their cancellations: invoice 541431 (74,215 jars), invoice 581483 (80,995 paper birdies) and invoice 556444 (60 picnic baskets at £649.50). Together they would have added about £284,600 of revenue that never happened.
- **Rows without a customer ID (25% of sales rows, 15% of revenue) were kept** for every chart except the customer chart, because they hold real sales.
- **Non-product lines were excluded** (postage, fees, discounts, gift vouchers). Product revenue therefore excludes these items.
- **Country names** EIRE, RSA and USA were relabelled Ireland, South Africa and United States.
- **December 2011 is incomplete** (data stops on 9 December). It is marked on every chart where it appears.

---

## 4. Visualizations and what they show

### Chart 1. Monthly revenue

![Monthly revenue](../visualizations/01_monthly_revenue.png)

**Question:** how did revenue change over the year?
**Chart type:** a line chart, because it shows change over time. The axis starts at zero.
**Finding:** revenue was between £508k (February) and £775k (December 2010) per month until August 2011, then rose to £1.03M in September, £1.10M in October and **£1.45M in November**. For the incomplete December 2011, revenue for 1 to 9 December was £446k, compared with £408k for the same dates in 2010 (about 9% higher). The chart shows December 2011 as a hollow point with no connecting line, so it does not suggest a collapse.
**Meaning:** stock, staff and cash flow need to be planned for an autumn peak. With only one year of data, we cannot tell how much of the rise is seasonality and how much is growth.

### Chart 2. When customers buy

![Weekday and hour heatmap](../visualizations/02_weekday_hour_heatmap.png)

**Question:** which days and hours bring the most revenue?
**Chart type:** a heatmap, because two time dimensions (weekday and hour) are compared at once. It shows average revenue per trading day, because weekdays have different numbers of trading days in the data (47 Mondays against 53 Thursdays).
**Finding:** **75.4% of revenue arrives between 10:00 and 15:59.** Average revenue per trading day was £40,218 on Thursday, £38,610 on Tuesday, £35,803 on Monday, £33,627 on Wednesday, £31,192 on Friday and £15,966 on Sunday. No Saturday transactions are recorded, and the reason is unknown.
**Meaning:** order picking, customer support and promotional emails should be timed for late morning and early afternoon on weekdays.

### Chart 3. Top products

![Top products](../visualizations/03_top_products.png)

**Question:** which products bring in the most revenue?
**Chart type:** a sorted horizontal bar chart, because product names are long and ranking matters.
**Finding:** the Regency Cakestand 3 Tier leads with £174k (1.7% of revenue), followed by the White Hanging Heart T-Light Holder (£104k) and Party Bunting (£99k). **The top 10 products earn only 8.1% of revenue, but the top 20% of products earn 78.2%.**
**Meaning:** revenue comes from a broad range, and a long tail of products contributes little. Cost data would be needed before deciding to drop any product. For 217 product codes, the product name changed over time; the most frequent name is shown.

### Chart 4. Revenue by country (excluding the UK)

![Revenue by country](../visualizations/04_revenue_by_country_excl_uk.png)

**Question:** which countries matter outside the UK?
**Chart type:** a sorted bar chart, labelled with revenue and the number of identified customers.
**Finding:** the UK accounts for 84.7% of revenue (£8.44M). The other 37 countries bring £1.52M (15.3%), and five of them make up 71% of it: the **Netherlands (£284k), Ireland (£271k), Germany (£205k), France (£184k) and Australia (£138k)**. The Netherlands earns its revenue from 9 identified customers, Ireland from 3, and Australia from 9, while Germany has 94 and France 87.
**Meaning:** export revenue from the Netherlands, Ireland and Australia depends on a few accounts, while Germany and France are broader markets. Customer counts only include customers with an ID, so true counts are somewhat higher.

### Chart 5. Customer concentration

![Customer concentration](../visualizations/05_customer_concentration.png)

**Question:** how concentrated is customer value?
**Chart type:** a cumulative curve (also called a Pareto or Lorenz curve) with a "same spending" reference line.
**Finding:** among the 4,333 customers with an ID (84.8% of all revenue), the top 1% (44 customers) bring in 30.5% of revenue, the top 10% bring in 60.2%, the top 20% bring in 73.8%, and the bottom half brings in only 8.1%. The median customer spent £661 and the mean was £1,951. 1,505 customers (34.7%) placed only one order.
**Meaning:** keeping the largest accounts matters most. The group of one-order customers is a possible target for repeat-purchase offers, but some of them may simply be recent customers, since the data covers only 12 months.

### Chart 6. Monthly return rate

![Monthly return rate](../visualizations/06_monthly_return_rate.png)

**Question:** how much of sales comes back as returns?
**Chart type:** a bar chart of the return rate (returned value divided by sales revenue) by month, with the unusual month highlighted.
**Finding:** returns are **2.31%** of sales overall (£230,248 on 3,420 return invoices). The median return invoice is only £15. **April 2011 shows 6.5%, but one return invoice (C550456, £22,998) makes up 69% of April's returns; without it, April would be about 2.0%.** August (3.2%) and October (3.8%) stay above average even after removing their largest returns.
**Meaning:** returns are a small, steady cost apart from occasional large single returns. Monitoring should look at individual large return invoices, not only monthly rates. A return can relate to a purchase from an earlier month, so a monthly rate is an approximation. For this reason no product-level return rates are shown.

### Chart 7. Order value distribution

![Order value distribution](../visualizations/07_order_value_distribution.png)

**Question:** how big is a typical order?
**Chart type:** a histogram on a logarithmic horizontal axis, because order values range from under £1 to over £50,000.
**Finding:** across 19,770 orders, the median is **£302** and the mean is £504 (pulled up by large orders). 90% of orders are below £915. **The 1,739 orders worth £1,000 or more (8.8% of orders) bring in 45.1% of revenue.**
**Meaning:** the business relies on many mid-sized orders and a smaller group of large orders, probably wholesale buyers. Terms such as shipping, minimum order and discounts could be tested separately for these two groups.

---

## 5. Recommendations

These are suggestions based on the patterns above. They are not proven causal results, and none of them can be checked for profitability because the data has no costs.

1. **Plan for the autumn peak.** Build stock, staffing and cash reserves ahead of September, because September to November brought in 41% of January to November 2011 revenue. Confirm with a second year of data.
2. **Match operations to weekday working hours.** Schedule customer support, picking and email campaigns between 10:00 and 16:00, with extra capacity on Tuesdays and Thursdays.
3. **Protect and grow the largest accounts.** Assign account management to the top 10% of customers, who bring in about 60% of identified revenue. Test a repeat-purchase offer for the 1,505 one-order customers.
4. **Reduce reliance on a few export accounts.** The Netherlands, Ireland and Australia rest on 3 to 9 identified customers each. Germany and France show that a wider customer base is possible.
5. **Review the long tail of products, with cost data.** The top 20% of products earn 78% of revenue. Before removing products, check their margins and whether they support the bestsellers.
6. **Track large single returns.** Review return invoices above a set value (two invoices over £5,000 exist in this year) instead of reacting to the monthly return rate.
7. **Treat large orders as a separate segment.** Orders of £1,000 or more bring in 45% of revenue from under 9% of orders.

---

## 6. Design principles applied

- One question and one message for each chart, stated in the title.
- Chart types chosen for the data: lines for time, bars for ranking, a heatmap for two time dimensions, a cumulative curve for concentration, a histogram for distributions.
- Bar and line charts start at zero, so sizes are not exaggerated.
- Incomplete data (December 2011) and missing days (Saturday) are shown, not hidden. A first draft of chart 1 had a line suggesting a sales collapse, and it was removed.
- A single colour palette and theme (`scripts/00_theme.R`), direct labels, and a source and caveat in each caption.

---

## 7. Limitations

- **No cost or profit data.** All conclusions concern revenue.
- **No product category.** Product analysis is at item level.
- **One year only** (and December 2011 is incomplete), so seasonality and growth cannot be separated.
- **85% UK.** Country comparisons outside the UK use small customer counts.
- **25% of sales rows have no customer ID**, which are excluded from the customer chart. The customer chart covers 84.8% of revenue.
- **Returns** are linked only by timing, not to the original purchase.
- **Saturday** has no transactions, and the reason is unknown.
- **Cleaning decisions** (duplicates, three cancelled orders, excluded non-product lines) affect the totals and are documented above.

---

## 8. Conclusion

The data shows a seasonal, weekday-driven wholesale-style business: revenue peaks in autumn, buying is concentrated in working hours, a minority of customers and large orders carry most of the revenue, and returns are small. The next step would be to add cost data and a second year of transactions, so that profit, true seasonality and customer retention could be analysed.

---

## 9. Reproducibility and references

All code is in `scripts/`. Running `scripts/00_run_all.R` in R (version 4.3.3 was used) rebuilds all cleaned data, charts and result tables from the raw file. Packages: tidyverse and readxl.

**Data:** Chen, D. (2015). *Online Retail* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33 (CC BY 4.0).
