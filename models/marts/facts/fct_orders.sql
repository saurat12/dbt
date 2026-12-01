
{{ config(materialized='table') }}

WITH order_financials AS (

    SELECT *
    FROM {{ ref('int_order_financials') }}

),

customers AS (

    SELECT
        customer_key,
        nation_key

    FROM {{ ref('dim_customer') }}

)

SELECT
    -- Transaction identifiers

    o.order_key,

    -- Dimension keys

    o.customer_key,

    c.nation_key AS customer_nation_key,

    TO_NUMBER(TO_CHAR(o.order_date, 'YYYYMMDD'))
        AS order_date_key,

    -- Order attributes

    o.order_date,
    o.order_status,
    o.order_priority,
    o.clerk,
    o.shipping_priority,

    -- Order volume measures

    o.order_line_count,
    o.distinct_product_count,
    o.distinct_supplier_count,
    o.total_quantity,

    -- Financial measures

    o.source_order_total_price,
    o.gross_sales,
    o.total_discount_amount,
    o.net_sales,
    o.total_tax_amount,
    o.total_sales_including_tax,

    o.estimated_cogs,
    o.estimated_gross_profit,
    o.estimated_gross_margin_rate,

    -- Return measures

    o.returned_line_count,
    o.returned_quantity,
    o.returned_line_sales_value,

    -- Fulfillment measures

    o.finished_line_count,
    o.on_time_finished_line_count,
    o.late_finished_line_count,

    o.first_ship_date,
    o.last_ship_date,
    o.last_receipt_date,
    o.avg_finished_delivery_lead_days,
    o.max_finished_delay_days,

    -- Data quality measures

    o.lines_with_missing_supply_cost,
    o.order_total_variance

FROM order_financials AS o

LEFT JOIN customers AS c
    ON o.customer_key = c.customer_key
