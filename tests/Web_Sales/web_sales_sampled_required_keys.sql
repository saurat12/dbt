
SELECT *

FROM {{ ref('stg_web_sales') }}

SAMPLE ROW (0.01)

WHERE
    order_number IS NULL
    OR item_sk IS NULL
