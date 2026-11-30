-- Revenue overview (R$). Three different "revenue" numbers exist - be explicit which one:
--   1) item value only (price), all order statuses
--   2) item value + freight, delivered orders
--   3) amount actually paid (payments), delivered orders  <- headline figure in README
SELECT 'items_price_all_statuses' AS measure, ROUND(SUM(price), 2) AS brl
FROM olist_order_items_dataset
UNION ALL
SELECT 'items_price_plus_freight_delivered', ROUND(SUM(oi.price + oi.freight_value), 2)
FROM olist_order_items_dataset oi JOIN olist_orders_dataset o ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
UNION ALL
SELECT 'payments_delivered', ROUND(SUM(p.payment_value), 2)
FROM olist_order_payments_dataset p JOIN olist_orders_dataset o ON o.order_id = p.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL;
