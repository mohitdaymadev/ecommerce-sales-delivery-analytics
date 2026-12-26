# E-commerce Sales and Delivery Performance Analysis

**Business question:** What drives revenue, and how does delivery performance affect customer satisfaction?

**Tools:** SQL (SQLite) · Excel · Power BI

![Executive overview](images/01_executive_overview.png)

> Dashboard images are design previews generated from the project data.

## Key findings
| Area | Finding |
|---|---|
| Growth | Jan-Aug 2018 revenue was about 141% higher than Jan-Aug 2017 |
| Delivery | Late orders average 2.27 stars against 4.29 for on-time orders |
| Reviews | 62.4% of late orders with a review got 1-2 stars, against 9.2% on time |
| Peaks | Late deliveries reached 19.0% in March 2018 |
| Geography | São Paulo brings 38% of revenue; Rio de Janeiro has 12.1% late orders |
| Retention | Only 3.0% of customers ordered more than once |

## Recommendations
1. Review carriers and delivery estimates in Rio de Janeiro and high-delay northeastern states.
2. Plan logistics capacity ahead of demand peaks.
3. Notify customers early when an order is likely to be late.
4. Test a second-purchase offer for first-time buyers.

Findings are associations from historical data, not proof of cause.

![Delivery](images/02_delivery_satisfaction.png)
![Customers](images/03_customers_products.png)

## Data model
![Data model](images/00_data_model.png)

## Repository
- `sql/` data quality checks, data model, analysis (CTEs, window functions)
- `excel/` KPI summary with formulas and charts
- `powerbi/` model tables, DAX measures, theme, build guide
- `images/` diagram and dashboard previews

## Reproduce
1. Download the [Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. In DB Browser for SQLite, import the CSVs (column names in first line) as tables named `orders`, `order_items`, `reviews`, `customers`, `products`, `category`.
3. Run the files in `sql/` in order. Write changes after script 02.
4. Follow `powerbi/BUILD_GUIDE.md`.

## Data credit
Brazilian E-Commerce Public Dataset by Olist, licensed [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). The tables in `powerbi/data/` are adapted from it and shared under the same license.
