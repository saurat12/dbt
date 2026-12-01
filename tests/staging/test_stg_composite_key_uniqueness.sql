
WITH lineitem_duplicates AS (

    SELECT
        'stg_lineitem' AS model_name,
        TO_VARCHAR(order_key) AS key_1,
        TO_VARCHAR(line_number) AS key_2,
        COUNT(*) AS record_count

    FROM {{ ref('stg_lineitem') }}

    GROUP BY
        order_key,
        line_number

    HAVING COUNT(*) > 1

),

partsupp_duplicates AS (

    SELECT
        'stg_partsupp' AS model_name,
        TO_VARCHAR(part_key) AS key_1,
        TO_VARCHAR(supplier_key) AS key_2,
        COUNT(*) AS record_count

    FROM {{ ref('stg_partsupp') }}

    GROUP BY
        part_key,
        supplier_key

    HAVING COUNT(*) > 1

)

SELECT *
FROM lineitem_duplicates

UNION ALL

SELECT *
FROM partsupp_duplicates
