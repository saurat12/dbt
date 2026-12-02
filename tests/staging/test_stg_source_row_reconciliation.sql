
WITH

-- =========================================================
-- SOURCE AND STAGING RECORDS
-- Normalize source strings using the same TRIM logic
-- applied by the staging models.
-- =========================================================

customer_source AS (
    SELECT
        c_custkey AS customer_key,
        TRIM(c_name) AS customer_name,
        TRIM(c_address) AS customer_address,
        c_nationkey AS nation_key,
        TRIM(c_phone) AS customer_phone,
        c_acctbal AS account_balance,
        TRIM(c_mktsegment) AS market_segment,
        TRIM(c_comment) AS customer_comment
    FROM {{ source('tpch', 'customer') }}
),

customer_staging AS (
    SELECT
        customer_key,
        customer_name,
        customer_address,
        nation_key,
        customer_phone,
        account_balance,
        market_segment,
        customer_comment
    FROM {{ ref('stg_customer') }}
),

orders_source AS (
    SELECT
        o_orderkey AS order_key,
        o_custkey AS customer_key,
        TRIM(o_orderstatus) AS order_status,
        o_totalprice AS order_total_price,
        o_orderdate AS order_date,
        TRIM(o_orderpriority) AS order_priority,
        TRIM(o_clerk) AS clerk,
        o_shippriority AS shipping_priority,
        TRIM(o_comment) AS order_comment
    FROM {{ source('tpch', 'orders') }}
),

orders_staging AS (
    SELECT
        order_key,
        customer_key,
        order_status,
        order_total_price,
        order_date,
        order_priority,
        clerk,
        shipping_priority,
        order_comment
    FROM {{ ref('stg_orders') }}
),

lineitem_source AS (
    SELECT
        l_orderkey AS order_key,
        l_partkey AS part_key,
        l_suppkey AS supplier_key,
        l_linenumber AS line_number,
        l_quantity AS quantity,
        l_extendedprice AS extended_price,
        l_discount AS discount_rate,
        l_tax AS tax_rate,
        TRIM(l_returnflag) AS return_flag,
        TRIM(l_linestatus) AS line_status,
        l_shipdate AS ship_date,
        l_commitdate AS commit_date,
        l_receiptdate AS receipt_date,
        TRIM(l_shipinstruct) AS shipping_instruction,
        TRIM(l_shipmode) AS shipping_mode,
        TRIM(l_comment) AS line_comment
    FROM {{ source('tpch', 'lineitem') }}
),

lineitem_staging AS (
    SELECT
        order_key,
        part_key,
        supplier_key,
        line_number,
        quantity,
        extended_price,
        discount_rate,
        tax_rate,
        return_flag,
        line_status,
        ship_date,
        commit_date,
        receipt_date,
        shipping_instruction,
        shipping_mode,
        line_comment
    FROM {{ ref('stg_lineitem') }}
),

part_source AS (
    SELECT
        p_partkey AS part_key,
        TRIM(p_name) AS part_name,
        TRIM(p_mfgr) AS manufacturer,
        TRIM(p_brand) AS brand,
        TRIM(p_type) AS part_type,
        p_size AS part_size,
        TRIM(p_container) AS container,
        p_retailprice AS retail_price,
        TRIM(p_comment) AS part_comment
    FROM {{ source('tpch', 'part') }}
),

part_staging AS (
    SELECT
        part_key,
        part_name,
        manufacturer,
        brand,
        part_type,
        part_size,
        container,
        retail_price,
        part_comment
    FROM {{ ref('stg_part') }}
),

partsupp_source AS (
    SELECT
        ps_partkey AS part_key,
        ps_suppkey AS supplier_key,
        ps_availqty AS available_quantity,
        ps_supplycost AS supply_cost,
        TRIM(ps_comment) AS supply_comment
    FROM {{ source('tpch', 'partsupp') }}
),

partsupp_staging AS (
    SELECT
        part_key,
        supplier_key,
        available_quantity,
        supply_cost,
        supply_comment
    FROM {{ ref('stg_partsupp') }}
),

supplier_source AS (
    SELECT
        s_suppkey AS supplier_key,
        TRIM(s_name) AS supplier_name,
        TRIM(s_address) AS supplier_address,
        s_nationkey AS nation_key,
        TRIM(s_phone) AS supplier_phone,
        s_acctbal AS account_balance,
        TRIM(s_comment) AS supplier_comment
    FROM {{ source('tpch', 'supplier') }}
),

supplier_staging AS (
    SELECT
        supplier_key,
        supplier_name,
        supplier_address,
        nation_key,
        supplier_phone,
        account_balance,
        supplier_comment
    FROM {{ ref('stg_supplier') }}
),

