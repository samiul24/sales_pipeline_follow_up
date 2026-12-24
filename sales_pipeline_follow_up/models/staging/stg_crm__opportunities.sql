with source as (
    select * from {{ ref('src_crm_opportunities') }}
)

select
    trim(opportunity_id)                    as opportunity_id,
    trim(opportunity_name)                  as opportunity_name,
    trim(owner_id)                          as owner_id,
    cast(amount as decimal(18, 2))          as amount,
    cast(created_at as timestamp)           as created_at,
    cast(created_at as date)                as created_date,
    coalesce(is_test_record, false)         as is_test_record
from source
