-- Indexes on the columns used in joins and filters. Primary keys are indexed already.
CREATE INDEX ix_orders_customer   ON olist_orders_dataset (customer_id);
CREATE INDEX ix_orders_status     ON olist_orders_dataset (order_status);
CREATE INDEX ix_items_product     ON olist_order_items_dataset (product_id);
CREATE INDEX ix_items_seller      ON olist_order_items_dataset (seller_id);
CREATE INDEX ix_reviews_order     ON olist_order_reviews_dataset (order_id);
CREATE INDEX ix_customers_unique  ON olist_customers_dataset (customer_unique_id);
ANALYZE;
