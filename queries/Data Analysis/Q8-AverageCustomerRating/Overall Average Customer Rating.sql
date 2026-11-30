-- Overall average review score (one review per order, latest)
WITH order_review AS (
	SELECT order_id, review_score,
	       ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_answer_timestamp DESC) AS rn
	FROM olist_order_reviews_dataset
)
SELECT ROUND(AVG(review_score), 2) AS overall_avg_rating,
       COUNT(*)                    AS orders_reviewed
FROM order_review
WHERE rn = 1;
