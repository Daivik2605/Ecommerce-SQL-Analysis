-- What is the distribution of seller ratings, and how does it relate to sales?
--
-- CORRECTION: the first version grouped by each ORDER's review score, which shows how
-- revenue splits across 1-5 star reviews, not how rated sellers perform. It also joined
-- reviews directly to items, and 555 orders have more than one review (fan-out).
-- Fix: 1) one review per order (latest), 2) average it per seller,
--      3) band sellers by their average rating, 4) compare volume per seller.
WITH order_review AS (            -- latest review for each order
	SELECT order_id, review_score
	FROM (
		SELECT order_id, review_score,
		       ROW_NUMBER() OVER (PARTITION BY order_id
		                          ORDER BY review_answer_timestamp DESC) AS rn
		FROM olist_order_reviews_dataset
	) AS ranked_reviews
	WHERE rn = 1
),
seller_stats AS (
	SELECT
		oi.seller_id,
		COUNT(DISTINCT oi.order_id)           AS orders,
		SUM(oi.price + oi.freight_value)      AS revenue,
		AVG(r.review_score)                   AS avg_rating
	FROM olist_order_items_dataset oi
	JOIN olist_orders_dataset o ON o.order_id = oi.order_id
	JOIN order_review r         ON r.order_id = oi.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY oi.seller_id
	HAVING COUNT(DISTINCT oi.order_id) >= 10     -- enough reviews to be meaningful
)
SELECT
	CASE
		WHEN avg_rating >= 4.5 THEN '1) 4.5 - 5.0'
		WHEN avg_rating >= 4.0 THEN '2) 4.0 - 4.5'
		WHEN avg_rating >= 3.5 THEN '3) 3.5 - 4.0'
		WHEN avg_rating >= 3.0 THEN '4) 3.0 - 3.5'
		ELSE                        '5) below 3.0'
	END                                   AS seller_rating_band,
	COUNT(*)                              AS sellers,
	SUM(orders)                           AS orders,
	ROUND(AVG(orders), 1)                 AS avg_orders_per_seller,
	ROUND(SUM(revenue), 0)                AS revenue_brl,
	ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS revenue_share_pct
FROM seller_stats
GROUP BY seller_rating_band
ORDER BY seller_rating_band;
