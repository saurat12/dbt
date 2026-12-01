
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

    a.order_line_count,
    a.distinct_product_count,
    a.distinct_supplier_count,
    a.total_quantity,

    a.gross_sales,
    a.total_discount_amount,
    a.net_sales,
    a.total_tax_amount,
    a.total_sales_including_tax,
    a.estimated_cogs,
    a.estimated_gross_profit,

    a.estimated_gross_profit / NULLIF(a.net_sales, 0)
        AS estimated_gross_margin_rate,

    a.returned_line_count,
    a.returned_quantity,
    a.returned_line_sales_value,

    a.finished_line_count,
    a.on_time_finished_line_count,
    a.late_finished_line_count,
    a.lines_with_missing_supply_cost,

    a.first_ship_date,
    a.last_ship_date,
    a.last_receipt_date,
    a.avg_finished_delivery_lead_days,
    a.max_finished_delay_days,

    a.total_sales_including_tax - o.order_total_price
        AS order_total_variance

FROM orders AS o

LEFT JOIN order_aggregations AS a
    ON o.order_key = a.order_key
