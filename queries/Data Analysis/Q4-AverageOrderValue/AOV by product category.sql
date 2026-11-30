-- Order value by product category (delivered orders, R$)
-- Payments are recorded per ORDER, not per item, so they can't be split across categories.
-- Instead we use item-level money (price + freight), which IS per item: no fan-out.
-- category_order_value = what an order spends on this category, on average.
SELECT
	p.product_category_name_english                    AS category,
	COUNT(DISTINCT oi.order_id)                        AS orders,
	ROUND(SUM(oi.price + oi.freight_value)
	      / COUNT(DISTINCT oi.order_id), 2)            AS category_order_value_brl,
	ROUND(AVG(oi.price), 2)                            AS avg_item_price_brl,
	ROUND(SUM(oi.price + oi.freight_value), 2)         AS revenue_brl
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p ON oi.product_id = p.product_id
JOIN olist_orders_dataset   o ON oi.order_id   = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY p.product_category_name_english
HAVING COUNT(DISTINCT oi.order_id) >= 100      -- ignore tiny categories
ORDER BY category_order_value_brl DESC;
