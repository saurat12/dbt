
{{ config(materialized='table') }}

WITH order_details AS (

    SELECT *
    FROM {{ ref('int_order_details') }}

),

customers AS (

    SELECT
        customer_key,
        nation_key

    FROM {{ ref('dim_customer') }}

),

suppliers AS (

    SELECT
        supplier_key,
        nation_key

    FROM {{ ref('dim_supplier') }}

)

SELECT
    -- Transaction identifiers

    o.order_key,
    o.line_number,

    -- Dimension keys

    o.customer_key,
    o.part_key,
    o.supplier_key,

    c.nation_key AS customer_nation_key,
    s.nation_key AS supplier_nation_key,

    -- Date dimension keys

    TO_NUMBER(TO_CHAR(o.order_date, 'YYYYMMDD'))
        AS order_date_key,

    TO_NUMBER(TO_CHAR(o.ship_date, 'YYYYMMDD'))
        AS ship_date_key,

    TO_NUMBER(TO_CHAR(o.commit_date, 'YYYYMMDD'))
        AS commit_date_key,

    TO_NUMBER(TO_CHAR(o.receipt_date, 'YYYYMMDD'))
        AS receipt_date_key,

    -- Transaction dates

    o.order_date,
    o.ship_date,
    o.commit_date,
    o.receipt_date,

    -- Order attributes

    o.order_status,
    o.order_priority,
    o.shipping_priority,
    o.line_status,
    o.return_flag,
    o.shipping_mode,
    o.shipping_instruction,

    -- Financial measures

    o.quantity,
    o.extended_price,
    o.discount_rate,
    o.tax_rate,
    o.unit_supply_cost,

    o.gross_sales,
    o.discount_amount,
    o.net_sales,
    o.tax_amount,
    o.total_sales_including_tax,

    o.estimated_cogs,
    o.estimated_gross_profit,
    o.estimated_gross_margin_rate,

    -- Shipping and fulfillment measures

    o.shipping_lead_days,
    o.transit_days,
    o.delivery_lead_days,
    o.delivery_variance_days,
    o.delay_days,

    -- Business indicators

    o.is_returned,
    o.is_finished,
    o.meets_commit_date

FROM order_details AS o

LEFT JOIN customers AS c
    ON o.customer_key = c.customer_key

LEFT JOIN suppliers AS s
    ON o.supplier_key = s.supplier_key
