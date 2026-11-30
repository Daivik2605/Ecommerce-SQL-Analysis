-- Average amount paid per order, by payment method (delivered orders, R$)
-- An order can be split across methods (e.g. credit card + voucher), so this measures
-- "how much was paid with this method per order that used it". No items join -> no fan-out.
WITH delivered AS (
	SELECT order_id
	FROM olist_orders_dataset
	WHERE order_status = 'delivered'
	  AND order_delivered_customer_date IS NOT NULL
)
SELECT
	p.payment_type,
	COUNT(DISTINCT p.order_id)                               AS orders_using_method,
	ROUND(SUM(p.payment_value) / COUNT(DISTINCT p.order_id), 2) AS avg_paid_per_order_brl,
	ROUND(100.0 * SUM(p.payment_value)
	      / (SELECT SUM(payment_value) FROM olist_order_payments_dataset
	         WHERE order_id IN (SELECT order_id FROM delivered)), 1) AS share_of_revenue_pct,
	ROUND(AVG(p.payment_installments), 1)                    AS avg_installments
FROM olist_order_payments_dataset p
JOIN delivered d ON d.order_id = p.order_id
GROUP BY p.payment_type
ORDER BY share_of_revenue_pct DESC;
