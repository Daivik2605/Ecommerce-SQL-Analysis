-- Orders with more than one payment row (split payments / multiple vouchers).
-- This is WHY payments must be aggregated per order before joining to items.
SELECT order_id, COUNT(*) AS payment_rows, ROUND(SUM(payment_value), 2) AS total_paid
FROM olist_order_payments_dataset
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY payment_rows DESC;
