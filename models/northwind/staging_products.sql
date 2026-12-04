WITH source AS (
    SELECT *
    FROM {{ source('northwind_data', 'products') }}
),
renamed AS (
    SELECT
        productid::TEXT::INTEGER                           AS product_id
        ,productname::TEXT                                 AS product_name
        ,supplierid::TEXT::INTEGER                         AS supplier_id
        ,categoryid::TEXT::INTEGER                         AS category_id
        ,unitprice::TEXT::NUMERIC                          AS unit_price
        ,discontinued::TEXT IN ('1', 'true', 't')          AS is_discontinued
    FROM source
)
SELECT * FROM renamed
