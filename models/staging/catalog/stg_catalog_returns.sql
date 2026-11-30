
{{
    config(
        materialized='view'
    )
}}

SELECT

    -- Transaction identifiers
    CR_ORDER_NUMBER AS order_number,

    -- Return date and time
    CR_RETURNED_DATE_SK AS returned_date_sk,
    CR_RETURNED_TIME_SK AS return_time_sk,

    -- Product
    CR_ITEM_SK AS item_sk,

    -- Refunded customer details
    CR_REFUNDED_CUSTOMER_SK AS refunded_customer_sk,
    CR_REFUNDED_CDEMO_SK AS refunded_customer_demo_sk,
    CR_REFUNDED_HDEMO_SK AS refunded_household_demo_sk,
    CR_REFUNDED_ADDR_SK AS refunded_customer_address_sk,

    -- Returning customer details
    CR_RETURNING_CUSTOMER_SK AS returning_customer_sk,
    CR_RETURNING_CDEMO_SK AS returning_customer_demo_sk,
    CR_RETURNING_HDEMO_SK AS returning_household_demo_sk,
    CR_RETURNING_ADDR_SK AS returning_customer_address_sk,

    -- Catalog and fulfillment references
    CR_CALL_CENTER_SK AS call_center_sk,
    CR_CATALOG_PAGE_SK AS catalog_page_sk,
    CR_SHIP_MODE_SK AS ship_mode_sk,
    CR_WAREHOUSE_SK AS warehouse_sk,
    CR_REASON_SK AS reason_sk,

    -- Return quantity
    CR_RETURN_QUANTITY AS return_quantity,

    -- Return financial measures
    CR_RETURN_AMOUNT AS return_amt,
    CR_RETURN_TAX AS return_tax,
    CR_RETURN_AMT_INC_TAX AS return_amt_inc_tax,
    CR_FEE AS return_fee,
    CR_RETURN_SHIP_COST AS return_ship_cost,

    -- Refund and credit measures
    CR_REFUNDED_CASH AS refunded_cash,
    CR_REVERSED_CHARGE AS reversed_charge,
    CR_STORE_CREDIT AS store_credit,

    -- Source-reported profitability impact
    CR_NET_LOSS AS source_net_loss

FROM {{ source('tpcds', 'CATALOG_RETURNS') }}
