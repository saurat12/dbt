
{{
    config(
        materialized='view'
    )
}}

SELECT

    -- Transaction identifiers
    WS_ORDER_NUMBER AS order_number,

    -- Transaction dates and time
    WS_SOLD_DATE_SK AS sold_date_sk,
    WS_SOLD_TIME_SK AS sold_time_sk,
    WS_SHIP_DATE_SK AS ship_date_sk,

    -- Billing customer keys
    WS_BILL_CUSTOMER_SK AS bill_customer_sk,
    WS_BILL_CDEMO_SK AS bill_customer_demo_sk,
    WS_BILL_HDEMO_SK AS bill_household_demo_sk,
    WS_BILL_ADDR_SK AS bill_address_sk,

    -- Shipping customer keys
    WS_SHIP_CUSTOMER_SK AS ship_customer_sk,
    WS_SHIP_CDEMO_SK AS ship_customer_demo_sk,
    WS_SHIP_HDEMO_SK AS ship_household_demo_sk,
    WS_SHIP_ADDR_SK AS ship_address_sk,

    -- Web and fulfillment dimensions
    WS_WEB_PAGE_SK AS web_page_sk,
    WS_WEB_SITE_SK AS web_site_sk,
    WS_SHIP_MODE_SK AS ship_mode_sk,
    WS_WAREHOUSE_SK AS warehouse_sk,
    WS_ITEM_SK AS item_sk,
    WS_PROMO_SK AS promotion_sk,

    -- Quantity and pricing
    WS_QUANTITY AS quantity,
    WS_WHOLESALE_COST AS wholesale_cost,
    WS_LIST_PRICE AS list_price,
    WS_SALES_PRICE AS sales_price,

    -- Extended financial measures
    WS_EXT_DISCOUNT_AMT AS source_ext_discount_amt,
    WS_EXT_SALES_PRICE AS ext_sales_price,
    WS_EXT_WHOLESALE_COST AS ext_wholesale_cost,
    WS_EXT_LIST_PRICE AS ext_list_price,
    WS_EXT_TAX AS ext_tax,

    -- Coupon and shipping
    WS_COUPON_AMT AS coupon_amt,
    WS_EXT_SHIP_COST AS ext_ship_cost,

    -- Payment measures
    WS_NET_PAID AS net_paid,
    WS_NET_PAID_INC_TAX AS net_paid_inc_tax,
    WS_NET_PAID_INC_SHIP AS net_paid_inc_ship,
    WS_NET_PAID_INC_SHIP_TAX AS net_paid_inc_ship_tax,

    -- Source-reported profitability
    WS_NET_PROFIT AS source_net_profit

FROM {{ source('tpcds', 'WEB_SALES') }}
