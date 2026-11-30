-- Average customer rating per product, and how it relates to sales
-- One review per order (latest) to avoid double counting. Products with >= 20 orders only.
WITH order_review AS (
	SELECT order_id, review_score
	FROM (
		SELECT order_id, review_score,
		       ROW_NUMBER() OVER (PARTITION BY order_id
		                          ORDER BY review_answer_timestamp DESC) AS rn
		FROM olist_order_reviews_dataset
	) AS ranked_reviews
	WHERE rn = 1
)
SELECT
	oi.product_id,
	p.product_category_name_english            AS category,
	ROUND(AVG(r.review_score), 2)              AS avg_rating,
	COUNT(DISTINCT oi.order_id)                AS num_orders,
	ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue_brl
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p ON oi.product_id = p.product_id
JOIN order_review r           ON oi.order_id  = r.order_id
JOIN olist_orders_dataset o   ON oi.order_id  = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.product_id, p.product_category_name_english
HAVING COUNT(DISTINCT oi.order_id) >= 20
ORDER BY avg_rating DESC, num_orders DESC;
