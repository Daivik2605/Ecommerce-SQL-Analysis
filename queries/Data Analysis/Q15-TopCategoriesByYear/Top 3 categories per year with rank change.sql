-- Q15. What were the top 3 categories each year, and which categories climbed the ranking?
-- Techniques: CTE, DENSE_RANK() partitioned by year, self-join on the ranked CTE.
WITH cat_year AS (
	SELECT
		strftime('%Y', o.order_purchase_timestamp) AS yr,
		p.product_category_name_english            AS category,
		SUM(oi.price + oi.freight_value)           AS revenue
	FROM olist_order_items_dataset oi
	JOIN olist_orders_dataset o   ON o.order_id   = oi.order_id
	JOIN olist_products_dataset p ON p.product_id = oi.product_id
	WHERE o.order_status = 'delivered'
	  AND strftime('%Y', o.order_purchase_timestamp) IN ('2017', '2018')
	GROUP BY yr, category
),
ranked AS (
	SELECT *, DENSE_RANK() OVER (PARTITION BY yr ORDER BY revenue DESC) AS rnk
	FROM cat_year
)
SELECT
	r18.category,
	r17.rnk                     AS rank_2017,
	r18.rnk                     AS rank_2018,
	r17.rnk - r18.rnk           AS places_gained,
	ROUND(r17.revenue, 0)       AS revenue_2017_brl,
	ROUND(r18.revenue, 0)       AS revenue_2018_brl
FROM ranked r18
LEFT JOIN ranked r17 ON r17.category = r18.category AND r17.yr = '2017'
WHERE r18.yr = '2018' AND r18.rnk <= 15
ORDER BY r18.rnk;
-- Note: 2018 data stops in early September, so compare ranks, not raw revenue totals.
