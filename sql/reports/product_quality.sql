WITH sales_per_product AS (
    SELECT source_file, product_id, sum(quantity) AS units_sold
    FROM clickhouse.work_mart.fact_sale GROUP BY source_file, product_id
),
observations AS (
    SELECT source_file, product_id, p.name AS product, p.rating, p.review_count, s.units_sold
    FROM clickhouse.work_mart.dim_product AS p
    JOIN sales_per_product AS s USING (source_file, product_id)
),
ranked AS (
    SELECT *,
           dense_rank() OVER (ORDER BY rating DESC) AS highest_rank,
           dense_rank() OVER (ORDER BY rating ASC) AS lowest_rank,
           row_number() OVER (ORDER BY review_count DESC, source_file, product_id) AS reviews_rank
    FROM observations
)
SELECT 'highest_rating' AS section, highest_rank AS position, source_file, product_id, product,
       rating AS avg_rating, review_count, units_sold,
       NULL AS rated_products, NULL AS rating_sales_correlation
FROM ranked WHERE highest_rank = 1
UNION ALL
SELECT 'lowest_rating', lowest_rank, source_file, product_id, product, rating, review_count, units_sold, NULL, NULL
FROM ranked WHERE lowest_rank = 1
UNION ALL
SELECT 'top_by_reviews', reviews_rank, source_file, product_id, product, rating, review_count, units_sold, NULL, NULL
FROM ranked WHERE reviews_rank <= 10
UNION ALL
SELECT 'rating_sales_correlation', NULL, NULL, NULL, NULL, NULL, NULL, NULL, count(*),
       round(corr(rating, units_sold), 6)
FROM observations
