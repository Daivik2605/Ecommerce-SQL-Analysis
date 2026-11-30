-- Q11. Of the customers who first bought in a given month, how many came back later?
-- Techniques: chained CTEs, MIN() to find the first purchase, date arithmetic, conditional aggregation.
-- Uses customer_unique_id (a person), not customer_id (one per order).
WITH purchases AS (
	SELECT DISTINCT
		c.customer_unique_id,
		date(o.order_purchase_timestamp, 'start of month') AS order_month
	FROM olist_orders_dataset o
	JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
),
first_purchase AS (
	SELECT customer_unique_id, MIN(order_month) AS cohort_month
	FROM purchases
	GROUP BY customer_unique_id
),
activity AS (
	SELECT
		f.cohort_month,
		p.customer_unique_id,
		(CAST(strftime('%Y', p.order_month) AS INTEGER) - CAST(strftime('%Y', f.cohort_month) AS INTEGER)) * 12
		+ (CAST(strftime('%m', p.order_month) AS INTEGER) - CAST(strftime('%m', f.cohort_month) AS INTEGER)) AS months_since_first
	FROM purchases p
	JOIN first_purchase f ON f.customer_unique_id = p.customer_unique_id
)
SELECT
	strftime('%Y-%m', cohort_month)                                                AS cohort,
	COUNT(DISTINCT customer_unique_id)                                             AS cohort_size,
	COUNT(DISTINCT CASE WHEN months_since_first BETWEEN 1 AND 3  THEN customer_unique_id END) AS returned_m1_3,
	COUNT(DISTINCT CASE WHEN months_since_first BETWEEN 1 AND 6  THEN customer_unique_id END) AS returned_m1_6,
	COUNT(DISTINCT CASE WHEN months_since_first >= 1             THEN customer_unique_id END) AS returned_ever,
	ROUND(100.0 * COUNT(DISTINCT CASE WHEN months_since_first >= 1 THEN customer_unique_id END)
	      / COUNT(DISTINCT customer_unique_id), 2)                                 AS returned_ever_pct
FROM activity
WHERE cohort_month BETWEEN '2017-01-01' AND '2018-06-01'
GROUP BY cohort_month
ORDER BY cohort_month;
