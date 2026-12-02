
SELECT
    order_key,
    order_total_variance

FROM {{ ref('int_order_financials') }}

WHERE order_total_variance <> 0
