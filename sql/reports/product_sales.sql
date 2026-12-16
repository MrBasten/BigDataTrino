WITH sold AS (
    SELECT source_file, product_id, p.name AS product, p.category, f.quantity, f.total_price
    FROM clickhouse.work_mart.fact_sale AS f
    JOIN clickhouse.work_mart.dim_product AS p USING (source_file, product_id)
),
product_totals AS (
    SELECT source_file, product_id, product, category, count(*) AS sale_count, sum(quantity) AS units_sold,
           sum(total_price) AS revenue
    FROM sold
    GROUP BY source_file, product_id, product, category
),
ranked AS (
    SELECT *, row_number() OVER (ORDER BY units_sold DESC, source_file, product_id) AS position
    FROM product_totals
),
categories AS (
    SELECT category, count(*) AS sale_count, sum(quantity) AS units_sold,
           sum(total_price) AS revenue
    FROM sold
    GROUP BY category
),
ratings AS (
    SELECT source_file, product_id, name AS product, category,
           CAST(rating AS decimal(12, 2)) AS avg_rating, review_count
    FROM clickhouse.work_mart.dim_product
)
SELECT 'top_by_units' AS section, position, source_file, product_id, product, category,
       sale_count, units_sold, revenue, NULL AS avg_rating, NULL AS review_count
FROM ranked WHERE position <= 10
UNION ALL
SELECT 'category_revenue', NULL, NULL, NULL, NULL, category, sale_count, units_sold, revenue, NULL, NULL
FROM categories
UNION ALL
SELECT 'ratings_and_reviews', NULL, source_file, product_id, product, category, NULL, NULL, NULL, avg_rating, review_count
FROM ratings
