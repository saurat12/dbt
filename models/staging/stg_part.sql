
{{ config(materialized='view') }}

SELECT
    p_partkey AS part_key,
    TRIM(p_name) AS part_name,
    TRIM(p_mfgr) AS manufacturer,
    TRIM(p_brand) AS brand,
    TRIM(p_type) AS part_type,
    p_size AS part_size,
    TRIM(p_container) AS container,
    p_retailprice AS retail_price,
    TRIM(p_comment) AS part_comment

FROM {{ source('tpch', 'part') }}
