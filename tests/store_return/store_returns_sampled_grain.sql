
WITH sampled AS (

    SELECT
        ticket_number,
        item_sk

    FROM {{ ref('stg_store_returns') }}

    SAMPLE ROW (0.01)

)

SELECT
    ticket_number,
    item_sk,
    COUNT(*) AS duplicate_count

FROM sampled

WHERE ticket_number IS NOT NULL
  AND item_sk IS NOT NULL

GROUP BY ticket_number, item_sk

HAVING COUNT(*) > 1
