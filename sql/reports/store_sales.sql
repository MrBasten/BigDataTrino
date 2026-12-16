WITH stores AS (
    SELECT s.name AS store, s.email AS store_email, s.city, s.state_code, s.country,
           count(*) AS sale_count, sum(f.quantity) AS units_sold,
           sum(f.total_price) AS revenue, round(avg(f.total_price), 2) AS avg_check
    FROM clickhouse.work_mart.fact_sale AS f
    JOIN clickhouse.work_mart.dim_store AS s ON s.email = f.store_email
    GROUP BY s.name, s.email, s.city, s.state_code, s.country
),
ranked AS (
    SELECT *, row_number() OVER (ORDER BY revenue DESC, store_email) AS position
    FROM stores
)
SELECT 'top_by_revenue' AS section, position, store, store_email, city, state_code, country,
       sale_count, units_sold, revenue, avg_check
FROM ranked WHERE position <= 5
UNION ALL
SELECT 'sales_by_city', NULL, NULL, NULL, city, state_code, country,
       sum(sale_count), sum(units_sold), sum(revenue), NULL
FROM stores GROUP BY country, state_code, city
UNION ALL
SELECT 'sales_by_country', NULL, NULL, NULL, NULL, NULL, country,
       sum(sale_count), sum(units_sold), sum(revenue), NULL
FROM stores GROUP BY country
UNION ALL
SELECT 'average_check', NULL, store, store_email, city, state_code, country,
       sale_count, units_sold, revenue, avg_check
FROM stores
