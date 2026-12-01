
{{ config(materialized='view') }}

SELECT
    r_regionkey AS region_key,
    TRIM(r_name) AS region_name,
    TRIM(r_comment) AS region_comment

FROM {{ source('tpch', 'region') }}
