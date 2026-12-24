-- Opportunities joined to their owner. Owners missing from the directory are kept
-- (left join) and treated as not active.

with opportunities as (
    select * from {{ ref('stg_crm__opportunities') }}
),

sales_people as (
    select * from {{ ref('stg_crm__sales_people') }}
)

select
    o.opportunity_id,
    o.opportunity_name,
    o.owner_id,
    sp.employee_name                        as owner_name,
    sp.role                                 as owner_role,
    coalesce(sp.is_active, false)           as is_owner_active,
    sp.team_lead,
    sp.employee_id is not null              as is_owner_found,
    o.amount,
    o.created_at,
    o.created_date,
    o.is_test_record
from opportunities as o
left join sales_people as sp
    on o.owner_id = sp.employee_id
