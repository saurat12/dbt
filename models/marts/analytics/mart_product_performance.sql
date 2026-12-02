
{{ config(materialized='table') }}

WITH product_sales AS (

    SELECT
        part_key,

        DATE_TRUNC('month', order_date)::DATE
            AS month_start_date,

        COUNT(*) AS total_order_lines,

        COUNT(DISTINCT order_key)
            AS distinct_orders,

        COUNT(DISTINCT customer_key)
            AS distinct_customers,

        SUM(quantity)
            AS total_quantity,

        SUM(gross_sales)
            AS gross_sales,

        SUM(discount_amount)
            AS total_discount_amount,

        SUM(net_sales)
            AS net_sales,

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

        SUM(IFF(estimated_gross_profit < 0, 1, 0))
            AS negative_profit_line_count

    FROM {{ ref('fct_sales') }}

    GROUP BY
        part_key,
        DATE_TRUNC('month', order_date)::DATE

)

SELECT
    s.part_key,

    p.part_name,
    p.manufacturer,
    p.brand,
    p.part_type,
    p.part_size,
    p.container,
    p.retail_price,

    s.month_start_date,

    YEAR(s.month_start_date)
        AS calendar_year,

    MONTH(s.month_start_date)
        AS calendar_month,

    s.total_order_lines,
    s.distinct_orders,
    s.distinct_customers,
    s.total_quantity,

    s.gross_sales,
    s.total_discount_amount,
    s.net_sales,
    s.estimated_cogs,
    s.estimated_gross_profit,

    {{ retail_iq_safe_divide(
        's.estimated_gross_profit',
        's.net_sales'
    ) }} AS estimated_gross_margin_rate,

    {{ retail_iq_safe_divide(
        's.net_sales',
        's.total_quantity'
    ) }} AS average_net_selling_price,

    s.returned_line_count,
    s.returned_quantity,
    s.returned_line_sales_value,

    {{ retail_iq_safe_divide(
        's.returned_line_count',
        's.total_order_lines'
    ) }} AS returned_line_rate,

    s.negative_profit_line_count,

    {{ retail_iq_safe_divide(
        's.negative_profit_line_count',
        's.total_order_lines'
    ) }} AS negative_profit_line_rate

FROM product_sales AS s

LEFT JOIN {{ ref('dim_product') }} AS p
    ON s.part_key = p.part_key
