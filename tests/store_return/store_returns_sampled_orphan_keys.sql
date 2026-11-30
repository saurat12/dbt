
WITH sampled AS (

    SELECT *

    FROM {{ ref('stg_store_returns') }}

    SAMPLE ROW (0.01)

),

orphan_keys AS (

    SELECT
        'RETURNED_DATE' AS reference_name,
        ticket_number,
        item_sk,
        TO_VARCHAR(returned_date_sk) AS invalid_key

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.DATE_DIM d
        ON sr.returned_date_sk = d.D_DATE_SK

    WHERE sr.returned_date_sk IS NOT NULL
      AND d.D_DATE_SK IS NULL

    UNION ALL

    SELECT
        'RETURN_TIME',
        ticket_number,
        item_sk,
        TO_VARCHAR(return_time_sk)

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.TIME_DIM t
        ON sr.return_time_sk = t.T_TIME_SK

    WHERE sr.return_time_sk IS NOT NULL
      AND t.T_TIME_SK IS NULL

    UNION ALL

    SELECT
        'ITEM',
        ticket_number,
        item_sk,
        TO_VARCHAR(item_sk)

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.ITEM i
        ON sr.item_sk = i.I_ITEM_SK

    WHERE sr.item_sk IS NOT NULL
      AND i.I_ITEM_SK IS NULL

    UNION ALL

    SELECT
        'CUSTOMER',
        ticket_number,
        item_sk,
        TO_VARCHAR(customer_sk)

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER c
        ON sr.customer_sk = c.C_CUSTOMER_SK

    WHERE sr.customer_sk IS NOT NULL
      AND c.C_CUSTOMER_SK IS NULL

    UNION ALL

    SELECT
        'CUSTOMER_DEMOGRAPHICS',
        ticket_number,
        item_sk,
        TO_VARCHAR(customer_demo_sk)

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER_DEMOGRAPHICS cd
        ON sr.customer_demo_sk = cd.CD_DEMO_SK

    WHERE sr.customer_demo_sk IS NOT NULL
      AND cd.CD_DEMO_SK IS NULL

    UNION ALL

    SELECT
        'HOUSEHOLD_DEMOGRAPHICS',
        ticket_number,
        item_sk,
        TO_VARCHAR(household_demo_sk)

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.HOUSEHOLD_DEMOGRAPHICS hd
        ON sr.household_demo_sk = hd.HD_DEMO_SK

    WHERE sr.household_demo_sk IS NOT NULL
      AND hd.HD_DEMO_SK IS NULL

    UNION ALL

    SELECT
        'CUSTOMER_ADDRESS',
        ticket_number,
        item_sk,
        TO_VARCHAR(customer_address_sk)

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER_ADDRESS ca
        ON sr.customer_address_sk = ca.CA_ADDRESS_SK

    WHERE sr.customer_address_sk IS NOT NULL
      AND ca.CA_ADDRESS_SK IS NULL

    UNION ALL

    SELECT
        'STORE',
        ticket_number,
        item_sk,
        TO_VARCHAR(store_sk)

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.STORE s
        ON sr.store_sk = s.S_STORE_SK

    WHERE sr.store_sk IS NOT NULL
      AND s.S_STORE_SK IS NULL

    UNION ALL

    SELECT
        'REASON',
        ticket_number,
        item_sk,
        TO_VARCHAR(reason_sk)

    FROM sampled sr

    LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.REASON r
        ON sr.reason_sk = r.R_REASON_SK

    WHERE sr.reason_sk IS NOT NULL
      AND r.R_REASON_SK IS NULL

)

SELECT *

FROM orphan_keys
