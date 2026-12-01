
WITH product_duplicates AS (

    SELECT
        'mart_product_performance' AS model_name,
        TO_VARCHAR(part_key) AS entity_key,
        TO_VARCHAR(month_start_date) AS reporting_period,
        COUNT(*) AS duplicate_count

    FROM {{ ref('mart_product_performance') }}

    GROUP BY part_key, month_start_date

    HAVING COUNT(*) > 1

),

supplier_duplicates AS (

    SELECT
        'mart_supplier_performance' AS model_name,
        TO_VARCHAR(supplier_key) AS entity_key,
        TO_VARCHAR(month_start_date) AS reporting_period,
        COUNT(*) AS duplicate_count

    FROM {{ ref('mart_supplier_performance') }}

    GROUP BY supplier_key, month_start_date

    HAVING COUNT(*) > 1

),

shipping_duplicates AS (

    SELECT
        'mart_shipping_performance' AS model_name,
        shipping_mode AS entity_key,
        TO_VARCHAR(month_start_date) AS reporting_period,
        COUNT(*) AS duplicate_count

    FROM {{ ref('mart_shipping_performance') }}

    GROUP BY shipping_mode, month_start_date

    HAVING COUNT(*) > 1

)

SELECT * FROM product_duplicates

UNION ALL

SELECT * FROM supplier_duplicates

UNION ALL

SELECT * FROM shipping_duplicates