nation_source AS (
    SELECT
        n_nationkey AS nation_key,
        TRIM(n_name) AS nation_name,
        n_regionkey AS region_key,
        TRIM(n_comment) AS nation_comment
    FROM {{ source('tpch', 'nation') }}
),

nation_staging AS (
    SELECT
        nation_key,
        nation_name,
        region_key,
        nation_comment
    FROM {{ ref('stg_nation') }}
),

region_source AS (
    SELECT
        r_regionkey AS region_key,
        TRIM(r_name) AS region_name,
        TRIM(r_comment) AS region_comment
    FROM {{ source('tpch', 'region') }}
),

region_staging AS (
    SELECT
        region_key,
        region_name,
        region_comment
    FROM {{ ref('stg_region') }}
),

-- =========================================================
-- FULL ROW RECONCILIATION
-- MINUS checks both missing records and changed values.
-- Reverse MINUS checks unexpected or changed staging rows.
-- =========================================================

row_differences AS (

    SELECT
        'stg_customer' AS model_name,
        'SOURCE_ROW_MISSING_OR_CHANGED' AS validation_issue,
        TO_VARCHAR(d.customer_key) AS key_1,
        CAST(NULL AS VARCHAR) AS key_2
    FROM (
        SELECT * FROM customer_source
        MINUS
        SELECT * FROM customer_staging
    ) d

    UNION ALL

    SELECT
        'stg_customer',
        'UNEXPECTED_OR_CHANGED_STAGING_ROW',
        TO_VARCHAR(d.customer_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM customer_staging
        MINUS
        SELECT * FROM customer_source
    ) d

    UNION ALL

    SELECT
        'stg_orders',
        'SOURCE_ROW_MISSING_OR_CHANGED',
        TO_VARCHAR(d.order_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM orders_source
        MINUS
        SELECT * FROM orders_staging
    ) d

    UNION ALL

    SELECT
        'stg_orders',
        'UNEXPECTED_OR_CHANGED_STAGING_ROW',
        TO_VARCHAR(d.order_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM orders_staging
        MINUS
        SELECT * FROM orders_source
    ) d

    UNION ALL

    SELECT
        'stg_lineitem',
        'SOURCE_ROW_MISSING_OR_CHANGED',
        TO_VARCHAR(d.order_key),
        TO_VARCHAR(d.line_number)
    FROM (
        SELECT * FROM lineitem_source
        MINUS
        SELECT * FROM lineitem_staging
    ) d

    UNION ALL

    SELECT
        'stg_lineitem',
        'UNEXPECTED_OR_CHANGED_STAGING_ROW',
        TO_VARCHAR(d.order_key),
        TO_VARCHAR(d.line_number)
    FROM (
        SELECT * FROM lineitem_staging
        MINUS
        SELECT * FROM lineitem_source
    ) d

    UNION ALL

    SELECT
        'stg_part',
        'SOURCE_ROW_MISSING_OR_CHANGED',
        TO_VARCHAR(d.part_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM part_source
        MINUS
        SELECT * FROM part_staging
    ) d

    UNION ALL

    SELECT
        'stg_part',
        'UNEXPECTED_OR_CHANGED_STAGING_ROW',
        TO_VARCHAR(d.part_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM part_staging
        MINUS
        SELECT * FROM part_source
    ) d

    UNION ALL

    SELECT
        'stg_partsupp',
        'SOURCE_ROW_MISSING_OR_CHANGED',
        TO_VARCHAR(d.part_key),
        TO_VARCHAR(d.supplier_key)
    FROM (
        SELECT * FROM partsupp_source
        MINUS
        SELECT * FROM partsupp_staging
    ) d

    UNION ALL

    SELECT
        'stg_partsupp',
        'UNEXPECTED_OR_CHANGED_STAGING_ROW',
        TO_VARCHAR(d.part_key),
        TO_VARCHAR(d.supplier_key)
    FROM (
        SELECT * FROM partsupp_staging
        MINUS
        SELECT * FROM partsupp_source
    ) d

    UNION ALL

    SELECT
        'stg_supplier',
        'SOURCE_ROW_MISSING_OR_CHANGED',
        TO_VARCHAR(d.supplier_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM supplier_source
        MINUS
        SELECT * FROM supplier_staging
    ) d

    UNION ALL

    SELECT
        'stg_supplier',
        'UNEXPECTED_OR_CHANGED_STAGING_ROW',
        TO_VARCHAR(d.supplier_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM supplier_staging
        MINUS
        SELECT * FROM supplier_source
    ) d

    UNION ALL

    SELECT
        'stg_nation',
        'SOURCE_ROW_MISSING_OR_CHANGED',
        TO_VARCHAR(d.nation_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM nation_source
        MINUS
        SELECT * FROM nation_staging
    ) d

    UNION ALL

    SELECT
        'stg_nation',
        'UNEXPECTED_OR_CHANGED_STAGING_ROW',
        TO_VARCHAR(d.nation_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM nation_staging
        MINUS
        SELECT * FROM nation_source
    ) d

    UNION ALL

    SELECT
        'stg_region',
        'SOURCE_ROW_MISSING_OR_CHANGED',
        TO_VARCHAR(d.region_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM region_source
        MINUS
        SELECT * FROM region_staging
    ) d

    UNION ALL

    SELECT
        'stg_region',
        'UNEXPECTED_OR_CHANGED_STAGING_ROW',
        TO_VARCHAR(d.region_key),
        CAST(NULL AS VARCHAR)
    FROM (
        SELECT * FROM region_staging
        MINUS
        SELECT * FROM region_source
    ) d

),

