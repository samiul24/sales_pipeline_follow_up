-- Latest stage per opportunity, as of the reporting_date var.
-- Stage changes dated after the reporting date are ignored, so a back-dated run
-- sees the pipeline exactly as it was on that day.
-- Ties on changed_at (e.g. two events logged in the same second) are broken by the
-- higher stage_event_id, i.e. the event recorded last.

with stage_history as (
    select * from {{ ref('stg_crm__opportunity_stage_history') }}
    where cast(changed_at as date) <= {{ reporting_date() }}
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
