
{{ config(severity='warn') }}

WITH sampled AS (

    SELECT *

    FROM {{ ref('stg_store_returns') }}

    SAMPLE ROW (0.01)

)

SELECT

    ticket_number,
    item_sk,

    IFF(returned_date_sk IS NULL, 1, 0)
        AS missing_return_date,

    IFF(return_time_sk IS NULL, 1, 0)
        AS missing_return_time,

    IFF(store_sk IS NULL, 1, 0)
        AS missing_store,

    IFF(customer_sk IS NULL, 1, 0)
        AS missing_customer,

    IFF(customer_demo_sk IS NULL, 1, 0)
        AS missing_customer_demo,

    IFF(household_demo_sk IS NULL, 1, 0)
        AS missing_household_demo,

    IFF(customer_address_sk IS NULL, 1, 0)
        AS missing_address,

    IFF(reason_sk IS NULL, 1, 0)
        AS missing_reason,

    IFF(return_quantity IS NULL, 1, 0)
        AS missing_quantity,

    IFF(return_amt IS NULL, 1, 0)
        AS missing_return_amount,

    IFF(return_tax IS NULL, 1, 0)
        AS missing_return_tax,

    IFF(return_fee IS NULL, 1, 0)
        AS missing_return_fee,

    IFF(return_ship_cost IS NULL, 1, 0)
        AS missing_shipping_cost,

    IFF(refunded_cash IS NULL, 1, 0)
        AS missing_refunded_cash,

    IFF(reversed_charge IS NULL, 1, 0)
        AS missing_reversed_charge,

    IFF(store_credit IS NULL, 1, 0)
        AS missing_store_credit,

    IFF(source_net_loss IS NULL, 1, 0)
        AS missing_net_loss

FROM sampled

WHERE returned_date_sk IS NULL
   OR return_time_sk IS NULL
   OR store_sk IS NULL
   OR customer_sk IS NULL
   OR customer_demo_sk IS NULL
   OR household_demo_sk IS NULL
   OR customer_address_sk IS NULL
   OR reason_sk IS NULL
   OR return_quantity IS NULL
   OR return_amt IS NULL
   OR return_tax IS NULL
   OR return_fee IS NULL
   OR return_ship_cost IS NULL
   OR refunded_cash IS NULL
   OR reversed_charge IS NULL
   OR store_credit IS NULL
   OR source_net_loss IS NULL
