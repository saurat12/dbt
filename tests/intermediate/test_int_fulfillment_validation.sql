
WITH line_violations AS (

    SELECT
        'int_order_details' AS model_name,
        order_key,
        line_number,

        CASE

            WHEN shipping_lead_days < 0
                THEN 'NEGATIVE_SHIPPING_LEAD_TIME'

            WHEN transit_days < 0
                THEN 'NEGATIVE_TRANSIT_TIME'

            WHEN delivery_lead_days < 0
                THEN 'NEGATIVE_DELIVERY_LEAD_TIME'

            WHEN delay_days < 0
                THEN 'NEGATIVE_DELAY'

            WHEN NOT EQUAL_NULL(
                delivery_lead_days,
                shipping_lead_days + transit_days
            )
                THEN 'DELIVERY_LEAD_TIME_MISMATCH'

            WHEN NOT EQUAL_NULL(
                meets_commit_date,
                receipt_date <= commit_date
            )
                THEN 'INVALID_DELIVERY_CLASSIFICATION'

            WHEN NOT EQUAL_NULL(
                delay_days,
                GREATEST(delivery_variance_days, 0)
            )
                THEN 'INVALID_DELAY_CALCULATION'

            WHEN NOT EQUAL_NULL(
                is_finished,
                line_status = 'F'
            )
                THEN 'INVALID_FINISHED_CLASSIFICATION'

            WHEN NOT EQUAL_NULL(
                is_returned,
                return_flag = 'R'
            )
                THEN 'INVALID_RETURN_CLASSIFICATION'

        END AS validation_issue

    FROM {{ ref('int_order_details') }}

),

order_violations AS (

    SELECT
        'int_order_financials' AS model_name,
        order_key,
        CAST(NULL AS NUMBER) AS line_number,

        CASE

            WHEN order_line_count <= 0
                THEN 'ORDER_WITHOUT_LINES'

            WHEN finished_line_count > order_line_count
                THEN 'INVALID_FINISHED_LINE_COUNT'

            WHEN returned_line_count > order_line_count
                THEN 'INVALID_RETURNED_LINE_COUNT'

            WHEN returned_quantity > total_quantity
                THEN 'INVALID_RETURNED_QUANTITY'

            WHEN NOT EQUAL_NULL(
                finished_line_count,
                on_time_finished_line_count
                    + late_finished_line_count
            )
                THEN 'FULFILLMENT_CLASSIFICATION_MISMATCH'

            WHEN lines_with_missing_supply_cost <> 0
                THEN 'MISSING_SUPPLY_COST'

        END AS validation_issue

    FROM {{ ref('int_order_financials') }}

)

SELECT *
FROM line_violations
WHERE validation_issue IS NOT NULL

UNION ALL

SELECT *
FROM order_violations
WHERE validation_issue IS NOT NULL
