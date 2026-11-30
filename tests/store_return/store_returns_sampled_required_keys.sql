
SELECT *

FROM {{ ref('stg_store_returns') }}

SAMPLE ROW (0.01)

WHERE ticket_number IS NULL
   OR item_sk IS NULL
