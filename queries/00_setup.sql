-- Loads the synthetic retail CSVs into DuckDB tables. Run automatically by scripts/run_all.py.
create or replace table stores      as select * from read_csv_auto('data/raw_stores.csv');
create or replace table products    as select * from read_csv_auto('data/raw_products.csv');
create or replace table orders      as select * from read_csv_auto('data/raw_orders.csv');
create or replace table order_items as select * from read_csv_auto('data/raw_order_items.csv');
