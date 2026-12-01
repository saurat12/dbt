
{{ config(materialized='view') }}

WITH suppliers AS (

    SELECT *
    FROM {{ ref('stg_supplier') }}

),

nations AS (

    SELECT *
    FROM {{ ref('stg_nation') }}

),

regions AS (

    SELECT *
    FROM {{ ref('stg_region') }}

)

SELECT
    s.supplier_key,
    s.supplier_name,
    s.supplier_address,
    s.supplier_phone,
    s.account_balance,
    s.nation_key,
    n.nation_name,
    n.region_key,
    r.region_name,
    s.supplier_comment

FROM suppliers AS s

LEFT JOIN nations AS n
    ON s.nation_key = n.nation_key

LEFT JOIN regions AS r
    ON n.region_key = r.region_key
