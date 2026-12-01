
{{ config(materialized='view') }}

WITH customers AS (

    SELECT *
    FROM {{ ref('stg_customer') }}

),

nations AS (

    SELECT *
    FROM {{ ref('stg_nation') }}

),

regions AS (

    SELECT *
    FROM {{ ref('stg_region') }}

)

SELECT
    c.customer_key,
    c.customer_name,
    c.customer_address,
    c.customer_phone,
    c.account_balance,
    c.market_segment,
    c.nation_key,
    n.nation_name,
    n.region_key,
    r.region_name,
    c.customer_comment

FROM customers AS c

LEFT JOIN nations AS n
    ON c.nation_key = n.nation_key

LEFT JOIN regions AS r
    ON n.region_key = r.region_key
