
WITH sampled AS (

    SELECT order_number, item_sk

    FROM {{ ref('stg_catalog_returns') }}

    SAMPLE ROW (0.01)

)

SELECT
    order_number,
    item_sk,
    COUNT(*) AS duplicate_count

FROM sampled

WHERE order_number IS NOT NULL
  AND item_sk IS NOT NULL

GROUP BY order_number, item_sk

HAVING COUNT(*) > 1
