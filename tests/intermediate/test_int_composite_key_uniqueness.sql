
WITH order_line_duplicates AS (

    SELECT
        'int_order_details' AS model_name,
        TO_VARCHAR(order_key) AS key_1,
        TO_VARCHAR(line_number) AS key_2,
        COUNT(*) AS duplicate_count

    FROM {{ ref('int_order_details') }}

    GROUP BY
        order_key,
        line_number

    HAVING COUNT(*) > 1

),

product_supply_duplicates AS (

    SELECT
        'int_product_supply' AS model_name,
        TO_VARCHAR(part_key) AS key_1,
        TO_VARCHAR(supplier_key) AS key_2,
        COUNT(*) AS duplicate_count

    FROM {{ ref('int_product_supply') }}

    GROUP BY
        part_key,
        supplier_key

    HAVING COUNT(*) > 1

)

SELECT *
FROM order_line_duplicates

UNION ALL

SELECT *
FROM product_supply_duplicates
