
{{
    config(
        materialized='view'
    )
}}

SELECT

    -- Transaction identifiers
    CS_ORDER_NUMBER AS order_number,

    -- Transaction dates and time
    CS_SOLD_DATE_SK AS sold_date_sk,
    CS_SOLD_TIME_SK AS sold_time_sk,
    CS_SHIP_DATE_SK AS ship_date_sk,

    -- Billing customer keys
    CS_BILL_CUSTOMER_SK AS bill_customer_sk,
    CS_BILL_CDEMO_SK AS bill_customer_demo_sk,
    CS_BILL_HDEMO_SK AS bill_household_demo_sk,
    CS_BILL_ADDR_SK AS bill_address_sk,

    -- Shipping customer keys
    CS_SHIP_CUSTOMER_SK AS ship_customer_sk,
    CS_SHIP_CDEMO_SK AS ship_customer_demo_sk,
    CS_SHIP_HDEMO_SK AS ship_household_demo_sk,
    CS_SHIP_ADDR_SK AS ship_address_sk,

    -- Business dimension keys
    CS_CALL_CENTER_SK AS call_center_sk,
    CS_CATALOG_PAGE_SK AS catalog_page_sk,
    CS_SHIP_MODE_SK AS ship_mode_sk,
    CS_WAREHOUSE_SK AS warehouse_sk,
    CS_ITEM_SK AS item_sk,
    CS_PROMO_SK AS promotion_sk,

    -- Quantity and pricing
    CS_QUANTITY AS quantity,
    CS_WHOLESALE_COST AS wholesale_cost,
    CS_LIST_PRICE AS list_price,
    CS_SALES_PRICE AS sales_price,

    -- Extended financial measures
    CS_EXT_DISCOUNT_AMT AS source_ext_discount_amt,
    CS_EXT_SALES_PRICE AS ext_sales_price,
    CS_EXT_WHOLESALE_COST AS ext_wholesale_cost,
    CS_EXT_LIST_PRICE AS ext_list_price,
    CS_EXT_TAX AS ext_tax,

    -- Coupon and shipping
    CS_COUPON_AMT AS coupon_amt,
    CS_EXT_SHIP_COST AS ext_ship_cost,

    -- Payment measures
    CS_NET_PAID AS net_paid,
    CS_NET_PAID_INC_TAX AS net_paid_inc_tax,
    CS_NET_PAID_INC_SHIP AS net_paid_inc_ship,
    CS_NET_PAID_INC_SHIP_TAX AS net_paid_inc_ship_tax,

    -- Source-reported profitability
    CS_NET_PROFIT AS source_net_profit

FROM {{ source('tpcds', 'CATALOG_SALES') }}
