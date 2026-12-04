WITH source AS (
    SELECT *
    FROM {{ source('northwind_data', 'categories') }}
),
renamed AS (
    SELECT
        categoryid::INTEGER                                AS category_id
        ,categoryname::TEXT                                AS category_name
        ,description::TEXT                                 AS description
    FROM source
)
SELECT * FROM renamed
