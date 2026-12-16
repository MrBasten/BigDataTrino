WITH sales AS (
    SELECT 'ClickHouse' AS source, source_file, id, sale_product_id, product_name,
           product_price, sale_quantity, sale_total_price FROM clickhouse.staging.mock_data
    UNION ALL
    SELECT 'PostgreSQL', source_file, id, sale_product_id, product_name,
           product_price, sale_quantity, sale_total_price FROM postgresql.staging.mock_data
)
SELECT source, source_file, count(*) AS rows_in_file, count(DISTINCT id) AS sale_ids,
       count(DISTINCT sale_product_id) AS product_ids, count(DISTINCT product_name) AS names,
       sum(sale_quantity) AS units, sum(sale_total_price) AS revenue,
       count_if(product_price * sale_quantity <> sale_total_price) AS different_line_totals
FROM sales GROUP BY source, source_file ORDER BY source_file;
