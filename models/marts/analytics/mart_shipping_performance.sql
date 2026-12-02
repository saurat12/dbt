
{{ config(materialized='table') }}

WITH shipping_aggregations AS (

    SELECT
        DATE_TRUNC('month', receipt_date)::DATE
            AS month_start_date,

        shipping_mode,

        COUNT(*) AS finished_line_count,

        SUM(quantity)
            AS total_quantity,

        SUM(IFF(meets_commit_date = TRUE, 1, 0))
            AS on_time_line_count,

        SUM(IFF(meets_commit_date = FALSE, 1, 0))
            AS late_line_count,

        SUM(IFF(meets_commit_date IS NULL, 1, 0))
            AS unclassified_line_count,

        SUM(shipping_lead_days)
            AS total_shipping_lead_days,

        COUNT(shipping_lead_days)
            AS shipping_lead_observation_count,

        SUM(transit_days)
            AS total_transit_days,

        COUNT(transit_days)
            AS transit_observation_count,

        SUM(delivery_lead_days)
            AS total_delivery_lead_days,

        COUNT(delivery_lead_days)
            AS delivery_lead_observation_count,

        SUM(IFF(
            meets_commit_date = FALSE,
            delay_days,
            NULL
        )) AS total_late_delay_days,

        MAX(delay_days)
            AS maximum_delay_days,

        SUM(IFF(is_returned, 1, 0))
            AS returned_line_count

    FROM {{ ref('fct_sales') }}

    WHERE is_finished = TRUE

    GROUP BY
        DATE_TRUNC('month', receipt_date)::DATE,
        shipping_mode

)

SELECT
    month_start_date,

    YEAR(month_start_date)
        AS calendar_year,

    MONTH(month_start_date)
        AS calendar_month,

    shipping_mode,

    finished_line_count,
    total_quantity,

    on_time_line_count,
    late_line_count,
    unclassified_line_count,

    {{ retail_iq_safe_divide(
        'on_time_line_count',
        'on_time_line_count + late_line_count'
    ) }} AS on_time_delivery_rate,

    {{ retail_iq_safe_divide(
        'late_line_count',
        'on_time_line_count + late_line_count'
    ) }} AS late_delivery_rate,

    total_shipping_lead_days,
    shipping_lead_observation_count,

    {{ retail_iq_safe_divide(
        'total_shipping_lead_days',
        'shipping_lead_observation_count'
    ) }} AS average_shipping_lead_days,

    total_transit_days,
    transit_observation_count,

    {{ retail_iq_safe_divide(
        'total_transit_days',
        'transit_observation_count'
    ) }} AS average_transit_days,

    total_delivery_lead_days,
    delivery_lead_observation_count,

    {{ retail_iq_safe_divide(
        'total_delivery_lead_days',
        'delivery_lead_observation_count'
    ) }} AS average_delivery_lead_days,

    total_late_delay_days,

    {{ retail_iq_safe_divide(
        'total_late_delay_days',
        'late_line_count'
    ) }} AS average_late_delay_days,

    maximum_delay_days,

    returned_line_count,

    {{ retail_iq_safe_divide(
        'returned_line_count',
        'finished_line_count'
    ) }} AS returned_line_rate

FROM shipping_aggregations
