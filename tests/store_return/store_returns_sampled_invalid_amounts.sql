
SELECT *

FROM {{ ref('stg_store_returns') }}

SAMPLE ROW (0.01)

WHERE return_amt < 0
   OR return_tax < 0
   OR return_fee < 0
   OR return_ship_cost < 0
   OR refunded_cash < 0
   OR store_credit < 0
   OR source_net_loss < 0
