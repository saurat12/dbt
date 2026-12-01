
{{ config(materialized='view') }}

WITH product_supply AS (

    SELECT *
    FROM {{ ref('stg_partsupp') }}

),

products AS (

    SELECT *
    FROM {{ ref('stg_part') }}

)

SELECT
    ps.part_key,
    ps.supplier_key,
    p.part_name,
    p.manufacturer,
    p.brand,
    p.part_type,
    p.part_size,
    p.container,
    p.retail_price,
    ps.available_quantity,
    ps.supply_cost,

    ps.available_quantity * ps.supply_cost
        AS available_supply_value,

    ps.supply_comment

FROM product_supply AS ps

LEFT JOIN products AS p
    ON ps.part_key = p.part_key
