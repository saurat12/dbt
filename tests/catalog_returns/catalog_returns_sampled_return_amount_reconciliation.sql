
SELECT *

FROM {{ ref('stg_catalog_returns') }}

SAMPLE ROW (0.01)

WHERE return_amt IS NOT NULL
  AND return_tax IS NOT NULL
  AND return_amt_inc_tax IS NOT NULL

  AND ABS(
      return_amt_inc_tax -
      (return_amt + return_tax)
  ) > 0.01
