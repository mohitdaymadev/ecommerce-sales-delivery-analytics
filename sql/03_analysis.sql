-- name: kpi
SELECT COUNT(*) AS orders, COUNT(DISTINCT customer_key) AS customers,
  ROUND(SUM(revenue),0) AS revenue, ROUND(AVG(revenue),2) AS avg_order_value,
  ROUND(AVG(review_score),2) AS avg_review, ROUND(100.0*AVG(is_late),1) AS late_pct,
  ROUND(AVG(delivery_days),1) AS avg_delivery_days
FROM fact_orders;

-- name: monthly
WITH m AS (SELECT substr(order_date,1,7) AS month, COUNT(*) AS orders,
  ROUND(SUM(revenue),2) AS revenue, ROUND(100.0*AVG(is_late),1) AS late_pct,
  ROUND(AVG(review_score),2) AS avg_review FROM fact_orders GROUP BY 1)
SELECT *, ROUND(100.0*(revenue/LAG(revenue) OVER (ORDER BY month)-1),1) AS mom_growth_pct FROM m;

-- name: category
WITH c AS (SELECT p.category, ROUND(SUM(i.price),2) AS revenue, COUNT(*) AS items
  FROM fact_items i JOIN dim_product p USING (product_key) GROUP BY p.category)
SELECT category, revenue, items,
  ROUND(100.0*SUM(revenue) OVER (ORDER BY revenue DESC)/SUM(revenue) OVER (),1) AS cumulative_pct
FROM c ORDER BY revenue DESC;

-- name: state
SELECT c.state, COUNT(*) AS orders, ROUND(SUM(f.revenue),2) AS revenue,
  ROUND(AVG(f.delivery_days),1) AS avg_delivery_days,
  ROUND(100.0*AVG(f.is_late),1) AS late_pct, ROUND(AVG(f.review_score),2) AS avg_review
FROM fact_orders f JOIN dim_customer c USING (customer_key)
GROUP BY c.state ORDER BY revenue DESC;

-- name: delivery
SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS delivery_status,
  COUNT(*) AS orders, ROUND(AVG(review_score),2) AS avg_review,
  ROUND(100.0*AVG(CASE WHEN review_score <= 2 THEN 1.0 WHEN review_score IS NOT NULL THEN 0 END),1) AS low_review_pct
FROM fact_orders WHERE is_late IS NOT NULL GROUP BY 1;

-- name: customers
WITH c AS (SELECT customer_key, COUNT(*) AS n, SUM(revenue) AS spend FROM fact_orders GROUP BY 1)
SELECT CASE WHEN n = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
  COUNT(*) AS customers, ROUND(SUM(spend),2) AS revenue, ROUND(AVG(spend),2) AS avg_spend
FROM c GROUP BY 1;
