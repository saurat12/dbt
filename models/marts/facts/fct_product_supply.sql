
{{ config(materialized='table') }}

WITH product_supply AS (

    SELECT *
    FROM {{ ref('int_product_supply') }}

),

suppliers AS (

    SELECT
        supplier_key,
        nation_key

    FROM {{ ref('dim_supplier') }}

)

SELECT
    -- Dimension keys

    ps.part_key,
    ps.supplier_key,

    s.nation_key AS supplier_nation_key,

    -- Supply measures

    ps.available_quantity,
    ps.supply_cost AS unit_supply_cost,
    ps.retail_price,
    ps.available_supply_value

FROM product_supply AS ps

LEFT JOIN suppliers AS s
    ON ps.supplier_key = s.supplier_key
