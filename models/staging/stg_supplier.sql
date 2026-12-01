
{{ config(materialized='view') }}

SELECT
    s_suppkey AS supplier_key,
    TRIM(s_name) AS supplier_name,
    TRIM(s_address) AS supplier_address,
    s_nationkey AS nation_key,
    TRIM(s_phone) AS supplier_phone,
    s_acctbal AS account_balance,
    TRIM(s_comment) AS supplier_comment

FROM {{ source('tpch', 'supplier') }}
