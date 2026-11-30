
SELECT *

FROM {{ ref('stg_catalog_returns') }}

SAMPLE ROW (0.01)

WHERE return_quantity IS NOT NULL
  AND return_quantity <= 0
