
{{ config(materialized='table') }}

WITH reporting_date AS (

    SELECT
        MAX(order_date) AS analysis_date

    FROM {{ ref('fct_orders') }}

),

customer_aggregations AS (

    SELECT
        customer_key,

        COUNT(*) AS total_orders,

        SUM(order_line_count)
            AS total_order_lines,

        SUM(total_quantity)
            AS total_quantity,

        MIN(order_date)
            AS first_order_date,

        MAX(order_date)
            AS last_order_date,

        SUM(gross_sales)
            AS gross_sales,

        SUM(total_discount_amount)
            AS total_discount_amount,

        SUM(net_sales)
            AS lifetime_net_sales,

        SUM(estimated_cogs)
            AS estimated_cogs,

        SUM(estimated_gross_profit)
            AS lifetime_estimated_gross_profit,

        SUM(returned_line_count)
            AS returned_line_count,

        SUM(returned_quantity)
            AS returned_quantity,

        SUM(returned_line_sales_value)
            AS returned_line_sales_value

    FROM {{ ref('fct_orders') }}

    GROUP BY customer_key

)

SELECT
    c.customer_key,
    c.customer_name,
    c.market_segment,
    c.nation_key,
    c.nation_name,
    c.region_key,
    c.region_name,
    c.account_balance,

    r.analysis_date,

    a.first_order_date,
    a.last_order_date,

    DATEDIFF(
        'day',
        a.last_order_date,
        r.analysis_date
    ) AS recency_days,

    DATEDIFF(
        'day',
        a.first_order_date,
        a.last_order_date
    ) AS observed_customer_lifespan_days,

    COALESCE(a.total_orders, 0)
        AS total_orders,

    COALESCE(a.total_order_lines, 0)
        AS total_order_lines,

    COALESCE(a.total_quantity, 0)
        AS total_quantity,

    COALESCE(a.gross_sales, 0)
        AS gross_sales,

    COALESCE(a.total_discount_amount, 0)
        AS total_discount_amount,

    COALESCE(a.lifetime_net_sales, 0)
        AS lifetime_net_sales,

    COALESCE(a.estimated_cogs, 0)
        AS estimated_cogs,

    COALESCE(a.lifetime_estimated_gross_profit, 0)
        AS lifetime_estimated_gross_profit,

    a.lifetime_net_sales / NULLIF(a.total_orders, 0)
        AS average_order_value,

    a.lifetime_estimated_gross_profit
        / NULLIF(a.lifetime_net_sales, 0)
        AS estimated_gross_margin_rate,

    COALESCE(a.returned_line_count, 0)
        AS returned_line_count,

    COALESCE(a.returned_quantity, 0)
        AS returned_quantity,

    COALESCE(a.returned_line_sales_value, 0)
        AS returned_line_sales_value,

    a.returned_line_count / NULLIF(a.total_order_lines, 0)
        AS returned_line_rate,

    COALESCE(a.total_orders, 0) > 0
        AS has_order_history,

    COALESCE(a.total_orders, 0) > 1
        AS is_repeat_customer

FROM {{ ref('dim_customer') }} AS c

LEFT JOIN customer_aggregations AS a
    ON c.customer_key = a.customer_key

CROSS JOIN reporting_date AS r
