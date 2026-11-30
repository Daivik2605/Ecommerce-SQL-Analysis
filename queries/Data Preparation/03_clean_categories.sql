-- Product categories: add an English name, fix gaps, label missing values.

-- 1) How many products have no category?
SELECT COUNT(*) AS products_without_category
FROM olist_products_dataset
WHERE product_category_name IS NULL OR product_category_name = '';

-- 2) Add the English column and fill it from the translation table (UPDATE ... FROM)
ALTER TABLE olist_products_dataset ADD COLUMN product_category_name_english TEXT;

UPDATE olist_products_dataset p
SET product_category_name_english = t.product_category_name_english
FROM product_category_name_translation t
WHERE t.product_category_name = p.product_category_name;

-- 3) Which categories have no translation? (expect 2)
SELECT DISTINCT product_category_name
FROM olist_products_dataset
WHERE product_category_name IS NOT NULL
  AND product_category_name_english IS NULL;

UPDATE olist_products_dataset
SET product_category_name_english = 'portable_kitchen_and_food_preparers'
WHERE product_category_name = 'portateis_cozinha_e_preparadores_de_alimentos';

UPDATE olist_products_dataset
SET product_category_name_english = 'pc_gamer'
WHERE product_category_name = 'pc_gamer';

-- 4) Label products with no category as 'N/A' in both columns
UPDATE olist_products_dataset
SET product_category_name         = COALESCE(NULLIF(product_category_name, ''), 'N/A'),
    product_category_name_english = COALESCE(product_category_name_english, 'N/A')
WHERE product_category_name IS NULL
   OR product_category_name = ''
   OR product_category_name_english IS NULL;
