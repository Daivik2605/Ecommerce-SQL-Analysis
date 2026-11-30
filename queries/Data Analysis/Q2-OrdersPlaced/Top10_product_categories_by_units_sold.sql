-- Top 10 PRODUCT CATEGORIES by units sold (delivered orders)
-- Note: each row in order_items is one unit, so COUNT(*) = units sold.
-- COUNT(DISTINCT order_id) = number of orders containing the category.
-- Values are in Brazilian reais (R$).
SELECT
	p.product_category_name_english AS category,
	COUNT(*)                        AS units_sold,
	COUNT(DISTINCT oi.order_id)     AS orders,
	ROUND(SUM(oi.price), 2)         AS item_revenue_brl
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p ON oi.product_id = p.product_id
JOIN olist_orders_dataset   o ON oi.order_id   = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name_english
ORDER BY units_sold DESC
LIMIT 10;
