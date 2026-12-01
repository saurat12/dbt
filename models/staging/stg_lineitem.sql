
{{ config(materialized='view') }}

SELECT
    l_orderkey AS order_key,
    l_partkey AS part_key,
    l_suppkey AS supplier_key,
    l_linenumber AS line_number,
    l_quantity AS quantity,
    l_extendedprice AS extended_price,
    l_discount AS discount_rate,
    l_tax AS tax_rate,
    TRIM(l_returnflag) AS return_flag,
    TRIM(l_linestatus) AS line_status,
    l_shipdate AS ship_date,
    l_commitdate AS commit_date,
    l_receiptdate AS receipt_date,
    TRIM(l_shipinstruct) AS shipping_instruction,
    TRIM(l_shipmode) AS shipping_mode,
    TRIM(l_comment) AS line_comment

FROM {{ source('tpch', 'lineitem') }}
