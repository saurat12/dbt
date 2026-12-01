
WITH date_validation AS (

    SELECT
        l.order_key,
        l.line_number,
        o.order_date,
        l.ship_date,
        l.commit_date,
        l.receipt_date,

        CASE
            WHEN l.ship_date < o.order_date
                THEN 'SHIP_BEFORE_ORDER'

            WHEN l.commit_date < o.order_date
                THEN 'COMMIT_BEFORE_ORDER'

            WHEN l.receipt_date < l.ship_date
                THEN 'RECEIPT_BEFORE_SHIPMENT'

        END AS validation_issue

    FROM {{ ref('stg_lineitem') }} AS l

    INNER JOIN {{ ref('stg_orders') }} AS o
        ON l.order_key = o.order_key

)

SELECT *
FROM date_validation
WHERE validation_issue IS NOT NULL
