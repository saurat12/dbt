
WITH expected_customer_sales AS (

    SELECT
        customer_key,
        SUM(net_sales) AS net_sales,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(estimated_gross_profit) AS estimated_gross_profit

    FROM {{ ref('fct_orders') }}

    GROUP BY customer_key

),

expected AS (

    SELECT
        'mart_sales_performance' AS model_name,
        TO_VARCHAR(order_date_key) AS entity_key,
        CAST(NULL AS DATE) AS reporting_period,
        SUM(net_sales) AS net_sales,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(estimated_gross_profit) AS estimated_gross_profit

    FROM {{ ref('fct_orders') }}

    GROUP BY order_date_key

    UNION ALL

    SELECT
        'mart_customer_performance',
        TO_VARCHAR(c.customer_key),
        CAST(NULL AS DATE),
        COALESCE(e.net_sales, 0),
        COALESCE(e.estimated_cogs, 0),
        COALESCE(e.estimated_gross_profit, 0)

    FROM {{ ref('dim_customer') }} AS c

    LEFT JOIN expected_customer_sales AS e
        ON c.customer_key = e.customer_key

    UNION ALL

    SELECT
        'mart_product_performance',
        TO_VARCHAR(part_key),
        DATE_TRUNC('month', order_date)::DATE,
        SUM(net_sales),
        SUM(estimated_cogs),
        SUM(estimated_gross_profit)

    FROM {{ ref('fct_sales') }}

    GROUP BY part_key, DATE_TRUNC('month', order_date)::DATE

    UNION ALL

    SELECT
        'mart_supplier_performance',
        TO_VARCHAR(supplier_key),
        DATE_TRUNC('month', order_date)::DATE,
        SUM(net_sales),
        SUM(estimated_cogs),
        SUM(estimated_gross_profit)

    FROM {{ ref('fct_sales') }}

    GROUP BY supplier_key, DATE_TRUNC('month', order_date)::DATE

),

actual AS (

    SELECT
        'mart_sales_performance' AS model_name,
        TO_VARCHAR(order_date_key) AS entity_key,
        CAST(NULL AS DATE) AS reporting_period,
        net_sales,
        estimated_cogs,
        estimated_gross_profit

    FROM {{ ref('mart_sales_performance') }}

    UNION ALL

    SELECT
        'mart_customer_performance',
        TO_VARCHAR(customer_key),
        CAST(NULL AS DATE),
        lifetime_net_sales,
        estimated_cogs,
        lifetime_estimated_gross_profit

    FROM {{ ref('mart_customer_performance') }}

    UNION ALL

    SELECT
        'mart_product_performance',
        TO_VARCHAR(part_key),
        month_start_date,
        net_sales,
        estimated_cogs,
        estimated_gross_profit

    FROM {{ ref('mart_product_performance') }}

    UNION ALL

    SELECT
        'mart_supplier_performance',
        TO_VARCHAR(supplier_key),
        month_start_date,
        net_sales,
        estimated_cogs,
        estimated_gross_profit

    FROM {{ ref('mart_supplier_performance') }}

),

reconciliation AS (

    SELECT
        COALESCE(e.model_name, a.model_name) AS model_name,
        COALESCE(e.entity_key, a.entity_key) AS entity_key,

        COALESCE(e.reporting_period, a.reporting_period)
            AS reporting_period,

        e.net_sales AS expected_net_sales,
        a.net_sales AS actual_net_sales,

        e.estimated_cogs AS expected_cogs,
        a.estimated_cogs AS actual_cogs,

        e.estimated_gross_profit AS expected_gross_profit,
        a.estimated_gross_profit AS actual_gross_profit,

        CASE
            WHEN e.model_name IS NULL
                THEN 'UNEXPECTED_MART_RECORD'

            WHEN a.model_name IS NULL
                THEN 'MISSING_MART_RECORD'

            WHEN NOT EQUAL_NULL(e.net_sales, a.net_sales)
                THEN 'NET_SALES_MISMATCH'

            WHEN NOT EQUAL_NULL(e.estimated_cogs, a.estimated_cogs)
                THEN 'COGS_MISMATCH'

            WHEN NOT EQUAL_NULL(
                e.estimated_gross_profit,
                a.estimated_gross_profit
            )
                THEN 'GROSS_PROFIT_MISMATCH'

        END AS validation_issue

    FROM expected AS e

    FULL OUTER JOIN actual AS a
        ON e.model_name = a.model_name
        AND e.entity_key = a.entity_key
        AND EQUAL_NULL(
            e.reporting_period,
            a.reporting_period
        )

)

SELECT *
FROM reconciliation
WHERE validation_issue IS NOT NULL
