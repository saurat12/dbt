
SELECT *

FROM {{ ref('stg_catalog_sales') }}

SAMPLE ROW (0.01)

WHERE source_ext_discount_amt IS NOT NULL
  AND ext_list_price IS NOT NULL
  AND ext_sales_price IS NOT NULL

  AND ABS(
      source_ext_discount_amt -
      (ext_list_price - ext_sales_price)
  ) > 0.01
