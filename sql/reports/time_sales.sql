WITH dated_sales AS (
    SELECT d.sale_year, d.sale_month, f.quantity, f.total_price
    FROM clickhouse.work_mart.fact_sale AS f
    JOIN clickhouse.work_mart.dim_date AS d USING (sale_date)
),
periods AS (
    SELECT 'monthly' AS section, sale_year, sale_month, count(*) AS sale_count,
           sum(quantity) AS units_sold, sum(total_price) AS revenue,
           round(avg(total_price), 2) AS avg_order_value, round(avg(quantity), 2) AS avg_order_units
    FROM dated_sales GROUP BY sale_year, sale_month
    UNION ALL
    SELECT 'yearly', sale_year, NULL, count(*), sum(quantity), sum(total_price),
           round(avg(total_price), 2), round(avg(quantity), 2)
    FROM dated_sales GROUP BY sale_year
),
comparison AS (
    SELECT *, lag(revenue) OVER (PARTITION BY section ORDER BY sale_year, sale_month) AS previous_revenue
    FROM periods
)
SELECT *, revenue - previous_revenue AS revenue_change,
       round(100 * CAST(revenue - previous_revenue AS double) / nullif(previous_revenue, 0), 2) AS revenue_change_pct
FROM comparison
