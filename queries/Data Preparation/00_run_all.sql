-- Builds the whole Olist database in PostgreSQL.
-- Run from the PROJECT ROOT (the folder that contains data/ and queries/):
--     createdb olist
--     psql -d olist -f "queries/Data Preparation/00_run_all.sql"
-- The Kaggle CSVs must be in ./data/
\set ON_ERROR_STOP on
\ir 01_create_tables.sql
\ir 02_load_data.sql
\ir 03_clean_categories.sql
\ir 04_indexes.sql
\ir 05_validate.sql
