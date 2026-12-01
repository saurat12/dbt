
WITH source_dates AS (

    SELECT
        MIN(order_date) AS min_date,
        MAX(order_date) AS max_date

    FROM {{ ref('stg_orders') }}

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

expected_boundaries AS (

    SELECT
        DATE_TRUNC('year', MIN(min_date))::DATE
            AS expected_start_date,

        LAST_DAY(MAX(max_date), 'year')::DATE
            AS expected_end_date

    FROM source_dates

),

actual_calendar AS (

    SELECT
        MIN(date_value) AS actual_start_date,
        MAX(date_value) AS actual_end_date,

        COUNT(*) AS actual_date_count,

        COUNT(DISTINCT date_value)
            AS unique_date_count,

        COUNT_IF(
            date_key IS NULL
            OR date_value IS NULL
            OR NOT EQUAL_NULL(
                date_key,
                TO_NUMBER(TO_CHAR(date_value, 'YYYYMMDD'))
            )
        ) AS invalid_date_keys

    FROM {{ ref('dim_date') }}

),

validation AS (

    SELECT
        e.expected_start_date,
        e.expected_end_date,

        a.actual_start_date,
        a.actual_end_date,

        DATEDIFF(
            'day',
            e.expected_start_date,
            e.expected_end_date
        ) + 1 AS expected_date_count,

        a.actual_date_count,
        a.unique_date_count,

        COALESCE(a.invalid_date_keys, 0)
            AS invalid_date_keys

    FROM expected_boundaries AS e

    CROSS JOIN actual_calendar AS a

)

SELECT
    *

FROM validation

WHERE expected_start_date IS NULL

    OR expected_end_date IS NULL

    OR NOT EQUAL_NULL(
        expected_start_date,
        actual_start_date
    )

    OR NOT EQUAL_NULL(
        expected_end_date,
        actual_end_date
    )

    OR NOT EQUAL_NULL(
        expected_date_count,
        actual_date_count
    )

    OR NOT EQUAL_NULL(
        actual_date_count,
        unique_date_count
    )

    OR invalid_date_keys <> 0
