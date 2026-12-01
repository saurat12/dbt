
SELECT
    l.order_key,
    l.line_number,
    l.part_key,
    l.supplier_key

FROM {{ ref('stg_lineitem') }} AS l

LEFT JOIN {{ ref('stg_partsupp') }} AS ps
    ON l.part_key = ps.part_key
    AND l.supplier_key = ps.supplier_key

WHERE ps.part_key IS NULL
