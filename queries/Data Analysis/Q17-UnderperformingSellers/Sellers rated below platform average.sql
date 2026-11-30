-- Q17. Which high-volume sellers are rated below the platform average, and how much
--      revenue is at risk with them?
-- Techniques: CTE, subquery in HAVING (compare to the platform average), window function for share of total.
WITH order_review AS (
	SELECT order_id, review_score
	FROM (
		SELECT order_id, review_score,
		       ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_answer_timestamp DESC) AS rn
		FROM olist_order_reviews_dataset
	) AS ranked_reviews
	WHERE rn = 1
),
seller_orders AS (            -- one row per seller per order
	SELECT
		oi.seller_id,
		oi.order_id,
		SUM(oi.price + oi.freight_value) AS order_revenue,
		MAX(CASE WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date
		         THEN 1 ELSE 0 END)      AS is_late
	FROM olist_order_items_dataset oi
	JOIN olist_orders_dataset o ON o.order_id = oi.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY oi.seller_id, oi.order_id
)
SELECT
	so.seller_id,
	s.seller_state,
	COUNT(*)                              AS orders,
	ROUND(AVG(r.review_score), 2)         AS avg_rating,
	ROUND(100.0 * AVG(so.is_late), 1)     AS late_rate_pct,
	ROUND(SUM(so.order_revenue), 0)       AS revenue_brl
FROM seller_orders so
JOIN order_review r           ON r.order_id  = so.order_id
JOIN olist_sellers_dataset s  ON s.seller_id = so.seller_id
GROUP BY so.seller_id, s.seller_state
HAVING COUNT(*) >= 100
   AND AVG(r.review_score) < (SELECT AVG(review_score) FROM order_review)
ORDER BY revenue_brl DESC
LIMIT 15;
