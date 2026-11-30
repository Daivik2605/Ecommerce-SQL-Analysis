-- Average Order Value (AOV) on delivered orders, in R$
--
-- CORRECTION (see README > Corrections): the first version joined payments AND items
-- on order_id in one query. An order with 3 items and 2 payment rows became 6 rows,
-- so SUM(payment_value) was overcounted (AOV ~205 instead of ~160).
-- Fix: aggregate each table to ONE ROW PER ORDER first, then combine.
--
-- The old "CPO" (price + freight) was not a cost - it is what the customer pays -
-- and the old "profit" (payment - (price - freight)) had a sign error. Olist publishes
-- no cost data, so profit cannot be calculated from this dataset. Both were removed.
WITH delivered AS (
	SELECT order_id
	FROM olist_orders_dataset
	WHERE order_status = 'delivered'
	  AND order_delivered_customer_date IS NOT NULL
),
paid AS (                       -- one row per order
	SELECT order_id, SUM(payment_value) AS order_paid
	FROM olist_order_payments_dataset
	GROUP BY order_id
),
items AS (                      -- one row per order
	SELECT order_id,
	       COUNT(*)           AS n_items,
	       SUM(price)         AS items_value,
	       SUM(freight_value) AS freight
	FROM olist_order_items_dataset
	GROUP BY order_id
)
SELECT
	COUNT(*)                                       AS orders,
	ROUND(AVG(p.order_paid), 2)                    AS aov_brl,
	ROUND(AVG(i.items_value), 2)                   AS avg_items_value_brl,
	ROUND(AVG(i.freight), 2)                       AS avg_freight_brl,
	ROUND(100.0 * SUM(i.freight) / SUM(i.items_value + i.freight), 1) AS freight_share_pct,
	ROUND(AVG(i.n_items), 2)                       AS avg_items_per_order
FROM delivered d
JOIN paid  p ON p.order_id = d.order_id
JOIN items i ON i.order_id = d.order_id;
