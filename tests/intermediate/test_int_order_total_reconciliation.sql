
SELECT
    o.order_key,
    o.order_total_price AS source_order_total_price,
    f.total_sales_including_tax AS calculated_order_total,

    f.total_sales_including_tax - o.order_total_price
        AS order_total_variance

FROM {{ ref('stg_orders') }} AS o

FULL OUTER JOIN {{ ref('int_order_financials') }} AS f
    ON o.order_key = f.order_key

WHERE o.order_key IS NULL

    OR f.order_key IS NULL

    OR o.order_total_price IS NULL

    OR f.total_sales_including_tax IS NULL

    OR NOT EQUAL_NULL(
        o.order_total_price,
        f.total_sales_including_tax
    )
