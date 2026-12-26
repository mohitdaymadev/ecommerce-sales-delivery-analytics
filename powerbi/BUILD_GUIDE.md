# Build the Power BI report

## Load
1. Get data > Text/CSV: load all five files in `data/`.
2. View > Themes > Browse: choose `theme.json`.
3. Set `dim_date[date]` and `fact_orders[order_date]` to Date, then mark `dim_date` as the date table.

## Relationships (one to many, single direction)
- dim_date[date] → fact_orders[order_date]
- dim_customer[customer_key] → fact_orders[customer_key]
- fact_orders[order_key] → fact_items[order_key]
- dim_product[product_key] → fact_items[product_key]

## Measures
Create each entry in `measures.dax` with New measure (Delivery Status uses New column). Format % measures as percentages.

## Pages (match the previews in `images/`)
| Page | Cards | Visuals |
|---|---|---|
| Executive Overview | Revenue, Orders, Avg Order Value, Customers | Column: Revenue by year_month. Bar: Item Revenue by category (Top 8). Bar: Revenue by state (Top 8) |
| Delivery and Satisfaction | Late %, Avg Delivery Days, Avg Review | Line: Late % by year_month. Line: Avg Review by year_month. Bar: Low Review % by Delivery Status. Bar: Late % by state (filter Orders >= 500) |
| Customers and Products | Repeat Rate, Repeat Customers | Line and column: Item Revenue by category. Table: state, Orders, Revenue, Avg Review |

Add slicers for year and state. Save as `ecommerce_dashboard.pbix`.
