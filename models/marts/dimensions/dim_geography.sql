
{{ config(materialized='table') }}

WITH nations AS (

    SELECT *
    FROM {{ ref('stg_nation') }}

),

regions AS (

    SELECT *
    FROM {{ ref('stg_region') }}

)

SELECT
    n.nation_key,
    n.nation_name,
    n.region_key,
    r.region_name,
    n.nation_comment,
    r.region_comment

FROM nations AS n

LEFT JOIN regions AS r
    ON n.region_key = r.region_key
