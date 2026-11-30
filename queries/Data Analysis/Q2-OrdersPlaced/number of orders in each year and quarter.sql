SELECT
	EXTRACT(YEAR FROM o.order_purchase_timestamp)::int           AS the_year,
	'Q' || EXTRACT(QUARTER FROM o.order_purchase_timestamp)::int AS the_quarter,
	COUNT(*) AS num_order
FROM
	olist_orders_dataset o
WHERE 
	o.order_status = 'delivered'
AND 
	o.order_delivered_customer_date IS NOT NULL
GROUP BY the_year, the_quarter
ORDER BY the_year, the_quarter;