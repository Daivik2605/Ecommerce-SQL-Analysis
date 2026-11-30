-- Top 10 categories by average ITEM price (not order value), delivered orders, R$
SELECT
	p.product_category_name_english AS category,
	COUNT(*)                        AS units_sold,
	ROUND(AVG(oi.price), 2)         AS avg_item_price_brl
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p ON oi.product_id = p.product_id
JOIN olist_orders_dataset   o ON oi.order_id   = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name_english
HAVING COUNT(*) >= 50
ORDER BY avg_item_price_brl DESC
LIMIT 10;
