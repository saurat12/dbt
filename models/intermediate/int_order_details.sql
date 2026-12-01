
{{ config(materialized='view') }}

WITH lineitems AS (

    SELECT *
    FROM {{ ref('stg_lineitem') }}

),

orders AS (

    SELECT *
    FROM {{ ref('stg_orders') }}

),

product_supply AS (

    SELECT *
    FROM {{ ref('stg_partsupp') }}

),

enriched AS (

    SELECT
        l.order_key,
        l.line_number,
        o.customer_key,
        l.part_key,
        l.supplier_key,

        o.order_date,
        l.ship_date,
        l.commit_date,
        l.receipt_date,

        o.order_status,
        o.order_priority,
        o.shipping_priority,

        l.line_status,
        l.return_flag,
        l.shipping_mode,
        l.shipping_instruction,

        l.quantity,
        l.extended_price,
        l.discount_rate,
        l.tax_rate,

        ps.supply_cost AS unit_supply_cost,

        l.line_comment

    FROM lineitems AS l

    LEFT JOIN orders AS o
        ON l.order_key = o.order_key

    LEFT JOIN product_supply AS ps
        ON l.part_key = ps.part_key
        AND l.supplier_key = ps.supplier_key

),

financial_calculations AS (

    SELECT
        *,

        extended_price
            AS gross_sales,

        TRUNC(
            extended_price * (1 - discount_rate),
            2
        ) AS net_sales,

        quantity * unit_supply_cost
            AS estimated_cogs

    FROM enriched

),

tax_calculations AS (

    SELECT
        *,

        gross_sales - net_sales
            AS discount_amount,

        TRUNC(
            net_sales * (1 + tax_rate),
            2
        ) AS total_sales_including_tax,

        net_sales - estimated_cogs
            AS estimated_gross_profit

    FROM financial_calculations

),

calculated_metrics AS (

    SELECT
        *,

        total_sales_including_tax - net_sales
            AS tax_amount,

        DATEDIFF('day', order_date, ship_date)
            AS shipping_lead_days,

        DATEDIFF('day', ship_date, receipt_date)
            AS transit_days,

        DATEDIFF('day', order_date, receipt_date)
            AS delivery_lead_days,

        DATEDIFF('day', commit_date, receipt_date)
            AS delivery_variance_days

    FROM tax_calculations

)

SELECT
    *,

    estimated_gross_profit / NULLIF(net_sales, 0)
        AS estimated_gross_margin_rate,

    CASE
        WHEN return_flag = 'R' THEN TRUE
        ELSE FALSE
    END AS is_returned,

    CASE
        WHEN line_status = 'F' THEN TRUE
        ELSE FALSE
    END AS is_finished,

    CASE
        WHEN receipt_date IS NULL
            OR commit_date IS NULL THEN NULL
        WHEN receipt_date <= commit_date THEN TRUE
        ELSE FALSE
    END AS meets_commit_date,

    CASE
        WHEN receipt_date IS NULL
            OR commit_date IS NULL THEN NULL
        WHEN receipt_date > commit_date
            THEN delivery_variance_days
        ELSE 0
    END AS delay_days

FROM calculated_metrics
