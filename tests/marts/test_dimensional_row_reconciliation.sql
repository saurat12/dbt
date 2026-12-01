
WITH reconciliation AS (

    SELECT
        'dim_customer' AS model_name,
        (SELECT COUNT(*) FROM {{ ref('int_customer_details') }})
            AS expected_count,
        (SELECT COUNT(*) FROM {{ ref('dim_customer') }})
            AS actual_count

    UNION ALL

    SELECT
        'dim_product',
        (SELECT COUNT(*) FROM {{ ref('stg_part') }}),
        (SELECT COUNT(*) FROM {{ ref('dim_product') }})

    UNION ALL

    SELECT
        'dim_supplier',
        (SELECT COUNT(*) FROM {{ ref('int_supplier_details') }}),
        (SELECT COUNT(*) FROM {{ ref('dim_supplier') }})

    UNION ALL

    SELECT
        'dim_geography',
        (SELECT COUNT(*) FROM {{ ref('stg_nation') }}),
        (SELECT COUNT(*) FROM {{ ref('dim_geography') }})

    UNION ALL

    SELECT
        'fct_sales',
        (SELECT COUNT(*) FROM {{ ref('int_order_details') }}),
        (SELECT COUNT(*) FROM {{ ref('fct_sales') }})

    UNION ALL

    SELECT
        'fct_orders',
        (SELECT COUNT(*) FROM {{ ref('int_order_financials') }}),
        (SELECT COUNT(*) FROM {{ ref('fct_orders') }})

    UNION ALL

    SELECT
        'fct_product_supply',
        (SELECT COUNT(*) FROM {{ ref('int_product_supply') }}),
        (SELECT COUNT(*) FROM {{ ref('fct_product_supply') }})

)

SELECT
    model_name,
    expected_count,
    actual_count,
    actual_count - expected_count AS row_difference

FROM reconciliation

WHERE expected_count <> actual_count
