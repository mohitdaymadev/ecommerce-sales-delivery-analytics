-- Star schema. Scope: delivered orders purchased Jan 2017 to Aug 2018.
DROP TABLE IF EXISTS dim_customer;
CREATE TABLE dim_customer AS
SELECT ROW_NUMBER() OVER (ORDER BY customer_unique_id) AS customer_key,
       customer_unique_id, MIN(customer_state) AS state
FROM customers GROUP BY customer_unique_id;

DROP TABLE IF EXISTS dim_product;
CREATE TABLE dim_product AS
SELECT ROW_NUMBER() OVER (ORDER BY p.product_id) AS product_key, p.product_id,
       COALESCE(c.product_category_name_english, NULLIF(p.product_category_name,''), 'unknown') AS category
FROM products p LEFT JOIN category c ON c.product_category_name = p.product_category_name;

DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_date AS
WITH RECURSIVE d(date) AS (
  SELECT '2017-01-01' UNION ALL SELECT date(date,'+1 day') FROM d WHERE date < '2018-08-31')
SELECT date, CAST(strftime('%Y',date) AS INTEGER) AS year,
       CAST(strftime('%m',date) AS INTEGER) AS month_number,
       strftime('%Y-%m',date) AS year_month FROM d;

CREATE INDEX IF NOT EXISTS ix_c ON customers(customer_id);
CREATE INDEX IF NOT EXISTS ix_r ON reviews(order_id);
CREATE INDEX IF NOT EXISTS ix_i ON order_items(order_id);
CREATE INDEX IF NOT EXISTS ix_dc ON dim_customer(customer_unique_id);
CREATE INDEX IF NOT EXISTS ix_dp ON dim_product(product_id);

DROP TABLE IF EXISTS fact_orders;
CREATE TABLE fact_orders AS
WITH rv AS (SELECT order_id, AVG(CAST(review_score AS REAL)) AS score FROM reviews GROUP BY order_id),
it AS (SELECT order_id, SUM(CAST(price AS REAL)) AS revenue,
              SUM(CAST(freight_value AS REAL)) AS freight FROM order_items GROUP BY order_id)
SELECT ROW_NUMBER() OVER (ORDER BY o.order_purchase_timestamp, o.order_id) AS order_key,
  o.order_id, dc.customer_key, date(o.order_purchase_timestamp) AS order_date,
  ROUND(it.revenue,2) AS revenue, ROUND(it.freight,2) AS freight, rv.score AS review_score,
  CAST(julianday(date(NULLIF(o.order_delivered_customer_date,'')))
       - julianday(date(o.order_purchase_timestamp)) AS INTEGER) AS delivery_days,
  CASE WHEN o.order_delivered_customer_date = '' THEN NULL
       WHEN date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date) THEN 1
       ELSE 0 END AS is_late
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN dim_customer dc ON dc.customer_unique_id = c.customer_unique_id
JOIN it ON it.order_id = o.order_id
LEFT JOIN rv ON rv.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND date(o.order_purchase_timestamp) BETWEEN '2017-01-01' AND '2018-08-31';

CREATE INDEX IF NOT EXISTS ix_fo ON fact_orders(order_id);

DROP TABLE IF EXISTS fact_items;
CREATE TABLE fact_items AS
SELECT f.order_key, dp.product_key, CAST(i.price AS REAL) AS price,
       CAST(i.freight_value AS REAL) AS freight
FROM order_items i
JOIN fact_orders f ON f.order_id = i.order_id
JOIN dim_product dp ON dp.product_id = i.product_id;
