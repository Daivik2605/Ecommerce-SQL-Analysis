-- Q13b. Which customer states wait longest and get the most late orders?
-- Techniques: CTE, aggregation, scalar subquery for the national benchmark, RANK() window function.
WITH deliveries AS (
	SELECT
		c.customer_state,
		EXTRACT(EPOCH FROM o.order_delivered_customer_date - o.order_purchase_timestamp) / 86400.0 AS delivery_days,
		CASE WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date
		     THEN 1 ELSE 0 END                                                             AS is_late
	FROM olist_orders_dataset o
	JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
	  AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
	customer_state,
	COUNT(*)                                     AS orders,
	ROUND(AVG(delivery_days)::numeric, 1)        AS avg_delivery_days,
	ROUND((AVG(delivery_days) - (SELECT AVG(delivery_days) FROM deliveries))::numeric, 1) AS vs_national_avg_days,
	ROUND(100.0 * AVG(is_late), 1)               AS late_rate_pct,
	RANK() OVER (ORDER BY AVG(is_late) DESC)     AS late_rank
FROM deliveries
GROUP BY customer_state
HAVING COUNT(*) >= 100
ORDER BY late_rate_pct DESC;
