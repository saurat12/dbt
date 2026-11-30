
{{
    config(
        materialized='view'
    )
}}

SELECT

    -- Transaction identifiers
    WR_ORDER_NUMBER AS order_number,

    -- Return date and time
    WR_RETURNED_DATE_SK AS returned_date_sk,
    WR_RETURNED_TIME_SK AS return_time_sk,

    -- Product
    WR_ITEM_SK AS item_sk,

    -- Refunded customer details
    WR_REFUNDED_CUSTOMER_SK AS refunded_customer_sk,
    WR_REFUNDED_CDEMO_SK AS refunded_customer_demo_sk,
    WR_REFUNDED_HDEMO_SK AS refunded_household_demo_sk,
    WR_REFUNDED_ADDR_SK AS refunded_customer_address_sk,

    -- Returning customer details
    WR_RETURNING_CUSTOMER_SK AS returning_customer_sk,
    WR_RETURNING_CDEMO_SK AS returning_customer_demo_sk,
    WR_RETURNING_HDEMO_SK AS returning_household_demo_sk,
    WR_RETURNING_ADDR_SK AS returning_customer_address_sk,

    -- Web page and return reason
    WR_WEB_PAGE_SK AS web_page_sk,
    WR_REASON_SK AS reason_sk,

    -- Return quantity
    WR_RETURN_QUANTITY AS return_quantity,

    -- Return financial measures
    WR_RETURN_AMT AS return_amt,
    WR_RETURN_TAX AS return_tax,
    WR_RETURN_AMT_INC_TAX AS return_amt_inc_tax,
    WR_FEE AS return_fee,
    WR_RETURN_SHIP_COST AS return_ship_cost,

    -- Refund and credit measures
    WR_REFUNDED_CASH AS refunded_cash,
    WR_REVERSED_CHARGE AS reversed_charge,
    WR_ACCOUNT_CREDIT AS account_credit,

    -- Source-reported profitability impact
    WR_NET_LOSS AS source_net_loss

FROM {{ source('tpcds', 'WEB_RETURNS') }}
