
WITH reconciliation AS (

    SELECT
        'int_customer_details' AS model_name,
        (SELECT COUNT(*) FROM {{ ref('stg_customer') }})
            AS source_count,
        (SELECT COUNT(*) FROM {{ ref('int_customer_details') }})
            AS model_count

    UNION ALL

    SELECT
        'int_supplier_details',
        (SELECT COUNT(*) FROM {{ ref('stg_supplier') }}),
        (SELECT COUNT(*) FROM {{ ref('int_supplier_details') }})

    UNION ALL

    SELECT
        'int_product_supply',
        (SELECT COUNT(*) FROM {{ ref('stg_partsupp') }}),
        (SELECT COUNT(*) FROM {{ ref('int_product_supply') }})

    UNION ALL

    SELECT
        'int_order_details',
        (SELECT COUNT(*) FROM {{ ref('stg_lineitem') }}),
        (SELECT COUNT(*) FROM {{ ref('int_order_details') }})

    UNION ALL

    SELECT
        'int_order_financials',
        (SELECT COUNT(*) FROM {{ ref('stg_orders') }}),
        (SELECT COUNT(*) FROM {{ ref('int_order_financials') }})

)

SELECT
    model_name,
    source_count,
    model_count,
    model_count - source_count AS row_difference

FROM reconciliation

WHERE source_count <> model_count
