-- Q10. How fast is revenue growing month over month, and what is the cumulative total?
-- Techniques: CTE, window functions LAG() and SUM() OVER (running total), 3-month moving average.
-- Revenue = amount paid on delivered orders (R$). Partial months (2016, Sep-Oct 2018) excluded.
WITH monthly AS (
	SELECT
		TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS month,
		COUNT(DISTINCT o.order_id)                    AS orders,
		SUM(p.payment_value)                          AS revenue
	FROM olist_orders_dataset o
	JOIN olist_order_payments_dataset p ON p.order_id = o.order_id
	WHERE o.order_status = 'delivered'
	  AND o.order_purchase_timestamp >= '2017-01-01'
	  AND o.order_purchase_timestamp <  '2018-09-01'
	GROUP BY month
)
SELECT
	month,
	orders,
	ROUND(revenue, 0)                                                     AS revenue_brl,
	ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
	      / LAG(revenue) OVER (ORDER BY month), 1)                        AS mom_growth_pct,
	ROUND(AVG(revenue) OVER (ORDER BY month
	      ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0)                   AS moving_avg_3m_brl,
	ROUND(SUM(revenue) OVER (ORDER BY month), 0)                          AS running_total_brl
FROM monthly
ORDER BY month;
