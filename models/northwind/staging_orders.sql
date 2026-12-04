WITH source AS (
    SELECT *
    FROM {{ source('northwind_data', 'orders') }}
),
renamed AS (
    SELECT
        orderid::INTEGER                                   AS order_id
        ,customerid::TEXT                                  AS customer_id
        ,employeeid::INTEGER                               AS employee_id
        ,NULLIF(orderdate::TEXT, 'NULL')::DATE             AS order_date
        ,NULLIF(requireddate::TEXT, 'NULL')::DATE          AS required_date
        ,NULLIF(shippeddate::TEXT, 'NULL')::DATE           AS shipped_date
        ,shipvia::TEXT::INTEGER                            AS ship_via
        ,NULLIF(freight::TEXT, 'NULL')::NUMERIC            AS freight
        ,shipcity::TEXT                                    AS ship_city
        ,shipcountry::TEXT                                 AS ship_country
    FROM source
)
SELECT * FROM renamed
