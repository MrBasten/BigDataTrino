SELECT throwIf(
    (SELECT count() FROM product_sales WHERE section = 'top_by_units' AND units_sold = 10) != 10
    OR (SELECT uniqExact(tuple(source_file, product_id)) FROM product_sales WHERE section = 'ratings_and_reviews') != 10000
    OR (SELECT sum(revenue) FROM product_sales WHERE section = 'category_revenue')
        != toDecimal64('2529852.12', 2)
    OR (SELECT count() FROM product_sales WHERE section = 'ratings_and_reviews') != 10000
    OR (SELECT sum(review_count) FROM product_sales WHERE section = 'ratings_and_reviews') != 5011895
    OR (SELECT count() FROM customer_sales WHERE section = 'top_by_spend') != 10
    OR (SELECT sum(customer_count) FROM customer_sales WHERE section = 'customers_by_country') != 10000
    OR (SELECT count() FROM customer_sales WHERE section = 'average_check') != 10000
    OR (SELECT count() FROM time_sales WHERE section = 'monthly') != 12
    OR (SELECT count() FROM time_sales WHERE section = 'yearly') != 1
    OR (SELECT sum(sale_count) FROM time_sales WHERE section = 'monthly') != 10000
    OR (SELECT sum(units_sold) FROM time_sales WHERE section = 'monthly') != 54623
    OR (SELECT sum(revenue) FROM time_sales WHERE section = 'yearly') != toDecimal64('2529852.12', 2)
    OR (SELECT count() FROM store_sales WHERE section = 'top_by_revenue') != 5
    OR (SELECT count() FROM store_sales WHERE section = 'average_check') != 10000
    OR (SELECT sum(sale_count) FROM store_sales WHERE section = 'sales_by_city') != 10000
    OR (SELECT sum(revenue) FROM store_sales WHERE section = 'sales_by_country')
        != toDecimal64('2529852.12', 2)
    OR (SELECT count() FROM supplier_sales WHERE section = 'top_by_revenue') != 5
    OR (SELECT count() FROM supplier_sales WHERE section = 'average_product_price') != 10000
    OR (SELECT sum(revenue) FROM supplier_sales WHERE section = 'sales_by_country')
        != toDecimal64('2529852.12', 2)
    OR (SELECT count() FROM product_quality WHERE section = 'highest_rating' AND avg_rating = 5) != 135
    OR (SELECT count() FROM product_quality WHERE section = 'lowest_rating' AND avg_rating = 1) != 114
    OR (SELECT count() FROM product_quality WHERE section = 'top_by_reviews') != 10
    OR (SELECT count() FROM product_quality WHERE section = 'rating_sales_correlation'
        AND rated_products = 10000 AND abs(rating_sales_correlation - 0.001005) < 0.0000005) != 1,
    'Unexpected report counts or totals'
) AS report_check;
