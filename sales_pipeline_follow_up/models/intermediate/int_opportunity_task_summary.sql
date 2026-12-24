-- Task activity rolled up to one row per opportunity that has at least one task,
-- as of the reporting_date var:
--   * tasks created after the reporting date are ignored;
--   * a task completed after the reporting date was still open on the reporting date.

with tasks as (
    select * from {{ ref('stg_crm__tasks') }}
    where cast(created_at as date) <= {{ reporting_date() }}
),

tasks_as_of as (
    select
        opportunity_id,
        created_at,
        due_date,
        -- Open on the reporting date: status is not Completed, or it was completed later.
        task_status
            or coalesce(cast(completed_at as date) > {{ reporting_date() }}, false)
                                                                    as task_status,
        completed_at
    from tasks
),

summary as (
    select
        opportunity_id,
        count(*)                                                    as total_task_count,
        count(*) filter (where task_status)                         as open_task_count,
        count(*) filter (
            where task_status
              and due_date is not null
              and due_date < {{ reporting_date() }}
        )                                                           as overdue_task_count,
        count(*) filter (where not task_status)                     as completed_task_count,
        max(completed_at) filter (where not task_status)            as latest_task_completed_at,
        max(created_at)                                             as latest_task_created_at
    from tasks_as_of
    group by opportunity_id
)

select
    *,
    -- Latest task activity: the most recent completion when any task is completed,
    -- otherwise the most recent task creation.
    case
        when completed_task_count > 0 then latest_task_completed_at
        else latest_task_created_at
    end                                                             as latest_task_activity_at
from summary
