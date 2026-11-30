-- Q12. Segment customers by Recency, Frequency and Monetary value (RFM).
-- Techniques: CTEs, NTILE() window function for scoring, scalar subquery for the reference date, CASE segmentation.
-- Frequency is almost always 1 on Olist (see Q7), so F is a simple 1-order vs repeat flag
-- instead of a quintile - an NTILE on a column that is 97% ones would be meaningless.
WITH ref AS (
	SELECT MAX(order_purchase_timestamp) AS ref_date
	FROM olist_orders_dataset
	WHERE order_status = 'delivered'
),
order_paid AS (
	SELECT order_id, SUM(payment_value) AS paid
	FROM olist_order_payments_dataset
	GROUP BY order_id
),
customer AS (
	SELECT
		c.customer_unique_id,
		(SELECT ref_date FROM ref)::date - MAX(o.order_purchase_timestamp)::date          AS recency_days,  -- date - date = whole days
		COUNT(DISTINCT o.order_id)                                                          AS frequency,
		SUM(op.paid)                                                                        AS monetary
	FROM olist_orders_dataset o
	JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
	JOIN order_paid op             ON op.order_id   = o.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY c.customer_unique_id
),
scored AS (
	SELECT *,
		NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,   -- 5 = most recent
		NTILE(5) OVER (ORDER BY monetary ASC)      AS m_score,   -- 5 = highest spend
		CASE WHEN frequency > 1 THEN 1 ELSE 0 END  AS is_repeat
	FROM customer
)
SELECT
	CASE
		WHEN is_repeat = 1 AND r_score >= 4                 THEN '1) Loyal & active'
		WHEN is_repeat = 1                                  THEN '2) Loyal, lapsing'
		WHEN r_score >= 4 AND m_score >= 4                  THEN '3) New big spenders'
		WHEN r_score >= 4                                   THEN '4) New, low spend'
		WHEN m_score >= 4                                   THEN '5) Lapsed big spenders (win-back)'
		ELSE                                                     '6) Lapsed, low spend'
	END                                                  AS segment,
	COUNT(*)                                             AS customers,
	ROUND(AVG(recency_days), 0)                          AS avg_days_since_last_order,
	ROUND(AVG(monetary), 2)                              AS avg_spend_brl,
	ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_share_pct
FROM scored
GROUP BY segment
ORDER BY segment;
