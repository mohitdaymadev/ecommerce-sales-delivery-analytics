-- Row counts and duplicate keys
SELECT COUNT(*) AS orders, COUNT(DISTINCT order_id) AS unique_orders FROM orders;
-- Order status mix
SELECT order_status, COUNT(*) AS orders FROM orders GROUP BY order_status ORDER BY orders DESC;
-- Delivered orders missing a delivery date
SELECT COUNT(*) AS missing_delivery_date FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date = '';
-- Orders with more than one review
SELECT COUNT(*) AS multi_review_orders FROM
 (SELECT order_id FROM reviews GROUP BY order_id HAVING COUNT(*) > 1);
