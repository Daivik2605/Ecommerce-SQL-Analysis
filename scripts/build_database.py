"""
Build olist.db (SQLite) from the raw Olist CSVs so every query in /queries can be rerun.

Usage:
    python scripts/build_database.py path/to/csv_folder [output.db]

Download the CSVs from Kaggle:
    https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

What this script does (same steps as the SQL files in queries/Data Preparation):
  * loads all 9 CSVs into tables with the original Kaggle names
  * stores timestamps as ISO text ('YYYY-MM-DD HH:MM:SS') so SQLite's strftime() works
  * keeps zip code prefixes as TEXT (preserves leading zeros)
  * adds product_category_name_english, fills it from the translation table,
    fixes the 2 untranslated categories and labels missing categories 'N/A'
  * adds indexes on the join keys
"""
import sqlite3
import sys
from pathlib import Path

import pandas as pd

TABLES = {
    "olist_customers_dataset": [],
    "olist_geolocation_dataset": [],
    "olist_order_items_dataset": ["shipping_limit_date"],
    "olist_order_payments_dataset": [],
    "olist_order_reviews_dataset": ["review_creation_date", "review_answer_timestamp"],
    "olist_orders_dataset": [
        "order_purchase_timestamp", "order_approved_at", "order_delivered_carrier_date",
        "order_delivered_customer_date", "order_estimated_delivery_date",
    ],
    "olist_products_dataset": [],
    "olist_sellers_dataset": [],
    "product_category_name_translation": [],
}
TEXT_COLS = {"customer_zip_code_prefix", "seller_zip_code_prefix", "geolocation_zip_code_prefix"}

INDEXES = [
    "CREATE UNIQUE INDEX IF NOT EXISTS ix_orders_id ON olist_orders_dataset(order_id)",
    "CREATE UNIQUE INDEX IF NOT EXISTS ix_customers_id ON olist_customers_dataset(customer_id)",
    "CREATE UNIQUE INDEX IF NOT EXISTS ix_products_id ON olist_products_dataset(product_id)",
    "CREATE UNIQUE INDEX IF NOT EXISTS ix_sellers_id ON olist_sellers_dataset(seller_id)",
    "CREATE INDEX IF NOT EXISTS ix_orders_customer ON olist_orders_dataset(customer_id)",
    "CREATE INDEX IF NOT EXISTS ix_items_order ON olist_order_items_dataset(order_id)",
    "CREATE INDEX IF NOT EXISTS ix_items_product ON olist_order_items_dataset(product_id)",
    "CREATE INDEX IF NOT EXISTS ix_items_seller ON olist_order_items_dataset(seller_id)",
    "CREATE INDEX IF NOT EXISTS ix_pay_order ON olist_order_payments_dataset(order_id)",
    "CREATE INDEX IF NOT EXISTS ix_rev_order ON olist_order_reviews_dataset(order_id)",
    "CREATE INDEX IF NOT EXISTS ix_cust_unique ON olist_customers_dataset(customer_unique_id)",
]

CATEGORY_PREP = """
ALTER TABLE olist_products_dataset ADD COLUMN product_category_name_english TEXT;

UPDATE olist_products_dataset
SET product_category_name_english = (
    SELECT t.product_category_name_english
    FROM product_category_name_translation t
    WHERE t.product_category_name = olist_products_dataset.product_category_name
);

-- two categories have no row in the translation table
UPDATE olist_products_dataset SET product_category_name_english = 'portable_kitchen_and_food_preparers'
WHERE product_category_name = 'portateis_cozinha_e_preparadores_de_alimentos';
UPDATE olist_products_dataset SET product_category_name_english = 'pc_gamer'
WHERE product_category_name = 'pc_gamer';

UPDATE olist_products_dataset SET product_category_name = 'N/A'
WHERE product_category_name IS NULL OR product_category_name = '';
UPDATE olist_products_dataset SET product_category_name_english = 'N/A'
WHERE product_category_name_english IS NULL;
"""


def main(csv_dir: Path, db_path: Path) -> None:
    if db_path.exists():
        db_path.unlink()
    con = sqlite3.connect(db_path)
    for table, date_cols in TABLES.items():
        f = csv_dir / f"{table}.csv"
        df = pd.read_csv(f, dtype={c: str for c in TEXT_COLS}, encoding="utf-8-sig")
        if df.shape[1] == 1 and "," in df.columns[0]:
            # some re-uploaded copies quote each whole row: "a,b" -> split it back out
            col = df.columns[0]
            df = df[col].str.split(",", expand=True)
            df.columns = col.split(",")
        for c in date_cols:
            df[c] = pd.to_datetime(df[c], format="mixed").dt.strftime("%Y-%m-%d %H:%M:%S")
        df.to_sql(table, con, index=False)
        print(f"{table:40s} {len(df):>9,} rows")
    con.executescript(CATEGORY_PREP)
    for stmt in INDEXES:
        con.execute(stmt)
    con.execute("ANALYZE")
    con.commit()
    con.close()
    print(f"\nBuilt {db_path}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else Path("olist.db")
    main(Path(sys.argv[1]), out)
