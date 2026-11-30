-- Q18. Do customers use more credit-card installments on bigger orders?
-- Techniques: CTE, CASE value bands, conditional aggregation.
WITH card_orders AS (
	SELECT
		p.order_id,
		SUM(p.payment_value)        AS paid,
		MAX(p.payment_installments) AS installments
	FROM olist_order_payments_dataset p
	JOIN olist_orders_dataset o ON o.order_id = p.order_id
	WHERE p.payment_type = 'credit_card'
	  AND o.order_status = 'delivered'
	GROUP BY p.order_id
)
SELECT
	CASE
		WHEN paid <  50  THEN '1) under R$50'
		WHEN paid < 100  THEN '2) R$50-99'
		WHEN paid < 200  THEN '3) R$100-199'
		WHEN paid < 500  THEN '4) R$200-499'
		ELSE                  '5) R$500+'
	END                                                   AS order_value_band,
	COUNT(*)                                              AS orders,
	ROUND(AVG(installments), 1)                           AS avg_installments,
	ROUND(100.0 * AVG(CASE WHEN installments = 1 THEN 1.0 ELSE 0 END), 1) AS pct_paid_in_full,
	ROUND(100.0 * AVG(CASE WHEN installments >= 6 THEN 1.0 ELSE 0 END), 1) AS pct_6plus_installments
FROM card_orders
GROUP BY order_value_band
ORDER BY order_value_band;
