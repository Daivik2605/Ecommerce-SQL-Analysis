-- How many sellers are active on Olist, and how does this number change over time?
-- Active seller = sold at least one item on a delivered order in that quarter.
-- CORRECTION: the first version also selected seller_id and shipping_limit_date without
-- aggregating them. SQLite allows that but returns an arbitrary row's value, so those
-- columns were meaningless and have been removed.
WITH seller_quarter AS (
	SELECT DISTINCT
		oi.seller_id,
		strftime('%Y', o.order_purchase_timestamp) || '-Q' ||
		((CAST(strftime('%m', o.order_purchase_timestamp) AS INTEGER) + 2) / 3) AS quarter
	FROM olist_order_items_dataset oi
	JOIN olist_orders_dataset o ON oi.order_id = o.order_id
	WHERE o.order_status = 'delivered'
),
first_quarter AS (                  -- quarter each seller made their first sale
	SELECT seller_id, MIN(quarter) AS first_q
	FROM seller_quarter
	GROUP BY seller_id
)
SELECT
	sq.quarter,
	COUNT(*)                                          AS active_sellers,
	SUM(CASE WHEN sq.quarter = f.first_q THEN 1 ELSE 0 END) AS new_sellers,
	COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY sq.quarter)     AS change_vs_prev_quarter
FROM seller_quarter sq
JOIN first_quarter f ON f.seller_id = sq.seller_id
GROUP BY sq.quarter
ORDER BY sq.quarter;
