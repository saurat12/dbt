
WITH reporting_date AS (

    SELECT MAX(order_date) AS analysis_date

    FROM {{ ref('fct_orders') }}

),

order_history AS (

    SELECT
        customer_key,
        COUNT(*) AS total_orders,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date,
        SUM(order_line_count) AS total_order_lines,
        SUM(total_quantity) AS total_quantity

    FROM {{ ref('fct_orders') }}

    GROUP BY customer_key

),

expected AS (

    SELECT
        c.customer_key,

        r.analysis_date,

        h.first_order_date,
        h.last_order_date,

        COALESCE(h.total_orders, 0)
            AS total_orders,

        COALESCE(h.total_order_lines, 0)
            AS total_order_lines,

        COALESCE(h.total_quantity, 0)
            AS total_quantity,

        DATEDIFF(
            'day',
            h.last_order_date,
            r.analysis_date
        ) AS recency_days,

        DATEDIFF(
            'day',
            h.first_order_date,
            h.last_order_date
        ) AS observed_customer_lifespan_days,

        COALESCE(h.total_orders, 0) > 0
            AS has_order_history,

        COALESCE(h.total_orders, 0) > 1
            AS is_repeat_customer

    FROM {{ ref('dim_customer') }} AS c

    LEFT JOIN order_history AS h
        ON c.customer_key = h.customer_key

    CROSS JOIN reporting_date AS r

),

actual AS (

    SELECT
        customer_key,
        analysis_date,
        first_order_date,
        last_order_date,
        total_orders,
        total_order_lines,
        total_quantity,
        recency_days,
        observed_customer_lifespan_days,
        has_order_history,
        is_repeat_customer

    FROM {{ ref('mart_customer_performance') }}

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
    'EXPECTED_CUSTOMER_MISMATCH' AS validation_issue,
    *

FROM missing_or_changed

UNION ALL

SELECT
    'ACTUAL_CUSTOMER_MISMATCH' AS validation_issue,
    *

FROM unexpected_or_changed
