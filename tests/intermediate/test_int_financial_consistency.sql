
-- Financial validation independently reproduces the
-- two-stage TPC-H truncation convention.
--
-- Stage 1: Apply the discount to gross sales and truncate
-- the resulting net sales to two decimal places.
--
-- Stage 2: Calculate tax-inclusive sales using the
-- already-truncated net sales and truncate again.
--
-- These expressions intentionally remain independent
-- of the model macros to preserve meaningful validation.
--
-- This convention reflects the current Snowflake TPC-H
-- sample dataset and is not a universal accounting rule.

WITH financial_validation AS (

    SELECT
        order_key,
        line_number,

        gross_sales,
        discount_amount,
        net_sales,
        tax_amount,
        total_sales_including_tax,
        estimated_cogs,
        estimated_gross_profit,

        CASE

            WHEN gross_sales < 0
                THEN 'NEGATIVE_GROSS_SALES'

            WHEN net_sales < 0
                THEN 'NEGATIVE_NET_SALES'

            WHEN estimated_cogs < 0
                THEN 'NEGATIVE_ESTIMATED_COGS'

            WHEN discount_amount < 0
                THEN 'NEGATIVE_DISCOUNT'

            WHEN tax_amount < 0
                THEN 'NEGATIVE_TAX'

            WHEN NOT EQUAL_NULL(
                gross_sales,
                extended_price
            )
                THEN 'INVALID_GROSS_SALES'

            WHEN NOT EQUAL_NULL(
                net_sales,
                TRUNC(gross_sales * (1 - discount_rate), 2)
            )
                THEN 'INVALID_NET_SALES'

            WHEN NOT EQUAL_NULL(
                gross_sales - discount_amount,
                net_sales
            )
                THEN 'DISCOUNT_RECONCILIATION_ERROR'

            WHEN NOT EQUAL_NULL(
                total_sales_including_tax,
                TRUNC(net_sales * (1 + tax_rate), 2)
            )
                THEN 'INVALID_TAX_INCLUSIVE_SALES'

            WHEN NOT EQUAL_NULL(
                net_sales + tax_amount,
                total_sales_including_tax
            )
                THEN 'TAX_RECONCILIATION_ERROR'

            WHEN NOT EQUAL_NULL(
                estimated_cogs,
                quantity * unit_supply_cost
            )
                THEN 'COGS_CALCULATION_ERROR'

            WHEN NOT EQUAL_NULL(
                estimated_gross_profit,
                net_sales - estimated_cogs
            )
                THEN 'GROSS_PROFIT_CALCULATION_ERROR'

        END AS validation_issue

    FROM {{ ref('int_order_details') }}

)

SELECT *

FROM financial_validation

WHERE validation_issue IS NOT NULL
