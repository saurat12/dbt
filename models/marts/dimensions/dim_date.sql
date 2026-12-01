
{{ config(materialized='table') }}

WITH sales_boundaries AS (

    SELECT
        MIN(order_date)::DATE AS first_order_date,
        MAX(order_date)::DATE AS last_order_date

    FROM {{ ref('stg_orders') }}

),

source_dates AS (

    SELECT
        first_order_date AS min_date,
        last_order_date AS max_date

    FROM sales_boundaries

    UNION ALL

    SELECT
        MIN(ship_date),
        MAX(ship_date)

    FROM {{ ref('stg_lineitem') }}

    UNION ALL

    SELECT
        MIN(commit_date),
        MAX(commit_date)

    FROM {{ ref('stg_lineitem') }}

    UNION ALL

    SELECT
        MIN(receipt_date),
        MAX(receipt_date)

    FROM {{ ref('stg_lineitem') }}

),

date_boundaries AS (

    SELECT
        DATE_TRUNC('year', MIN(min_date))::DATE
            AS start_date,

        LAST_DAY(MAX(max_date), 'year')::DATE
            AS end_date

    FROM source_dates

),

date_spine AS (

    SELECT
        DATEADD('day', f.value::INTEGER, b.start_date)::DATE
            AS date_value

    FROM date_boundaries AS b,

    LATERAL FLATTEN(

        INPUT => ARRAY_GENERATE_RANGE(
            0,
            DATEDIFF('day', b.start_date, b.end_date) + 1
        )

    ) AS f

)

SELECT

    -- Calendar identifiers

    TO_NUMBER(TO_CHAR(date_value, 'YYYYMMDD'))
        AS date_key,

    date_value,

    YEAR(date_value)
        AS calendar_year,

    QUARTER(date_value)
        AS calendar_quarter,

    CONCAT('Q', QUARTER(date_value))
        AS quarter_name,

    MONTH(date_value)
        AS calendar_month,

    TRIM(TO_CHAR(date_value, 'MMMM'))
        AS month_name,

    TO_CHAR(date_value, 'MON')
        AS month_short_name,

    TO_CHAR(date_value, 'YYYY-MM')
        AS year_month,

    YEAR(date_value) * 100 + MONTH(date_value)
        AS year_month_key,

    CONCAT(
        YEAR(date_value),
        '-Q',
        QUARTER(date_value)
    ) AS year_quarter,

    -- Week and day attributes

    WEEKISO(date_value)
        AS iso_week_number,

    YEAROFWEEKISO(date_value)
        AS iso_week_year,

    DAY(date_value)
        AS day_of_month,

    DAYOFYEAR(date_value)
        AS day_of_year,

    DAYOFWEEKISO(date_value)
        AS day_of_week,

    DAYNAME(date_value)
        AS day_name,

    DAYOFWEEKISO(date_value) IN (6, 7)
        AS is_weekend,

    -- Period boundaries

    DATEADD(
        'day',
        1 - DAYOFWEEKISO(date_value),
        date_value
    )::DATE AS week_start_date,

    DATEADD(
        'day',
        7 - DAYOFWEEKISO(date_value),
        date_value
    )::DATE AS week_end_date,

    DATE_TRUNC('month', date_value)::DATE
        AS month_start_date,

    LAST_DAY(date_value, 'month')
        AS month_end_date,

    DATE_TRUNC('quarter', date_value)::DATE
        AS quarter_start_date,

    LAST_DAY(date_value, 'quarter')
        AS quarter_end_date,

    DATE_TRUNC('year', date_value)::DATE
        AS year_start_date,

    LAST_DAY(date_value, 'year')
        AS year_end_date,

    -- Calendar period indicators

    date_value = LAST_DAY(date_value, 'month')
        AS is_month_end,

    date_value = LAST_DAY(date_value, 'quarter')
        AS is_quarter_end,

    date_value = LAST_DAY(date_value, 'year')
        AS is_year_end,

    -- Sales reporting completeness indicators

    COALESCE(
        date_value BETWEEN
            sb.first_order_date AND sb.last_order_date,
        FALSE
    ) AS is_within_sales_period,

    COALESCE(
        DATE_TRUNC('month', date_value)::DATE
            >= sb.first_order_date

        AND LAST_DAY(date_value, 'month')
            <= sb.last_order_date,

        FALSE
    ) AS is_complete_sales_month,

    COALESCE(
        DATE_TRUNC('quarter', date_value)::DATE
            >= sb.first_order_date

        AND LAST_DAY(date_value, 'quarter')
            <= sb.last_order_date,

        FALSE
    ) AS is_complete_sales_quarter,

    COALESCE(
        DATE_TRUNC('year', date_value)::DATE
            >= sb.first_order_date

        AND LAST_DAY(date_value, 'year')
            <= sb.last_order_date,

        FALSE
    ) AS is_complete_sales_year

FROM date_spine

CROSS JOIN sales_boundaries AS sb
