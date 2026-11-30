-- Two checks that should run before any revenue or customer analysis on Olist.

-- 1) customer_id is NOT a person. It is new for every order.
--    customer_unique_id is the stable ID for a person.
SELECT
	COUNT(*)                                                        AS orders,
	COUNT(DISTINCT customer_id)                                     AS distinct_customer_ids,
	(SELECT COUNT(DISTINCT customer_unique_id) FROM olist_customers_dataset) AS distinct_people
FROM olist_orders_dataset;

-- 2) Join fan-out: joining payments AND items on order_id multiplies rows
--    (3 items x 2 payments = 6 rows), inflating any SUM over either table.
SELECT
	(SELECT COUNT(*) FROM olist_orders_dataset
	 WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL) AS delivered_orders,
	COUNT(*)                   AS rows_after_payments_x_items_join,
	COUNT(DISTINCT o.order_id) AS distinct_orders_in_join
FROM olist_orders_dataset o
JOIN olist_order_payments_dataset p ON p.order_id = o.order_id
JOIN olist_order_items_dataset    i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL;

-- 3) Orders with more than one review (fan-out risk when joining reviews)
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (SELECT order_id FROM olist_order_reviews_dataset GROUP BY order_id HAVING COUNT(*) > 1) AS multi;
