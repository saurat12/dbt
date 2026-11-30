
{{
    config(
        materialized='view'
    )
}}

SELECT

    -- Transaction identifiers
    SR_TICKET_NUMBER AS ticket_number,

    -- Foreign keys
    SR_RETURNED_DATE_SK AS returned_date_sk,
    SR_RETURN_TIME_SK AS return_time_sk,
    SR_ITEM_SK AS item_sk,
    SR_CUSTOMER_SK AS customer_sk,
    SR_CDEMO_SK AS customer_demo_sk,
    SR_HDEMO_SK AS household_demo_sk,
    SR_ADDR_SK AS customer_address_sk,
    SR_STORE_SK AS store_sk,
    SR_REASON_SK AS reason_sk,

    -- Return quantity
    SR_RETURN_QUANTITY AS return_quantity,

    -- Return financial measures
    SR_RETURN_AMT AS return_amt,
    SR_RETURN_TAX AS return_tax,
    SR_RETURN_AMT_INC_TAX AS return_amt_inc_tax,
    SR_FEE AS return_fee,
    SR_RETURN_SHIP_COST AS return_ship_cost,

    -- Refund and credit measures
    SR_REFUNDED_CASH AS refunded_cash,
    SR_REVERSED_CHARGE AS reversed_charge,
    SR_STORE_CREDIT AS store_credit,

    -- Source-reported profitability impact
    SR_NET_LOSS AS source_net_loss

FROM {{ source('tpcds', 'STORE_RETURNS') }}
