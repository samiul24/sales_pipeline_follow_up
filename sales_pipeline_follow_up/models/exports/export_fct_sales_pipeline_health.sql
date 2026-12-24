{{ config(
    materialized='external',
    location='dashboard/data/fct_sales_pipeline_health.csv',
    format='csv',
    schema='exports'
) }}
select * from {{ ref('fct_sales_pipeline_health') }}
