
WITH reconciliation AS (

    SELECT
        'customer' AS model_name,
        (SELECT COUNT(*) FROM {{ source('tpch', 'customer') }})
            AS source_count,
        (SELECT COUNT(*) FROM {{ ref('stg_customer') }})
            AS staging_count

    UNION ALL

    SELECT
        'orders',
        (SELECT COUNT(*) FROM {{ source('tpch', 'orders') }}),
        (SELECT COUNT(*) FROM {{ ref('stg_orders') }})

    UNION ALL

    SELECT
        'lineitem',
        (SELECT COUNT(*) FROM {{ source('tpch', 'lineitem') }}),
        (SELECT COUNT(*) FROM {{ ref('stg_lineitem') }})

    UNION ALL

    SELECT
        'part',
        (SELECT COUNT(*) FROM {{ source('tpch', 'part') }}),
        (SELECT COUNT(*) FROM {{ ref('stg_part') }})

    UNION ALL

    SELECT
        'partsupp',
        (SELECT COUNT(*) FROM {{ source('tpch', 'partsupp') }}),
        (SELECT COUNT(*) FROM {{ ref('stg_partsupp') }})

    UNION ALL

    SELECT
        'supplier',
        (SELECT COUNT(*) FROM {{ source('tpch', 'supplier') }}),
        (SELECT COUNT(*) FROM {{ ref('stg_supplier') }})

    UNION ALL

    SELECT
        'nation',
        (SELECT COUNT(*) FROM {{ source('tpch', 'nation') }}),
        (SELECT COUNT(*) FROM {{ ref('stg_nation') }})

    UNION ALL

    SELECT
        'region',
        (SELECT COUNT(*) FROM {{ source('tpch', 'region') }}),
        (SELECT COUNT(*) FROM {{ ref('stg_region') }})

)

SELECT
    model_name,
    source_count,
    staging_count,
    source_count - staging_count AS record_difference

FROM reconciliation

WHERE source_count <> staging_count
