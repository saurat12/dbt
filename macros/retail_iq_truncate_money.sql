{% macro retail_iq_truncate_money(expression, scale=2) %}

    TRUNC(
        {{ expression }},
        {{ scale }}
    )

{% endmacro %}