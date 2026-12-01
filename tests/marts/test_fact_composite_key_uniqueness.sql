
WITH sales_duplicates AS (

    SELECT
        'fct_sales' AS model_name,
        TO_VARCHAR(order_key) AS key_1,
        TO_VARCHAR(line_number) AS key_2,
        COUNT(*) AS duplicate_count

    FROM {{ ref('fct_sales') }}

    GROUP BY
        order_key,
        line_number

    HAVING COUNT(*) > 1

),

supply_duplicates AS (

    SELECT
        'fct_product_supply' AS model_name,
        TO_VARCHAR(part_key) AS key_1,
        TO_VARCHAR(supplier_key) AS key_2,
        COUNT(*) AS duplicate_count

    FROM {{ ref('fct_product_supply') }}

    GROUP BY
        part_key,
        supplier_key

    HAVING COUNT(*) > 1

)

SELECT *
FROM sales_duplicates

UNION ALL

SELECT *
FROM supply_duplicates
