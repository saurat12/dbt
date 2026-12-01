
{{ config(materialized='view') }}

SELECT
    o_orderkey AS order_key,
    o_custkey AS customer_key,
    TRIM(o_orderstatus) AS order_status,
    o_totalprice AS order_total_price,
    o_orderdate AS order_date,
    TRIM(o_orderpriority) AS order_priority,
    TRIM(o_clerk) AS clerk,
    o_shippriority AS shipping_priority,
    TRIM(o_comment) AS order_comment

FROM {{ source('tpch', 'orders') }}
