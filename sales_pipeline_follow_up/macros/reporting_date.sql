{#- The reporting date as a SQL date literal, taken from the reporting_date var. -#}
{% macro reporting_date() -%}
    cast('{{ var("reporting_date") }}' as date)
{%- endmacro %}
