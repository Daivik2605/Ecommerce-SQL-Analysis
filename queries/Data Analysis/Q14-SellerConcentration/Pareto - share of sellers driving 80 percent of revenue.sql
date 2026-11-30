-- Q14. Is revenue concentrated in a few sellers? (Pareto / 80-20 check)
-- Techniques: CTE, cumulative SUM() OVER, ROW_NUMBER(), subquery on the window result.
WITH seller_revenue AS (
	SELECT oi.seller_id, SUM(oi.price + oi.freight_value) AS revenue
	FROM olist_order_items_dataset oi
	JOIN olist_orders_dataset o ON o.order_id = oi.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY oi.seller_id
),
ranked AS (
	SELECT
		seller_id,
		revenue,
		ROW_NUMBER() OVER (ORDER BY revenue DESC)                     AS seller_rank,
		COUNT(*)     OVER ()                                          AS total_sellers,
		SUM(revenue) OVER (ORDER BY revenue DESC
		                   ROWS UNBOUNDED PRECEDING) / SUM(revenue) OVER () AS cum_share
	FROM seller_revenue
)
SELECT
	'top 1%'  AS seller_group, ROUND(100.0 * MAX(cum_share), 1) AS revenue_share_pct
FROM ranked WHERE seller_rank <= 0.01 * total_sellers
UNION ALL
SELECT 'top 10%', ROUND(100.0 * MAX(cum_share), 1) FROM ranked WHERE seller_rank <= 0.10 * total_sellers
UNION ALL
SELECT 'top 20%', ROUND(100.0 * MAX(cum_share), 1) FROM ranked WHERE seller_rank <= 0.20 * total_sellers
UNION ALL
SELECT 'sellers needed for 80% of revenue: ' ||
       (SELECT MIN(seller_rank) FROM ranked WHERE cum_share >= 0.80) || ' of ' ||
       (SELECT MAX(total_sellers) FROM ranked),
       ROUND(100.0 * (SELECT MIN(seller_rank) FROM ranked WHERE cum_share >= 0.80)
             / (SELECT MAX(total_sellers) FROM ranked), 1);
