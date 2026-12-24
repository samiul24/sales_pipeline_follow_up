{{ config(
    materialized='external',
    location='dashboard/data/fct_sales_pipeline_health.csv',
    format='csv',
    schema='exports'
) }}

-- Portable CSV extract of the mart, for tools without a DuckDB driver.
-- The Power BI dashboard reads the mart directly from DuckDB over ODBC, not this file.
-- Written on every `dbt build`, so it always matches the governed mart.
select * from {{ ref('fct_sales_pipeline_health') }}
