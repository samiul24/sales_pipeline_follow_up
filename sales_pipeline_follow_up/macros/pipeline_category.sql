{#- Maps a CRM stage name to the Sales Ops pipeline category.
    Any unmapped stage, or a missing stage-history record (null), is "unknown". -#}
{% macro pipeline_category(stage_column) -%}
    case
        when {{ stage_column }} in ('New', 'Qualified', 'Proposal', 'Negotiation') then 'active'
        when {{ stage_column }} = 'On Hold' then 'on_hold'
        when {{ stage_column }} = 'Closed Won' then 'won'
        when {{ stage_column }} = 'Closed Lost' then 'lost'
        else 'unknown'
    end
{%- endmacro %}
