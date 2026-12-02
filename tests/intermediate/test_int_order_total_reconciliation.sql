
WITH reconciliation AS (

    SELECT
        COALESCE(o.order_key, f.order_key)
            AS order_key,

        CASE

            WHEN o.order_key IS NULL
                THEN 'MISSING_SOURCE_ORDER'

            WHEN f.order_key IS NULL
                THEN 'MISSING_FINANCIAL_ORDER'

            WHEN f.order_total_variance IS NULL
                THEN 'NULL_ORDER_TOTAL_VARIANCE'

            WHEN f.order_total_variance <> 0
                THEN 'ORDER_TOTAL_MISMATCH'

        END AS validation_issue

    FROM {{ ref('stg_orders') }} AS o

    FULL OUTER JOIN {{ ref('int_order_financials') }} AS f
        ON o.order_key = f.order_key

)

SELECT
    order_key,
    validation_issue

FROM reconciliation

WHERE validation_issue IS NOT NULL
