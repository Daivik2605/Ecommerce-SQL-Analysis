-- Orders and revenue by review score (delivered orders, R$)
-- CORRECTION: 555 orders have more than one review, and joining reviews straight to items
-- counted their revenue twice. Keep only the latest review per order first.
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
	r.review_score,
	COUNT(DISTINCT oi.order_id)                       AS num_orders,
	ROUND(SUM(oi.price + oi.freight_value), 2)        AS revenue_brl,
	ROUND(100.0 * COUNT(DISTINCT oi.order_id)
	      / SUM(COUNT(DISTINCT oi.order_id)) OVER (), 1) AS share_of_orders_pct
FROM olist_order_items_dataset oi
JOIN order_review r          ON r.order_id = oi.order_id
JOIN olist_orders_dataset o  ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY r.review_score
ORDER BY r.review_score;
