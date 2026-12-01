
WITH sales_aggregated AS (

    SELECT
        order_key,

        COUNT(*) AS order_line_count,

        SUM(quantity) AS total_quantity,

        SUM(gross_sales) AS gross_sales,

        SUM(discount_amount) AS total_discount_amount,

        SUM(net_sales) AS net_sales,

        SUM(tax_amount) AS total_tax_amount,

        SUM(total_sales_including_tax)
            AS total_sales_including_tax,

        SUM(estimated_cogs) AS estimated_cogs,

        SUM(estimated_gross_profit)
            AS estimated_gross_profit,

        SUM(IFF(is_returned, 1, 0))
            AS returned_line_count,

        SUM(IFF(is_returned, quantity, 0))
            AS returned_quantity,

        SUM(IFF(is_returned, net_sales, 0))
            AS returned_line_sales_value,

        SUM(IFF(is_finished, 1, 0))
            AS finished_line_count,

        SUM(IFF(
            is_finished AND meets_commit_date = TRUE,
            1,
            0
        )) AS on_time_finished_line_count,

        SUM(IFF(
            is_finished AND meets_commit_date = FALSE,
            1,
            0
        )) AS late_finished_line_count

    FROM {{ ref('fct_sales') }}

    GROUP BY order_key

),

reconciliation AS (

    SELECT
        COALESCE(s.order_key, o.order_key)
            AS order_key,

        CASE

            WHEN s.order_key IS NULL
                THEN 'MISSING_SALES_ORDER'

            WHEN o.order_key IS NULL
                THEN 'MISSING_ORDER_FACT'

            WHEN NOT EQUAL_NULL(
                s.order_line_count,
                o.order_line_count
            )
                THEN 'ORDER_LINE_COUNT_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.total_quantity,
                o.total_quantity
            )
                THEN 'QUANTITY_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.gross_sales,
                o.gross_sales
            )
                THEN 'GROSS_SALES_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.total_discount_amount,
                o.total_discount_amount
            )
                THEN 'DISCOUNT_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.net_sales,
                o.net_sales
            )
                THEN 'NET_SALES_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.total_tax_amount,
                o.total_tax_amount
            )
                THEN 'TAX_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.total_sales_including_tax,
                o.total_sales_including_tax
            )
                THEN 'TOTAL_SALES_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.estimated_cogs,
                o.estimated_cogs
            )
                THEN 'COGS_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.estimated_gross_profit,
                o.estimated_gross_profit
            )
                THEN 'GROSS_PROFIT_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.returned_line_count,
                o.returned_line_count
            )
                THEN 'RETURNED_LINE_COUNT_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.returned_quantity,
                o.returned_quantity
            )
                THEN 'RETURNED_QUANTITY_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.returned_line_sales_value,
                o.returned_line_sales_value
            )
                THEN 'RETURNED_SALES_VALUE_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.finished_line_count,
                o.finished_line_count
            )
                THEN 'FINISHED_LINE_COUNT_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.on_time_finished_line_count,
                o.on_time_finished_line_count
            )
                THEN 'ON_TIME_LINE_COUNT_MISMATCH'

            WHEN NOT EQUAL_NULL(
                s.late_finished_line_count,
                o.late_finished_line_count
            )
                THEN 'LATE_LINE_COUNT_MISMATCH'

            WHEN NOT EQUAL_NULL(
                o.total_sales_including_tax,
                o.source_order_total_price
            )
                THEN 'SOURCE_ORDER_TOTAL_MISMATCH'

            WHEN NOT EQUAL_NULL(
                o.order_total_variance,
                0
            )
                THEN 'NON_ZERO_ORDER_VARIANCE'

        END AS validation_issue

    FROM sales_aggregated AS s

    FULL OUTER JOIN {{ ref('fct_orders') }} AS o
        ON s.order_key = o.order_key

)

SELECT
    order_key,
    validation_issue

FROM reconciliation

WHERE validation_issue IS NOT NULL
