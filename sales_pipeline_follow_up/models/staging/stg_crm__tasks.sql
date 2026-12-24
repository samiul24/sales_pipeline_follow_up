with source as (
    select * from {{ ref('src_crm_tasks') }}
)

select
    trim(task_id)                           as task_id,
    trim(opportunity_id)                    as opportunity_id,
    trim(task_status)                       as task_status_name,
    cast(created_at as timestamp)           as created_at,
    cast(due_date as date)                  as due_date,
    cast(completed_at as timestamp)         as completed_at,
    -- Business rule: a task is open when its status is anything other than Completed.
    coalesce(trim(task_status), '') <> 'Completed' as task_status
from source
-- Tasks without an opportunity cannot be attributed to any pipeline record.
where nullif(trim(opportunity_id), '') is not null
