
WITH expected AS (

    SELECT
        DATE_TRUNC('month', receipt_date)::DATE
            AS month_start_date,

        shipping_mode,

        COUNT(*) AS finished_line_count,
        SUM(quantity) AS total_quantity,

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

        MAX(delay_days) AS maximum_delay_days,

        SUM(IFF(is_returned, 1, 0))
            AS returned_line_count

    FROM {{ ref('fct_sales') }}

    WHERE is_finished = TRUE

    GROUP BY
        DATE_TRUNC('month', receipt_date)::DATE,
        shipping_mode

),

actual AS (

    SELECT
        month_start_date,
        shipping_mode,
        finished_line_count,
        total_quantity,
        on_time_line_count,
        late_line_count,
        unclassified_line_count,
        total_shipping_lead_days,
        shipping_lead_observation_count,
        total_transit_days,
        transit_observation_count,
        total_delivery_lead_days,
        delivery_lead_observation_count,
        total_late_delay_days,
        maximum_delay_days,
        returned_line_count

    FROM {{ ref('mart_shipping_performance') }}

),

missing_or_changed AS (

    SELECT * FROM expected
    MINUS
    SELECT * FROM actual

),

unexpected_or_changed AS (

    SELECT * FROM actual
    MINUS
    SELECT * FROM expected

)

SELECT
    'EXPECTED_RECORD_MISMATCH' AS validation_issue,
    *

FROM missing_or_changed

UNION ALL

SELECT
    'ACTUAL_RECORD_MISMATCH' AS validation_issue,
    *

FROM unexpected_or_changed
