
WITH sampled_sales AS (

    SELECT
        net_paid,
        ext_wholesale_cost,
        source_net_profit

    FROM {{ ref('stg_web_sales') }}

    SAMPLE ROW (0.01)

)

SELECT *

FROM sampled_sales

WHERE
    net_paid IS NOT NULL
    AND ext_wholesale_cost IS NOT NULL
    AND source_net_profit IS NOT NULL

    AND ABS(
        source_net_profit -
        (net_paid - ext_wholesale_cost)
    ) > 0.01
