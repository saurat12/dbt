
{{ config(severity='warn') }}

WITH sampled AS (

    SELECT
        order_number,
        sold_date_sk,
        quantity,
        ext_sales_price,
        ext_wholesale_cost,
        net_paid,
        source_net_profit

    FROM {{ ref('stg_catalog_sales') }}

    SAMPLE ROW (0.01)

)

SELECT
    'MISSING_SOLD_DATE' AS issue,
    TO_VARCHAR(order_number) AS record_key

FROM sampled
WHERE sold_date_sk IS NULL

UNION ALL

SELECT
    'MISSING_QUANTITY',
    TO_VARCHAR(order_number)

FROM sampled
WHERE quantity IS NULL

UNION ALL

SELECT
    'MISSING_FINANCIAL_INPUTS',
    TO_VARCHAR(order_number)

FROM sampled

WHERE ext_sales_price IS NULL
   OR ext_wholesale_cost IS NULL
   OR net_paid IS NULL
   OR source_net_profit IS NULL
