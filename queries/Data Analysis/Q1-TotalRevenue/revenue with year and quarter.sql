SELECT
	EXTRACT(YEAR FROM o.order_purchase_timestamp)::int           AS the_year,
	'Q' || EXTRACT(QUARTER FROM o.order_purchase_timestamp)::int AS the_quarter,
	ROUND(SUM(p.payment_value), 0) AS revenue
FROM
	olist_orders_dataset o
JOIN olist_order_payments_dataset p 
ON
	o.order_id = p.order_id
WHERE 
	o.order_status = 'delivered'
AND 
	o.order_delivered_customer_date IS NOT NULL
GROUP BY the_year, the_quarter
ORDER BY the_year, the_quarter;