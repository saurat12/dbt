
{{
    config(
        materialized='view'
    )
}}

SELECT

    -- Transaction identifiers
    SS_TICKET_NUMBER AS ticket_number,

    -- Foreign keys
    SS_SOLD_DATE_SK AS sold_date_sk,
    SS_SOLD_TIME_SK AS sold_time_sk,
    SS_ITEM_SK AS item_sk,
    SS_CUSTOMER_SK AS customer_sk,
    SS_CDEMO_SK AS customer_demo_sk,
    SS_HDEMO_SK AS household_demo_sk,
    SS_ADDR_SK AS customer_address_sk,
    SS_STORE_SK AS store_sk,
    SS_PROMO_SK AS promotion_sk,

    -- Quantity and pricing
    SS_QUANTITY AS quantity,
    SS_WHOLESALE_COST AS wholesale_cost,
    SS_LIST_PRICE AS list_price,
    SS_SALES_PRICE AS sales_price,

    -- Extended financial measures
    SS_EXT_DISCOUNT_AMT AS source_ext_discount_amt,
    SS_EXT_SALES_PRICE AS ext_sales_price,
    SS_EXT_WHOLESALE_COST AS ext_wholesale_cost,
    SS_EXT_LIST_PRICE AS ext_list_price,
    SS_EXT_TAX AS ext_tax,

    -- Payment measures
    SS_COUPON_AMT AS coupon_amt,
    SS_NET_PAID AS net_paid,
    SS_NET_PAID_INC_TAX AS net_paid_inc_tax,

    -- Source-reported profitability
    SS_NET_PROFIT AS source_net_profit

FROM {{ source('tpcds', 'STORE_SALES') }}
