WITH orders AS (
    SELECT * FROM {{ ref('staging_orders') }}
),
order_details AS (
    SELECT * FROM {{ ref('staging_order_details') }}
),
products AS (
    SELECT * FROM {{ ref('staging_products') }}
),
categories AS (
    SELECT * FROM {{ ref('staging_categories') }}
),
joined AS (
    SELECT
        o.order_id
        ,o.customer_id
        ,o.employee_id
        ,o.order_date
        ,od.product_id
        ,p.product_name
        ,p.category_id
        ,c.category_name
        ,od.unit_price
        ,od.quantity
        ,od.discount
    FROM order_details od
    JOIN orders o ON od.order_id = o.order_id
    LEFT JOIN products p ON od.product_id = p.product_id
    LEFT JOIN categories c ON p.category_id = c.category_id
),
add_metrics AS (
    SELECT *
        ,ROUND(unit_price * quantity * (1 - discount), 2) AS revenue      -- business rule for revenue
        ,DATE_PART('year', order_date)::INTEGER AS order_year
        ,DATE_PART('month', order_date)::INTEGER AS order_month
    FROM joined
)
SELECT * FROM add_metrics