-- =========================================================
-- PRIMARY KEY DUPLICATE VALIDATION
-- =========================================================

all_keys AS (

    SELECT 'customer' AS model_name, 'SOURCE' AS layer,
        TO_VARCHAR(customer_key) AS key_1,
        CAST(NULL AS VARCHAR) AS key_2
    FROM customer_source

    UNION ALL

    SELECT 'customer', 'STAGING',
        TO_VARCHAR(customer_key), CAST(NULL AS VARCHAR)
    FROM customer_staging

    UNION ALL

    SELECT 'orders', 'SOURCE',
        TO_VARCHAR(order_key), CAST(NULL AS VARCHAR)
    FROM orders_source

    UNION ALL

    SELECT 'orders', 'STAGING',
        TO_VARCHAR(order_key), CAST(NULL AS VARCHAR)
    FROM orders_staging

    UNION ALL

    SELECT 'lineitem', 'SOURCE',
        TO_VARCHAR(order_key), TO_VARCHAR(line_number)
    FROM lineitem_source

    UNION ALL

    SELECT 'lineitem', 'STAGING',
        TO_VARCHAR(order_key), TO_VARCHAR(line_number)
    FROM lineitem_staging

    UNION ALL

    SELECT 'part', 'SOURCE',
        TO_VARCHAR(part_key), CAST(NULL AS VARCHAR)
    FROM part_source

    UNION ALL

    SELECT 'part', 'STAGING',
        TO_VARCHAR(part_key), CAST(NULL AS VARCHAR)
    FROM part_staging

    UNION ALL

    SELECT 'partsupp', 'SOURCE',
        TO_VARCHAR(part_key), TO_VARCHAR(supplier_key)
    FROM partsupp_source

    UNION ALL

    SELECT 'partsupp', 'STAGING',
        TO_VARCHAR(part_key), TO_VARCHAR(supplier_key)
    FROM partsupp_staging

    UNION ALL

    SELECT 'supplier', 'SOURCE',
        TO_VARCHAR(supplier_key), CAST(NULL AS VARCHAR)
    FROM supplier_source

    UNION ALL

    SELECT 'supplier', 'STAGING',
        TO_VARCHAR(supplier_key), CAST(NULL AS VARCHAR)
    FROM supplier_staging

    UNION ALL

    SELECT 'nation', 'SOURCE',
        TO_VARCHAR(nation_key), CAST(NULL AS VARCHAR)
    FROM nation_source

    UNION ALL

    SELECT 'nation', 'STAGING',
        TO_VARCHAR(nation_key), CAST(NULL AS VARCHAR)
    FROM nation_staging

    UNION ALL

    SELECT 'region', 'SOURCE',
        TO_VARCHAR(region_key), CAST(NULL AS VARCHAR)
    FROM region_source

    UNION ALL

    SELECT 'region', 'STAGING',
        TO_VARCHAR(region_key), CAST(NULL AS VARCHAR)
    FROM region_staging

),

duplicate_key_issues AS (

    SELECT
        model_name,

        CASE
            WHEN layer = 'SOURCE'
                THEN 'DUPLICATE_SOURCE_KEY'
            ELSE 'DUPLICATE_STAGING_KEY'
        END AS validation_issue,

        key_1,
        key_2

    FROM all_keys

    GROUP BY
        model_name,
        layer,
        key_1,
        key_2

    HAVING COUNT(*) > 1

)

-- =========================================================
-- FINAL TEST RESULTS
-- =========================================================

SELECT
    model_name,
    validation_issue,
    key_1,
    key_2

FROM row_differences

UNION ALL

SELECT
    model_name,
    validation_issue,
    key_1,
    key_2

FROM duplicate_key_issues
