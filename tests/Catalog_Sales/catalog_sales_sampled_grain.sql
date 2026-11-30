
WITH sampled_sales AS (

    SELECT
        order_number,
        item_sk

    FROM {{ ref('stg_catalog_sales') }}

    SAMPLE ROW (0.01)

)

SELECT
    order_number,
    item_sk,
    COUNT(*) AS duplicate_count

FROM sampled_sales

GROUP BY
    order_number,
    item_sk

HAVING COUNT(*) > 1
