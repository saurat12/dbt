
{{ config(materialized='table') }}

WITH daily_sales AS (

    SELECT
        order_date_key,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_key)
            AS distinct_customers,

        SUM(order_line_count)
            AS total_order_lines,

        SUM(total_quantity)
            AS total_quantity,

        SUM(gross_sales)
            AS gross_sales,

        SUM(total_discount_amount)
            AS total_discount_amount,

        SUM(net_sales)
            AS net_sales,

        SUM(total_tax_amount)
            AS total_tax_amount,

        SUM(total_sales_including_tax)
            AS total_sales_including_tax,

        SUM(estimated_cogs)
            AS estimated_cogs,

        SUM(estimated_gross_profit)
            AS estimated_gross_profit,

        SUM(returned_line_count)
            AS returned_line_count,

        SUM(returned_quantity)
            AS returned_quantity,

        SUM(returned_line_sales_value)
            AS returned_line_sales_value

    FROM {{ ref('fct_orders') }}

    GROUP BY order_date_key

)

SELECT
    d.date_key AS order_date_key,
    d.date_value AS order_date,
    d.calendar_year,
    d.calendar_quarter,
    d.calendar_month,
    d.month_name,
    d.year_month,
    d.year_month_key,

    s.total_orders,
    s.distinct_customers,
    s.total_order_lines,
    s.total_quantity,

    s.gross_sales,
    s.total_discount_amount,
    s.net_sales,
    s.total_tax_amount,
    s.total_sales_including_tax,
    s.estimated_cogs,
    s.estimated_gross_profit,

    s.net_sales / NULLIF(s.total_orders, 0)
        AS average_order_value,

    s.estimated_gross_profit / NULLIF(s.net_sales, 0)
        AS estimated_gross_margin_rate,

    s.total_discount_amount / NULLIF(s.gross_sales, 0)
        AS effective_discount_rate,

    s.returned_line_count,
    s.returned_quantity,
    s.returned_line_sales_value,

    s.returned_line_count / NULLIF(s.total_order_lines, 0)
        AS returned_line_rate

FROM daily_sales AS s

LEFT JOIN {{ ref('dim_date') }} AS d
    ON s.order_date_key = d.date_key
