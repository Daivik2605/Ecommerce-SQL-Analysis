-- Load the Kaggle CSVs. \copy runs on YOUR machine (no superuser needed) and
-- paths are relative to the folder you started psql from (the project root).
-- Parents are loaded before children so the foreign keys are satisfied.
SET datestyle = 'ISO, MDY';

\copy olist_customers_dataset           FROM 'data/olist_customers_dataset.csv'           WITH (FORMAT csv, HEADER true)
\copy olist_geolocation_dataset         FROM 'data/olist_geolocation_dataset.csv'         WITH (FORMAT csv, HEADER true)
\copy olist_sellers_dataset             FROM 'data/olist_sellers_dataset.csv'             WITH (FORMAT csv, HEADER true)
\copy olist_products_dataset            FROM 'data/olist_products_dataset.csv'            WITH (FORMAT csv, HEADER true)
\copy product_category_name_translation FROM 'data/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true)
\copy olist_orders_dataset              FROM 'data/olist_orders_dataset.csv'              WITH (FORMAT csv, HEADER true)
\copy olist_order_items_dataset         FROM 'data/olist_order_items_dataset.csv'         WITH (FORMAT csv, HEADER true)
\copy olist_order_payments_dataset      FROM 'data/olist_order_payments_dataset.csv'      WITH (FORMAT csv, HEADER true)
\copy olist_order_reviews_dataset       FROM 'data/olist_order_reviews_dataset.csv'       WITH (FORMAT csv, HEADER true)
