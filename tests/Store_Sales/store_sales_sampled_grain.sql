
WITH sampled_sales AS (

    SELECT
        ticket_number,
        item_sk

    FROM {{ ref('stg_store_sales') }}

    SAMPLE ROW (0.01)

)

SELECT
    ticket_number,
    item_sk,
    COUNT(*) AS duplicate_count

FROM sampled_sales

GROUP BY
    ticket_number,
    item_sk

HAVING COUNT(*) > 1
