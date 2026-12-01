
{{ config(materialized='view') }}

SELECT
    n_nationkey AS nation_key,
    TRIM(n_name) AS nation_name,
    n_regionkey AS region_key,
    TRIM(n_comment) AS nation_comment

FROM {{ source('tpch', 'nation') }}
