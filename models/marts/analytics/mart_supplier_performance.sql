
{{ config(materialized='table') }}

WITH supplier_aggregations AS (

    SELECT
        supplier_key,

        DATE_TRUNC('month', order_date)::DATE
            AS month_start_date,

        COUNT(*) AS total_order_lines,

        COUNT(DISTINCT order_key)
            AS distinct_orders,

        COUNT(DISTINCT part_key)
            AS distinct_products,

        SUM(quantity)
            AS total_quantity,

        SUM(net_sales)
            AS net_sales,

        SUM(estimated_cogs)
            AS estimated_cogs,

        SUM(estimated_gross_profit)
            AS estimated_gross_profit,

        SUM(IFF(is_returned, 1, 0))
            AS returned_line_count,

        SUM(IFF(is_finished, 1, 0))
            AS finished_line_count,

        SUM(IFF(
            is_finished AND meets_commit_date = TRUE,
            1, 0
        )) AS on_time_finished_line_count,

        SUM(IFF(
            is_finished AND meets_commit_date = FALSE,
            1, 0
        )) AS late_finished_line_count,

        SUM(IFF(
            is_finished AND delivery_lead_days IS NOT NULL,
            1, 0
        )) AS delivery_lead_observation_count,

        SUM(IFF(is_finished, delivery_lead_days, NULL))
            AS total_finished_delivery_lead_days,

        SUM(IFF(
            is_finished AND meets_commit_date = FALSE,
            delay_days,
            NULL
        )) AS total_late_delay_days

    FROM {{ ref('fct_sales') }}

    GROUP BY
        supplier_key,
        DATE_TRUNC('month', order_date)::DATE

)

SELECT
    a.supplier_key,

    s.supplier_name,
    s.nation_key,
    s.nation_name,
    s.region_key,
    s.region_name,

    a.month_start_date,

    YEAR(a.month_start_date)
        AS calendar_year,

    MONTH(a.month_start_date)
        AS calendar_month,

    a.total_order_lines,
    a.distinct_orders,
    a.distinct_products,
    a.total_quantity,

    a.net_sales,
    a.estimated_cogs,
    a.estimated_gross_profit,

    {{ retail_iq_safe_divide(
        'a.estimated_gross_profit',
        'a.net_sales'
    ) }} AS estimated_gross_margin_rate,

    {{ retail_iq_safe_divide(
        'a.estimated_cogs',
        'a.total_quantity'
    ) }} AS weighted_average_unit_supply_cost,

    a.returned_line_count,

    {{ retail_iq_safe_divide(
        'a.returned_line_count',
        'a.total_order_lines'
    ) }} AS returned_line_rate,

    a.finished_line_count,
    a.on_time_finished_line_count,
    a.late_finished_line_count,

    {{ retail_iq_safe_divide(
        'a.on_time_finished_line_count',
        'a.on_time_finished_line_count
         + a.late_finished_line_count'
    ) }} AS on_time_delivery_rate,

    a.delivery_lead_observation_count,
    a.total_finished_delivery_lead_days,
    a.total_late_delay_days,

    {{ retail_iq_safe_divide(
        'a.total_finished_delivery_lead_days',
        'a.delivery_lead_observation_count'
    ) }} AS average_finished_delivery_lead_days,

    {{ retail_iq_safe_divide(
        'a.total_late_delay_days',
        'a.late_finished_line_count'
    ) }} AS average_late_delay_days

FROM supplier_aggregations AS a

LEFT JOIN {{ ref('dim_supplier') }} AS s
    ON a.supplier_key = s.supplier_key
