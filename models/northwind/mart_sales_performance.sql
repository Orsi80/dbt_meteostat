WITH sales AS (
    SELECT * FROM {{ ref('prep_sales') }}
),
sales_performance AS (
    SELECT
        order_year
        ,order_month
        ,category_name
        ,ROUND(SUM(revenue), 2) AS total_revenue
        ,COUNT(DISTINCT order_id) AS total_orders
        ,ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2) AS avg_revenue_per_order
    FROM sales
    GROUP BY order_year, order_month, category_name
)
SELECT * FROM sales_performance
ORDER BY order_year, order_month, category_name
