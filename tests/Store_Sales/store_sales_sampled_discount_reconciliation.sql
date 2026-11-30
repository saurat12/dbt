SELECT *

FROM {{ ref('stg_store_sales') }}

SAMPLE ROW (0.01)

WHERE source_ext_discount_amt IS NOT NULL
  AND coupon_amt IS NOT NULL

  AND ABS(
      source_ext_discount_amt - coupon_amt
  ) > 0.01
