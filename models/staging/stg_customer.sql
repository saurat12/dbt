
{{ config(materialized='view') }}

SELECT
    c_custkey AS customer_key,
    TRIM(c_name) AS customer_name,
    TRIM(c_address) AS customer_address,
    c_nationkey AS nation_key,
    TRIM(c_phone) AS customer_phone,
    c_acctbal AS account_balance,
    TRIM(c_mktsegment) AS market_segment,
    TRIM(c_comment) AS customer_comment

FROM {{ source('tpch', 'customer') }}
