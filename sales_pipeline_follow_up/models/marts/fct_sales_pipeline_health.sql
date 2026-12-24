-- Sales pipeline health: one row per opportunity, evaluated as of the reporting_date var.

{% set stale_days = var('stale_threshold_days') %}
{% set recent_days = var('recent_follow_up_days') %}

with opportunities as (
    select * from {{ ref('int_opportunities_enriched') }}
),

latest_stage as (
    select * from {{ ref('int_opportunity_latest_stage') }}
),

task_summary as (
    select * from {{ ref('int_opportunity_task_summary') }}
),

joined as (
    select
        o.opportunity_id,
        o.opportunity_name,
        o.owner_id,
        o.owner_name,
        o.owner_role,
        o.is_owner_active,
        o.team_lead,
        o.amount,
        o.created_at,
        o.created_date,
        o.is_test_record,

        ls.latest_stage,
        {{ pipeline_category('ls.latest_stage') }}                      as pipeline_category,
        ls.latest_stage_changed_at,
        date_diff('day', cast(ls.latest_stage_changed_at as date), {{ reporting_date() }})
                                                                        as days_in_current_stage,

        coalesce(ts.open_task_count, 0)                                 as open_task_count,
        coalesce(ts.overdue_task_count, 0)                              as overdue_task_count,
        ts.latest_task_activity_at,
        date_diff('day', cast(ts.latest_task_activity_at as date), {{ reporting_date() }})
                                                                        as days_since_last_task_activity
    from opportunities as o
    left join latest_stage as ls
        on o.opportunity_id = ls.opportunity_id
    left join task_summary as ts
        on o.opportunity_id = ts.opportunity_id
),

flags as (
    select
        *,
        (
            not is_test_record
            and is_owner_active
            and owner_role in ('Sales Representative', 'Sales Manager')
            and pipeline_category = 'active'
        )                                                               as is_eligible_active,
        -- No task activity at all counts as no recent follow-up.
        coalesce(days_since_last_task_activity <= {{ recent_days }}, false)
                                                                        as has_recent_follow_up,
        overdue_task_count > 0                                          as has_overdue_tasks
    from joined
),

final as (
    select
        *,
        is_eligible_active and days_in_current_stage > {{ stale_days }} as is_stale
    from flags
)

select
    -- identifiers
    opportunity_id,
    opportunity_name,

    -- ownership
    owner_id,
    owner_name,
    owner_role,
    is_owner_active,
    team_lead,

    -- opportunity attributes
    latest_stage,
    case latest_stage
        when 'New' then 1
        when 'Qualified' then 2
        when 'Proposal' then 3
        when 'Negotiation' then 4
        when 'On Hold' then 5
        when 'Closed Won' then 6
        when 'Closed Lost' then 7
        else 99
    end                                                                 as stage_sort_order,
    pipeline_category,
    amount,
    created_at,
    created_date,
    is_test_record,

    -- stage timing
    latest_stage_changed_at,
    days_in_current_stage,

    -- pipeline flags
    is_eligible_active,
    is_stale,

    -- task activity
    open_task_count,
    overdue_task_count,
    has_overdue_tasks,
    latest_task_activity_at,
    days_since_last_task_activity,
    has_recent_follow_up,

    -- follow-up
    is_eligible_active
        and (is_stale or has_overdue_tasks or not has_recent_follow_up)
                                                                        as requires_follow_up,
    case
        when not is_eligible_active then 'Not eligible'
        when is_stale or has_overdue_tasks or not has_recent_follow_up then 'Requires follow-up'
        else 'On track'
    end                                                                 as follow_up_status,
    case
        when is_eligible_active
         and (is_stale or has_overdue_tasks or not has_recent_follow_up)
        then concat_ws('; ',
            case when is_stale then 'Stale in stage' end,
            case when has_overdue_tasks then 'Overdue tasks' end,
            case when not has_recent_follow_up then 'No recent follow-up' end
        )
    end                                                                 as follow_up_reason,

    {{ reporting_date() }}                                              as reporting_date
from final
