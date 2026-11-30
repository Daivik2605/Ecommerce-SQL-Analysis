-- Monthly item revenue (price only, excludes freight), delivered orders, R$
-- Note: Sep-Dec 2016 and Sep-Oct 2018 are partial / very thin months.
SELECT
	TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS month,
	ROUND(SUM(oi.price), 2)                       AS item_revenue_brl
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;
