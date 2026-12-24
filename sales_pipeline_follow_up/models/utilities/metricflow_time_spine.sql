{{ config(materialized='table', schema='utilities') }}

-- Daily time spine required by the dbt Semantic Layer (MetricFlow).
select cast(day as date) as date_day
from generate_series(date '2025-01-01', date '2027-12-31', interval 1 day) as t(day)
