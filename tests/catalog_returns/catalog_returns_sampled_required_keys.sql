
SELECT *

FROM {{ ref('stg_catalog_returns') }}

SAMPLE ROW (0.01)

WHERE order_number IS NULL
   OR item_sk IS NULL
