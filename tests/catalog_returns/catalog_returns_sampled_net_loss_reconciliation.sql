
SELECT *

FROM {{ ref('stg_catalog_returns') }}

SAMPLE ROW (0.01)

WHERE return_amt IS NOT NULL
  AND return_tax IS NOT NULL
  AND return_fee IS NOT NULL
  AND return_ship_cost IS NOT NULL
  AND refunded_cash IS NOT NULL
  AND reversed_charge IS NOT NULL
  AND store_credit IS NOT NULL
  AND source_net_loss IS NOT NULL

  AND ABS(
      source_net_loss -
      (
          return_amt
          + return_tax
          + return_fee
          + return_ship_cost
          - refunded_cash
          - reversed_charge
          - store_credit
      )
  ) > 0.01
