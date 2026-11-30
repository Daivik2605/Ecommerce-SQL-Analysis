-- Q11b. For repeat buyers, how long until they come back?
-- Techniques: window functions ROW_NUMBER() and LEAD(), interval-to-days conversion, bucketing.
WITH customer_orders AS (
	SELECT
		c.customer_unique_id,
		o.order_purchase_timestamp,
		ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS order_no,
		LEAD(o.order_purchase_timestamp) OVER (PARTITION BY c.customer_unique_id
		                                       ORDER BY o.order_purchase_timestamp)              AS next_order_ts
	FROM olist_orders_dataset o
	JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
),
gaps AS (
	SELECT EXTRACT(EPOCH FROM next_order_ts - order_purchase_timestamp) / 86400.0 AS days_to_second  -- interval -> days
	FROM customer_orders
	WHERE order_no = 1 AND next_order_ts IS NOT NULL
)
SELECT
	CASE
		WHEN days_to_second < 1   THEN '1) same day'
		WHEN days_to_second <= 30 THEN '2) 1-30 days'
		WHEN days_to_second <= 90 THEN '3) 31-90 days'
		WHEN days_to_second <= 180 THEN '4) 91-180 days'
		ELSE                            '5) 180+ days'
	END                                                  AS time_to_second_order,
	COUNT(*)                                             AS customers,
	ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)   AS pct
FROM gaps
GROUP BY time_to_second_order
ORDER BY time_to_second_order;
