-- What is the order cancellation rate on Olist? (result is a PERCENTAGE)
SELECT
	SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END) AS canceled_orders,
	COUNT(*)                                                   AS total_orders,
	ROUND(100.0 * SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END)
	      / COUNT(*), 2)                                       AS cancellation_rate_pct
FROM olist_orders_dataset;
