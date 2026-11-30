-- Q16. Where does shipping eat the biggest share of the order? (pricing / logistics question)
-- Techniques: CTE that aggregates items per order first, then compares each state to the
-- national figure with a scalar subquery.
WITH order_level AS (
	SELECT
		oi.order_id,
		SUM(oi.price)         AS items_value,
		SUM(oi.freight_value) AS freight
	FROM olist_order_items_dataset oi
	GROUP BY oi.order_id
),
by_state AS (
	SELECT
		c.customer_state,
		COUNT(*)                                     AS orders,
		AVG(ol.freight)                              AS avg_freight,
		SUM(ol.freight) / SUM(ol.items_value + ol.freight) AS freight_share
	FROM order_level ol
	JOIN olist_orders_dataset o    ON o.order_id    = ol.order_id
	JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
	GROUP BY c.customer_state
)
SELECT
	customer_state,
	orders,
	ROUND(avg_freight, 2)              AS avg_freight_brl,
	ROUND(100.0 * freight_share, 1)    AS freight_share_pct,
	ROUND(100.0 * (freight_share - (SELECT SUM(freight) / SUM(items_value + freight) FROM order_level)), 1)
	                                   AS vs_national_pts
FROM by_state
ORDER BY freight_share_pct DESC;
