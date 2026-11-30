-- Schema for the Olist dataset, with proper types, primary keys and foreign keys.
-- Money is NUMERIC (exact), timestamps are TIMESTAMP, zip prefixes are TEXT
-- so leading zeros are kept. Drops everything first so the script can be rerun.

DROP TABLE IF EXISTS olist_order_reviews_dataset, olist_order_payments_dataset,
	olist_order_items_dataset, olist_orders_dataset, olist_products_dataset,
	olist_sellers_dataset, olist_customers_dataset, olist_geolocation_dataset,
	product_category_name_translation CASCADE;

CREATE TABLE olist_customers_dataset (
	customer_id              TEXT PRIMARY KEY,  -- new for EVERY order
	customer_unique_id       TEXT NOT NULL,     -- the actual person
	customer_zip_code_prefix TEXT,
	customer_city            TEXT,
	customer_state           CHAR(2)
);

CREATE TABLE olist_geolocation_dataset (
	geolocation_zip_code_prefix TEXT,
	geolocation_lat             DOUBLE PRECISION,
	geolocation_lng             DOUBLE PRECISION,
	geolocation_city            TEXT,
	geolocation_state           CHAR(2)
);

CREATE TABLE olist_sellers_dataset (
	seller_id              TEXT PRIMARY KEY,
	seller_zip_code_prefix TEXT,
	seller_city            TEXT,
	seller_state           CHAR(2)
);

-- Column names keep Olist's original spelling ("lenght") so the CSV loads as-is.
CREATE TABLE olist_products_dataset (
	product_id                 TEXT PRIMARY KEY,
	product_category_name      TEXT,
	product_name_lenght        INTEGER,
	product_description_lenght INTEGER,
	product_photos_qty         INTEGER,
	product_weight_g           INTEGER,
	product_length_cm          INTEGER,
	product_height_cm          INTEGER,
	product_width_cm           INTEGER
);

CREATE TABLE product_category_name_translation (
	product_category_name         TEXT PRIMARY KEY,
	product_category_name_english TEXT
);

CREATE TABLE olist_orders_dataset (
	order_id                      TEXT PRIMARY KEY,
	customer_id                   TEXT NOT NULL REFERENCES olist_customers_dataset (customer_id),
	order_status                  TEXT NOT NULL,
	order_purchase_timestamp      TIMESTAMP NOT NULL,
	order_approved_at             TIMESTAMP,
	order_delivered_carrier_date  TIMESTAMP,
	order_delivered_customer_date TIMESTAMP,
	order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE olist_order_items_dataset (
	order_id            TEXT    NOT NULL REFERENCES olist_orders_dataset (order_id),
	order_item_id       INTEGER NOT NULL,   -- 1, 2, 3... within an order (one row = one unit)
	product_id          TEXT    NOT NULL REFERENCES olist_products_dataset (product_id),
	seller_id           TEXT    NOT NULL REFERENCES olist_sellers_dataset (seller_id),
	shipping_limit_date TIMESTAMP,
	price               NUMERIC(10, 2),
	freight_value       NUMERIC(10, 2),
	PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE olist_order_payments_dataset (
	order_id             TEXT    NOT NULL REFERENCES olist_orders_dataset (order_id),
	payment_sequential   INTEGER NOT NULL,  -- an order can have several payment rows
	payment_type         TEXT,
	payment_installments INTEGER,
	payment_value        NUMERIC(10, 2),
	PRIMARY KEY (order_id, payment_sequential)
);

-- No primary key: review_id is not unique in the raw data, and some orders have 2+ reviews.
CREATE TABLE olist_order_reviews_dataset (
	review_id               TEXT NOT NULL,
	order_id                TEXT NOT NULL REFERENCES olist_orders_dataset (order_id),
	review_score            INTEGER CHECK (review_score BETWEEN 1 AND 5),
	review_comment_title    TEXT,
	review_comment_message  TEXT,
	review_creation_date    TIMESTAMP,
	review_answer_timestamp TIMESTAMP
);
