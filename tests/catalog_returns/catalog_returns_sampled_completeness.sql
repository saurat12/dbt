
{{ config(severity='warn') }}

SELECT *

FROM {{ ref('stg_catalog_returns') }}

SAMPLE ROW (0.01)

WHERE returned_date_sk IS NULL
   OR return_time_sk IS NULL
   OR refunded_customer_sk IS NULL
   OR returning_customer_sk IS NULL
   OR call_center_sk IS NULL
   OR catalog_page_sk IS NULL
   OR ship_mode_sk IS NULL
   OR warehouse_sk IS NULL
   OR reason_sk IS NULL
   OR return_quantity IS NULL
   OR return_amt IS NULL
   OR source_net_loss IS NULL
