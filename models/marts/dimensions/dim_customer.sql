
{{ config(materialized='table') }}

SELECT
    customer_key,
    customer_name,
    customer_address,
    customer_phone,
    account_balance,
    market_segment,
    nation_key,
    nation_name,
    region_key,
    region_name,
    customer_comment

FROM {{ ref('int_customer_details') }}
