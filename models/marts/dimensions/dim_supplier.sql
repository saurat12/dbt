
{{ config(materialized='table') }}

SELECT
    supplier_key,
    supplier_name,
    supplier_address,
    supplier_phone,
    account_balance,
    nation_key,
    nation_name,
    region_key,
    region_name,
    supplier_comment

FROM {{ ref('int_supplier_details') }}
