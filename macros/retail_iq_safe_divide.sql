{% macro retail_iq_safe_divide(numerator, denominator) %}

    (
        {{ numerator }}
        / NULLIF({{ denominator }}, 0)
    )

{% endmacro %}