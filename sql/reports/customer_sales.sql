WITH customers AS (
    SELECT concat(CAST(source_file AS varchar), ':', CAST(customer_id AS varchar)) AS customer_key,
           concat_ws(' ', c.first_name, c.last_name) AS customer_name, c.country,
           count(*) AS sale_count, sum(f.total_price) AS revenue,
           round(avg(f.total_price), 2) AS avg_check
    FROM clickhouse.work_mart.fact_sale AS f
    JOIN clickhouse.work_mart.dim_customer AS c USING (source_file, customer_id)
    GROUP BY source_file, customer_id, c.first_name, c.last_name, c.country
),
ranked AS (
    SELECT *, row_number() OVER (ORDER BY revenue DESC, customer_key) AS position
    FROM customers
)
SELECT 'top_by_spend' AS section, position, customer_key, customer_name, country,
       sale_count, revenue, avg_check, NULL AS customer_count
FROM ranked WHERE position <= 10
UNION ALL
SELECT 'customers_by_country', NULL, NULL, NULL, country, NULL, NULL, NULL, count(*)
FROM clickhouse.work_mart.dim_customer GROUP BY country
UNION ALL
SELECT 'average_check', NULL, customer_key, customer_name, country,
       sale_count, revenue, avg_check, NULL
FROM customers
