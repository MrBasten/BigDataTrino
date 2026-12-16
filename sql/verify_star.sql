USE clickhouse.mart;

SELECT 'ClickHouse' AS source, count(*) AS rows
FROM clickhouse.staging.mock_data
UNION ALL
SELECT 'PostgreSQL', count(*) FROM postgresql.staging.mock_data;

WITH original AS (
    SELECT * FROM clickhouse.staging.mock_data
    UNION ALL
    SELECT * FROM postgresql.staging.mock_data
),
rebuilt AS (
    SELECT f.source_file, f.source_id,
           c.first_name, c.last_name, c.age, c.email, c.country, c.postal_code,
           c.pet_type, c.pet_name, c.pet_breed,
           s.first_name, s.last_name, s.email, s.country, s.postal_code,
           p.name, p.category, p.price, p.stock_quantity,
           f.sale_date, f.customer_id, f.seller_id, f.product_id, f.quantity, f.total_price,
           st.name, st.location, st.city, st.state_code, st.country, st.phone, st.email,
           p.pet_category, p.weight, p.color, p.size, p.brand, p.material, p.description,
           p.rating, p.review_count, p.release_date, p.expiry_date,
           su.name, su.contact_name, su.email, su.phone, su.address, su.city, su.country
    FROM fact_sale AS f
    JOIN dim_date AS d ON d.sale_date = f.sale_date
        AND d.sale_year = year(f.sale_date)
        AND d.sale_quarter = quarter(f.sale_date)
        AND d.sale_month = month(f.sale_date)
    JOIN dim_customer AS c ON c.source_file = f.source_file AND c.customer_id = f.customer_id
    JOIN dim_seller AS s ON s.source_file = f.source_file AND s.seller_id = f.seller_id
    JOIN dim_product AS p ON p.source_file = f.source_file AND p.product_id = f.product_id
    JOIN dim_store AS st ON st.email = f.store_email
    JOIN dim_supplier AS su ON su.email = f.supplier_email
),
missing AS (
    SELECT * FROM original
    EXCEPT ALL
    SELECT * FROM rebuilt
),
extra AS (
    SELECT * FROM rebuilt
    EXCEPT ALL
    SELECT * FROM original
)
SELECT missing_rows, extra_rows,
       1 / IF(missing_rows = 0 AND extra_rows = 0, 1, 0) AS reconstruction_ok
FROM (SELECT (SELECT count(*) FROM missing) AS missing_rows,
             (SELECT count(*) FROM extra) AS extra_rows) AS differences;

SELECT count(*) AS sales, sum(quantity) AS units_sold, sum(total_price) AS revenue,
       1 / IF(count(*) = 10000 AND sum(quantity) = 54623 AND sum(total_price) = 2529852.12, 1, 0) AS totals_ok
FROM fact_sale;
