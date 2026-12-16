WITH suppliers AS (
    SELECT s.name AS supplier, s.email AS supplier_email, s.country,
           count(*) AS sale_count, sum(f.quantity) AS units_sold, sum(f.total_price) AS revenue
    FROM clickhouse.work_mart.fact_sale AS f
    JOIN clickhouse.work_mart.dim_supplier AS s ON s.email = f.supplier_email
    GROUP BY s.name, s.email, s.country
),
ranked AS (
    SELECT *, row_number() OVER (ORDER BY revenue DESC, supplier_email) AS position
    FROM suppliers
),
supplier_products AS (
    SELECT DISTINCT supplier_email, source_file, product_id FROM clickhouse.work_mart.fact_sale
),
prices AS (
    SELECT supplier_email, round(avg(p.price), 2) AS avg_product_price
    FROM supplier_products
    JOIN clickhouse.work_mart.dim_product AS p USING (source_file, product_id)
    GROUP BY supplier_email
)
SELECT 'top_by_revenue' AS section, position, supplier, supplier_email, country,
       sale_count, units_sold, revenue, NULL AS avg_product_price
FROM ranked WHERE position <= 5
UNION ALL
SELECT 'average_product_price', NULL, supplier, supplier_email, country,
       NULL, NULL, NULL, avg_product_price
FROM prices JOIN suppliers USING (supplier_email)
UNION ALL
SELECT 'sales_by_country', NULL, NULL, NULL, country,
       sum(sale_count), sum(units_sold), sum(revenue), NULL
FROM suppliers GROUP BY country
