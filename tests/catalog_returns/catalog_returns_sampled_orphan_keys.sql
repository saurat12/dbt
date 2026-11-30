
WITH sampled AS (

    SELECT *

    FROM {{ ref('stg_catalog_returns') }}

    SAMPLE ROW (0.01)

),

orphan_keys AS (

    SELECT 'RETURNED_DATE' AS reference_name,
           order_number, item_sk
    FROM sampled sr
    WHERE returned_date_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.DATE_DIM d
          WHERE d.D_DATE_SK = sr.returned_date_sk
      )

    UNION ALL

    SELECT 'RETURN_TIME', order_number, item_sk
    FROM sampled sr
    WHERE return_time_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.TIME_DIM t
          WHERE t.T_TIME_SK = sr.return_time_sk
      )

    UNION ALL

    SELECT 'ITEM', order_number, item_sk
    FROM sampled sr
    WHERE item_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.ITEM i
          WHERE i.I_ITEM_SK = sr.item_sk
      )

    UNION ALL

    SELECT 'REFUNDED_CUSTOMER', order_number, item_sk
    FROM sampled sr
    WHERE refunded_customer_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER c
          WHERE c.C_CUSTOMER_SK = sr.refunded_customer_sk
      )

    UNION ALL

    SELECT 'RETURNING_CUSTOMER', order_number, item_sk
    FROM sampled sr
    WHERE returning_customer_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER c
          WHERE c.C_CUSTOMER_SK = sr.returning_customer_sk
      )

    UNION ALL

    SELECT 'REFUNDED_CUSTOMER_DEMO', order_number, item_sk
    FROM sampled sr
    WHERE refunded_customer_demo_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER_DEMOGRAPHICS cd
          WHERE cd.CD_DEMO_SK = sr.refunded_customer_demo_sk
      )

    UNION ALL

    SELECT 'RETURNING_CUSTOMER_DEMO', order_number, item_sk
    FROM sampled sr
    WHERE returning_customer_demo_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER_DEMOGRAPHICS cd
          WHERE cd.CD_DEMO_SK = sr.returning_customer_demo_sk
      )

    UNION ALL

    SELECT 'REFUNDED_HOUSEHOLD_DEMO', order_number, item_sk
    FROM sampled sr
    WHERE refunded_household_demo_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.HOUSEHOLD_DEMOGRAPHICS hd
          WHERE hd.HD_DEMO_SK = sr.refunded_household_demo_sk
      )

    UNION ALL

    SELECT 'RETURNING_HOUSEHOLD_DEMO', order_number, item_sk
    FROM sampled sr
    WHERE returning_household_demo_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.HOUSEHOLD_DEMOGRAPHICS hd
          WHERE hd.HD_DEMO_SK = sr.returning_household_demo_sk
      )

    UNION ALL

    SELECT 'REFUNDED_ADDRESS', order_number, item_sk
    FROM sampled sr
    WHERE refunded_customer_address_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER_ADDRESS ca
          WHERE ca.CA_ADDRESS_SK = sr.refunded_customer_address_sk
      )

    UNION ALL

    SELECT 'RETURNING_ADDRESS', order_number, item_sk
    FROM sampled sr
    WHERE returning_customer_address_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER_ADDRESS ca
          WHERE ca.CA_ADDRESS_SK = sr.returning_customer_address_sk
      )

    UNION ALL

    SELECT 'CALL_CENTER', order_number, item_sk
    FROM sampled sr
    WHERE call_center_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CALL_CENTER cc
          WHERE cc.CC_CALL_CENTER_SK = sr.call_center_sk
      )

    UNION ALL

    SELECT 'CATALOG_PAGE', order_number, item_sk
    FROM sampled sr
    WHERE catalog_page_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CATALOG_PAGE cp
          WHERE cp.CP_CATALOG_PAGE_SK = sr.catalog_page_sk
      )

    UNION ALL

    SELECT 'SHIP_MODE', order_number, item_sk
    FROM sampled sr
    WHERE ship_mode_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.SHIP_MODE sm
          WHERE sm.SM_SHIP_MODE_SK = sr.ship_mode_sk
      )

    UNION ALL

    SELECT 'WAREHOUSE', order_number, item_sk
    FROM sampled sr
    WHERE warehouse_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.WAREHOUSE w
          WHERE w.W_WAREHOUSE_SK = sr.warehouse_sk
      )

    UNION ALL

    SELECT 'REASON', order_number, item_sk
    FROM sampled sr
    WHERE reason_sk IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.REASON r
          WHERE r.R_REASON_SK = sr.reason_sk
      )

)

SELECT *

FROM orphan_keys
