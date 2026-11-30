SELECT *

FROM {{ ref('stg_web_sales') }}

SAMPLE ROW (0.01)

WHERE quantity IS NOT NULL
  AND quantity <= 0
