-- Row counts after loading. Expected with the Kaggle files:
-- customers 99,441 | geolocation 1,000,163 | items 112,650 | payments 103,886
-- reviews ~99,224 (100,000 in older versions) | orders 99,441 | products 32,951
-- sellers 3,095 | translation 71
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM olist_customers_dataset
UNION ALL SELECT 'geolocation', COUNT(*) FROM olist_geolocation_dataset
UNION ALL SELECT 'order_items', COUNT(*) FROM olist_order_items_dataset
UNION ALL SELECT 'payments',    COUNT(*) FROM olist_order_payments_dataset
UNION ALL SELECT 'reviews',     COUNT(*) FROM olist_order_reviews_dataset
UNION ALL SELECT 'orders',      COUNT(*) FROM olist_orders_dataset
UNION ALL SELECT 'products',    COUNT(*) FROM olist_products_dataset
UNION ALL SELECT 'sellers',     COUNT(*) FROM olist_sellers_dataset
UNION ALL SELECT 'category_translation', COUNT(*) FROM product_category_name_translation;
