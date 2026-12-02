
{{ config(materialized='view') }}

WITH orders AS (

    SELECT *
    FROM {{ ref('stg_orders') }}

),

order_lines AS (

    SELECT *
    FROM {{ ref('int_order_details') }}

),

order_aggregations AS (

    SELECT
        order_key,

        COUNT(*) AS order_line_count,

        COUNT(DISTINCT part_key)
            AS distinct_product_count,

        COUNT(DISTINCT supplier_key)
            AS distinct_supplier_count,

        SUM(quantity)
            AS total_quantity,

        SUM(gross_sales)
            AS gross_sales,

        SUM(discount_amount)
            AS total_discount_amount,

        SUM(net_sales)
            AS net_sales,

        SUM(tax_amount)
            AS total_tax_amount,

        SUM(total_sales_including_tax)
            AS total_sales_including_tax,

        SUM(estimated_cogs)
            AS estimated_cogs,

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
        )) AS late_finished_line_count,

        SUM(IFF(unit_supply_cost IS NULL, 1, 0))
            AS lines_with_missing_supply_cost,

        MIN(ship_date)
            AS first_ship_date,

        MAX(ship_date)
            AS last_ship_date,

        MAX(receipt_date)
            AS last_receipt_date,

        AVG(IFF(is_finished, delivery_lead_days, NULL))
            AS avg_finished_delivery_lead_days,

        MAX(IFF(is_finished, delay_days, NULL))
            AS max_finished_delay_days

    FROM order_lines

    GROUP BY order_key

)

SELECT
    o.order_key,
    o.customer_key,
    o.order_date,
    o.order_status,
    o.order_priority,
    o.clerk,
    o.shipping_priority,

    o.order_total_price
        AS source_order_total_price,

    -- Order volume measures

    COALESCE(a.order_line_count, 0)
        AS order_line_count,

    COALESCE(a.distinct_product_count, 0)
        AS distinct_product_count,

    COALESCE(a.distinct_supplier_count, 0)
        AS distinct_supplier_count,

    COALESCE(a.total_quantity, 0)
        AS total_quantity,

    -- Financial measures

    COALESCE(a.gross_sales, 0)
        AS gross_sales,

    COALESCE(a.total_discount_amount, 0)
        AS total_discount_amount,

    COALESCE(a.net_sales, 0)
        AS net_sales,

    COALESCE(a.total_tax_amount, 0)
        AS total_tax_amount,

    COALESCE(a.total_sales_including_tax, 0)
        AS total_sales_including_tax,

    COALESCE(a.estimated_cogs, 0)
        AS estimated_cogs,

    COALESCE(a.estimated_gross_profit, 0)
        AS estimated_gross_profit,

    COALESCE(a.estimated_gross_profit, 0)
        / NULLIF(COALESCE(a.net_sales, 0), 0)
        AS estimated_gross_margin_rate,

    -- Return measures

    COALESCE(a.returned_line_count, 0)
        AS returned_line_count,

    COALESCE(a.returned_quantity, 0)
        AS returned_quantity,

    COALESCE(a.returned_line_sales_value, 0)
        AS returned_line_sales_value,

    -- Fulfillment measures

    COALESCE(a.finished_line_count, 0)
        AS finished_line_count,

    COALESCE(a.on_time_finished_line_count, 0)
        AS on_time_finished_line_count,

    COALESCE(a.late_finished_line_count, 0)
        AS late_finished_line_count,

    COALESCE(a.lines_with_missing_supply_cost, 0)
        AS lines_with_missing_supply_cost,

    -- Fulfillment dates and durations
    -- NULL is retained when no underlying line items exist.

    a.first_ship_date,
    a.last_ship_date,
    a.last_receipt_date,

    a.avg_finished_delivery_lead_days,
    a.max_finished_delay_days,

    -- Financial reconciliation

    COALESCE(a.total_sales_including_tax, 0)
        - o.order_total_price
        AS order_total_variance

FROM orders AS o

LEFT JOIN order_aggregations AS a
    ON o.order_key = a.order_key
