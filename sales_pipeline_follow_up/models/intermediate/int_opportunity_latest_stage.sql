with stage_history as (
    select * from {{ ref('stg_crm__opportunity_stage_history') }}
),

ranked as (
    select
        opportunity_id,
        stage_name,
        changed_at,
        row_number() over (
            partition by opportunity_id
            order by changed_at desc, stage_event_id desc
        ) as stage_rank
    from stage_history
)

select
    opportunity_id,
    stage_name                              as latest_stage,
    changed_at                              as latest_stage_changed_at
from ranked
where stage_rank = 1
