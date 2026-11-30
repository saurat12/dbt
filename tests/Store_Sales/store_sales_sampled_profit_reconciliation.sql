
SELECT *

FROM {{ ref('stg_store_sales') }}

SAMPLE ROW (0.01)

WHERE net_paid IS NOT NULL
  AND ext_wholesale_cost IS NOT NULL
  AND source_net_profit IS NOT NULL

  AND ABS(
      source_net_profit -
      (net_paid - ext_wholesale_cost)
  ) > 0.01
