-- Q10b. Year-over-year growth: each 2018 month vs the same month in 2017.
-- Techniques: CTE + self-join on month number.
WITH monthly AS (
	SELECT
		TO_CHAR(o.order_purchase_timestamp, 'YYYY') AS yr,
		TO_CHAR(o.order_purchase_timestamp, 'MM')   AS mo,
		SUM(p.payment_value)                       AS revenue
	FROM olist_orders_dataset o
	JOIN olist_order_payments_dataset p ON p.order_id = o.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY yr, mo
)
SELECT
	cur.mo                                                        AS month,
	ROUND(prev.revenue, 0)                                        AS revenue_2017_brl,
	ROUND(cur.revenue, 0)                                         AS revenue_2018_brl,
	ROUND(100.0 * (cur.revenue - prev.revenue) / prev.revenue, 1) AS yoy_growth_pct
FROM monthly cur
JOIN monthly prev ON prev.mo = cur.mo AND prev.yr = '2017'
WHERE cur.yr = '2018' AND cur.mo <= '08'
ORDER BY cur.mo;
