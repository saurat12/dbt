
WITH lineitem_violations AS (

    SELECT
        'stg_lineitem' AS model_name,
        CONCAT(
            TO_VARCHAR(order_key),
            ':',
            TO_VARCHAR(line_number)
        ) AS record_key,

        CASE
            WHEN quantity <= 0
                THEN 'NON_POSITIVE_QUANTITY'

            WHEN extended_price < 0
                THEN 'NEGATIVE_EXTENDED_PRICE'

            WHEN discount_rate < 0
                 OR discount_rate > 1
                THEN 'INVALID_DISCOUNT_RATE'

            WHEN tax_rate < 0
                 OR tax_rate > 1
                THEN 'INVALID_TAX_RATE'

            WHEN line_number <= 0
                THEN 'INVALID_LINE_NUMBER'
        END AS validation_issue

    FROM {{ ref('stg_lineitem') }}

),

order_violations AS (

    SELECT
        'stg_orders' AS model_name,
        TO_VARCHAR(order_key) AS record_key,

        CASE
            WHEN order_total_price < 0
                THEN 'NEGATIVE_ORDER_TOTAL'

            WHEN shipping_priority < 0
                THEN 'NEGATIVE_SHIPPING_PRIORITY'
        END AS validation_issue

    FROM {{ ref('stg_orders') }}

),

part_violations AS (

    SELECT
        'stg_part' AS model_name,
        TO_VARCHAR(part_key) AS record_key,

        CASE
            WHEN retail_price < 0
                THEN 'NEGATIVE_RETAIL_PRICE'

            WHEN part_size <= 0
                THEN 'INVALID_PART_SIZE'
        END AS validation_issue

    FROM {{ ref('stg_part') }}

),

partsupp_violations AS (

    SELECT
        'stg_partsupp' AS model_name,

        CONCAT(
            TO_VARCHAR(part_key),
            ':',
            TO_VARCHAR(supplier_key)
        ) AS record_key,

        CASE
            WHEN available_quantity < 0
                THEN 'NEGATIVE_AVAILABLE_QUANTITY'

            WHEN supply_cost < 0
                THEN 'NEGATIVE_SUPPLY_COST'
        END AS validation_issue

    FROM {{ ref('stg_partsupp') }}

),

all_violations AS (

    SELECT * FROM lineitem_violations

    UNION ALL

    SELECT * FROM order_violations

    UNION ALL

    SELECT * FROM part_violations

    UNION ALL

    SELECT * FROM partsupp_violations

)

SELECT *
FROM all_violations
WHERE validation_issue IS NOT NULL
