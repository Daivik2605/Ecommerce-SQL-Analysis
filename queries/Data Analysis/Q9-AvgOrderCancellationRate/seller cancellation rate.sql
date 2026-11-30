-- Seller cancellation rate (%), sellers with at least 20 orders
-- CORRECTION: the first version counted item rows (COUNT(o.order_id) after joining items),
-- so a canceled 3-item order counted 3 times. Count DISTINCT orders instead.
-- The minimum-volume filter stops 1-order sellers showing a misleading 100%.
SELECT
	oi.seller_id,
	COUNT(DISTINCT CASE WHEN o.order_status = 'canceled' THEN o.order_id END) AS canceled_orders,
	COUNT(DISTINCT o.order_id)                                                AS total_orders,
	ROUND(100.0 * COUNT(DISTINCT CASE WHEN o.order_status = 'canceled' THEN o.order_id END)
	      / COUNT(DISTINCT o.order_id), 2)                                    AS cancellation_rate_pct
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT o.order_id) >= 20
ORDER BY cancellation_rate_pct DESC, total_orders DESC
LIMIT 20;
