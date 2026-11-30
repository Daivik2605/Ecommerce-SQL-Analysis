-- How many customers have made repeat purchases, and what share of revenue do they drive?
--
-- CORRECTION: the first version grouped by customer_id. In Olist, customer_id is NEW for
-- every order - the ID that identifies a person is customer_unique_id. Every customer_id
-- therefore had exactly one order, and HAVING COUNT(o.order_id) > 1 was counting ITEM
-- rows - the old "9,635 repeat customers" was really 9,635 orders with 2+ items.
-- Fix: GROUP BY customer_unique_id and count DISTINCT orders. Money comes from payments
-- aggregated per order first, so there's no items/payments fan-out.
WITH order_value AS (
	SELECT o.order_id, c.customer_unique_id, SUM(p.payment_value) AS paid
	FROM olist_orders_dataset o
	JOIN olist_customers_dataset c      ON c.customer_id = o.customer_id
	JOIN olist_order_payments_dataset p ON p.order_id    = o.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY o.order_id, c.customer_unique_id
),
per_customer AS (
	SELECT customer_unique_id,
	       COUNT(*)  AS num_orders,
	       SUM(paid) AS total_spent
	FROM order_value
	GROUP BY customer_unique_id
)
SELECT
	COUNT(*)                                             AS customers,
	SUM(CASE WHEN num_orders > 1 THEN 1 ELSE 0 END)      AS repeat_customers,
	ROUND(100.0 * SUM(CASE WHEN num_orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_rate_pct,
	ROUND(SUM(CASE WHEN num_orders > 1 THEN total_spent END), 2) AS repeat_revenue_brl,
	ROUND(100.0 * SUM(CASE WHEN num_orders > 1 THEN total_spent END) / SUM(total_spent), 2) AS repeat_revenue_share_pct
FROM per_customer;

-- How many orders do people place? (distribution)
WITH per_customer AS (
	SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS num_orders
	FROM olist_orders_dataset o
	JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
	GROUP BY c.customer_unique_id
)
SELECT num_orders, COUNT(*) AS customers
FROM per_customer
GROUP BY num_orders
ORDER BY num_orders;
