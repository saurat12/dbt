
WITH validation AS (

    SELECT
        COALESCE(f.part_key, s.part_key)
            AS part_key,

        COALESCE(f.supplier_key, s.supplier_key)
            AS supplier_key,

        CASE

            WHEN f.part_key IS NULL
                THEN 'MISSING_FACT_RECORD'

            WHEN s.part_key IS NULL
                THEN 'MISSING_SOURCE_RECORD'

            WHEN f.available_quantity IS NULL
                THEN 'MISSING_AVAILABLE_QUANTITY'

            WHEN f.unit_supply_cost IS NULL
                THEN 'MISSING_SUPPLY_COST'

            WHEN f.available_quantity < 0
                THEN 'NEGATIVE_AVAILABLE_QUANTITY'

            WHEN f.unit_supply_cost < 0
                THEN 'NEGATIVE_SUPPLY_COST'

            WHEN NOT EQUAL_NULL(
                f.available_quantity,
                s.available_quantity
            )
                THEN 'AVAILABLE_QUANTITY_MISMATCH'

            WHEN NOT EQUAL_NULL(
                f.unit_supply_cost,
                s.supply_cost
            )
                THEN 'SUPPLY_COST_MISMATCH'

            WHEN NOT EQUAL_NULL(
                f.available_supply_value,
                f.available_quantity * f.unit_supply_cost
            )
                THEN 'INVALID_SUPPLY_VALUE'

        END AS validation_issue

    FROM {{ ref('fct_product_supply') }} AS f

    FULL OUTER JOIN {{ ref('stg_partsupp') }} AS s
        ON f.part_key = s.part_key
        AND f.supplier_key = s.supplier_key

)

SELECT
    part_key,
    supplier_key,
    validation_issue

FROM validation

WHERE validation_issue IS NOT NULL
