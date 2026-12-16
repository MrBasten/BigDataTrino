CREATE TABLE clickhouse.work_mart.source_sales
WITH (engine = 'MergeTree', order_by = ARRAY['source_file', 'id']) AS
SELECT * FROM clickhouse.staging.mock_data
UNION ALL
SELECT * FROM postgresql.staging.mock_data;

CREATE TABLE clickhouse.work_mart.dim_date
WITH (engine = 'MergeTree', order_by = ARRAY['sale_date']) AS
SELECT sale_date, year(sale_date) AS sale_year, month(sale_date) AS sale_month,
       quarter(sale_date) AS sale_quarter
FROM (SELECT min(sale_date) AS first_day, max(sale_date) AS last_day FROM clickhouse.work_mart.source_sales) AS interval_bounds
CROSS JOIN UNNEST(sequence(first_day, last_day)) AS calendar(sale_date);

CREATE TABLE clickhouse.work_mart.dim_customer
WITH (engine = 'MergeTree', order_by = ARRAY['source_file', 'customer_id']) AS
SELECT DISTINCT source_file, sale_customer_id AS customer_id,
       customer_first_name AS first_name, customer_last_name AS last_name,
       customer_age AS age, customer_email AS email, customer_country AS country,
       customer_postal_code AS postal_code, customer_pet_type AS pet_type,
       customer_pet_name AS pet_name, customer_pet_breed AS pet_breed
FROM clickhouse.work_mart.source_sales;

CREATE TABLE clickhouse.work_mart.dim_seller
WITH (engine = 'MergeTree', order_by = ARRAY['source_file', 'seller_id']) AS
SELECT DISTINCT source_file, sale_seller_id AS seller_id,
       seller_first_name AS first_name, seller_last_name AS last_name,
       seller_email AS email, seller_country AS country, seller_postal_code AS postal_code
FROM clickhouse.work_mart.source_sales;

CREATE TABLE clickhouse.work_mart.dim_product
WITH (engine = 'MergeTree', order_by = ARRAY['source_file', 'product_id']) AS
SELECT DISTINCT source_file, sale_product_id AS product_id, product_name AS name,
       product_category AS category, product_price AS price,
       product_quantity AS stock_quantity, pet_category, product_weight AS weight,
       product_color AS color, product_size AS size, product_brand AS brand,
       product_material AS material, product_description AS description,
       product_rating AS rating, product_reviews AS review_count,
       product_release_date AS release_date, product_expiry_date AS expiry_date
FROM clickhouse.work_mart.source_sales;

CREATE TABLE clickhouse.work_mart.dim_store
WITH (engine = 'MergeTree', order_by = ARRAY['email']) AS
SELECT DISTINCT store_email AS email, store_name AS name, store_location AS location,
       store_city AS city, store_state AS state_code, store_country AS country,
       store_phone AS phone
FROM clickhouse.work_mart.source_sales;

CREATE TABLE clickhouse.work_mart.dim_supplier
WITH (engine = 'MergeTree', order_by = ARRAY['email']) AS
SELECT DISTINCT supplier_email AS email, supplier_name AS name,
       supplier_contact AS contact_name, supplier_phone AS phone,
       supplier_address AS address, supplier_city AS city, supplier_country AS country
FROM clickhouse.work_mart.source_sales;

CREATE TABLE clickhouse.work_mart.fact_sale
WITH (engine = 'MergeTree', order_by = ARRAY['source_file', 'source_id']) AS
SELECT source_file, id AS source_id, sale_date, sale_customer_id AS customer_id,
       sale_seller_id AS seller_id, sale_product_id AS product_id, store_email,
       supplier_email, sale_quantity AS quantity, sale_total_price AS total_price
FROM clickhouse.work_mart.source_sales;
