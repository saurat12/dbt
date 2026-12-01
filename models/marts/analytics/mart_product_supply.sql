
{{ config(materialized='table') }}

WITH supply_aggregations AS (

    SELECT
        part_key,

        COUNT(DISTINCT supplier_key)
            AS total_suppliers,

        COUNT(DISTINCT IFF(
            available_quantity > 0,
            supplier_key,
            NULL
        )) AS suppliers_with_available_stock,

        SUM(available_quantity)
            AS total_available_quantity,

        SUM(available_supply_value)
            AS total_available_supply_value,

        MIN(unit_supply_cost)
            AS minimum_unit_supply_cost,

        MAX(unit_supply_cost)
            AS maximum_unit_supply_cost,

        AVG(unit_supply_cost)
            AS average_unit_supply_cost,

        MAX(available_quantity)
            AS largest_supplier_available_quantity

    FROM {{ ref('fct_product_supply') }}

    GROUP BY part_key

)

SELECT
    p.part_key,
    p.part_name,
    p.manufacturer,
    p.brand,
    p.part_type,
    p.part_size,
    p.container,
    p.retail_price,

    COALESCE(a.total_suppliers, 0)
        AS total_suppliers,

    COALESCE(a.suppliers_with_available_stock, 0)
        AS suppliers_with_available_stock,

    COALESCE(a.total_available_quantity, 0)
        AS total_available_quantity,

    COALESCE(a.total_available_supply_value, 0)
        AS total_available_supply_value,

    a.minimum_unit_supply_cost,
    a.maximum_unit_supply_cost,
    a.average_unit_supply_cost,

    a.total_available_supply_value
        / NULLIF(a.total_available_quantity, 0)
        AS weighted_average_unit_supply_cost,

    a.maximum_unit_supply_cost - a.minimum_unit_supply_cost
        AS unit_supply_cost_spread,

    a.largest_supplier_available_quantity
        / NULLIF(a.total_available_quantity, 0)
        AS largest_supplier_supply_share,

    COALESCE(a.total_suppliers, 0) = 1
        AS is_single_source_product,

    COALESCE(a.total_available_quantity, 0) = 0
        AS has_no_available_supply

FROM {{ ref('dim_product') }} AS p

LEFT JOIN supply_aggregations AS a
    ON p.part_key = a.part_key
