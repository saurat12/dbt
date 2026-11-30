
SELECT *

FROM {{ ref('stg_store_sales') }}

SAMPLE ROW (0.01)

WHERE
    ticket_number IS NULL
    OR item_sk IS NULL
