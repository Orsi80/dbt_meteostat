WITH source AS (
    SELECT *
    FROM {{ source('northwind_data', 'order_details') }}
),
renamed AS (
    SELECT
        orderid::INTEGER                                   AS order_id
        ,productid::INTEGER                                AS product_id
        ,unitprice::TEXT::NUMERIC                          AS unit_price
        ,quantity::TEXT::NUMERIC::INTEGER                  AS quantity
        ,discount::TEXT::NUMERIC                           AS discount
    FROM source
)
SELECT * FROM renamed
