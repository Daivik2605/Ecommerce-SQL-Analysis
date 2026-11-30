-- Q13. How often are orders late, and how much does lateness hurt the review score?
-- Techniques: CTEs, date subtraction / EXTRACT(EPOCH), CASE buckets, ROW_NUMBER() to de-duplicate reviews.
WITH order_review AS (
	SELECT order_id, review_score
	FROM (
		SELECT order_id, review_score,
		       ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_answer_timestamp DESC) AS rn
		FROM olist_order_reviews_dataset
	) AS ranked_reviews
	WHERE rn = 1
),
deliveries AS (
	SELECT
		o.order_id,
		o.order_delivered_customer_date::date
		  - o.order_estimated_delivery_date::date                            AS days_vs_estimate,  -- whole days
		EXTRACT(EPOCH FROM o.order_delivered_customer_date
		                 - o.order_purchase_timestamp) / 86400.0             AS delivery_days
	FROM olist_orders_dataset o
	WHERE o.order_status = 'delivered'
	  AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
	CASE
		WHEN d.days_vs_estimate <= -7 THEN '1) 7+ days early'
		WHEN d.days_vs_estimate <=  0 THEN '2) 0-6 days early / on time'
		WHEN d.days_vs_estimate <=  3 THEN '3) 1-3 days late'
		WHEN d.days_vs_estimate <=  7 THEN '4) 4-7 days late'
		ELSE                               '5) 8+ days late'
	END                                                AS delivery_vs_estimate,
	COUNT(*)                                           AS orders,
	ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders,
	ROUND(AVG(d.delivery_days)::numeric, 1)                     AS avg_delivery_days,
	ROUND(AVG(r.review_score), 2)                      AS avg_review,
	ROUND(100.0 * AVG(CASE WHEN r.review_score <= 2 THEN 1.0 ELSE 0 END), 1) AS pct_1_2_star_reviews
FROM deliveries d
LEFT JOIN order_review r ON r.order_id = d.order_id
GROUP BY delivery_vs_estimate
ORDER BY delivery_vs_estimate;
