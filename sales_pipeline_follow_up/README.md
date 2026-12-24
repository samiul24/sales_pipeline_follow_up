# Sales Pipeline Follow-up — dbt project
A governed dataset, semantic metrics and a one-page Power BI dashboard that help Sales
Operations find active opportunities that need follow-up.

# Stack: 
- dbt Core 1.12.8  
- dbt-duckdb 1.12.0 (database file sales_pipeline.duckdb)
- Power BI Desktop for the dashboard.

# How to run from bash
pip install "dbt-core==1.12.8" "dbt-duckdb==1.12.0" "dbt-metricflow[dbt-duckdb]==0.16.0"
export DBT_PROFILES_DIR=.         
dbt deps
dbt build                          
mf validate-configs                
mf query --metrics stale_pipeline_amount,stale_pipeline_rate --group-by opportunity__team_lead

# Reporting date:
- Reporting date: I raised this with the client, who asked me to decide. I understand it as the "as of" date of the dashboard, so I keep it as a dbt variable  with default `2026-08-20`, the latest activity in the data. All stale, overdue and recent follow-up rules use this date, and Power BI shows the result.
dbt build --vars '{reporting_date: "2026-09-01"}'

# Model design and final grain
- seeds: The four source CSVs with explicit column types (`_seeds.yml`). 
- staging: 1 to 1 with sources: trimming, typing, task_status as open-task flag, drop tasks without an opportunity.
- intermediate: Latest stage per opportunity + owner join.
- marts: All opportunities are kept (test, closed, unknown). 

# Semantic model
- Semantic model `sales_pipeline_health` on `fct_sales_pipeline_health`
- Primary entity: `opportunity` (`opportunity_id`)
- Dimensions: team lead, owner name, owner role, owner active, opportunity name, latest stage, pipeline category, eligibility, stale, overdue, recent follow-up, requires follow-up, follow-up status.

# Main metrics
- Eligible active pipeline amount: the total amount of opportunities that count as active pipeline. An opportunity counts if it is not a test record, its owner exists, is active and is a Sales Representative or Sales Manager, and its stage is an active one.
- Stale pipeline amount: the part of the eligible amount that has been in the same stage for more than 14 days as of the reporting date.
- Stale opportunity count: the number of eligible opportunities that are stale.
- Stale pipeline rate: the stale pipeline amount divided by the eligible active pipeline amount.
- Pipeline requiring follow-up amount: the eligible amount that needs attention because the opportunity is stale, has at least one overdue task, or has had no recent follow-up.

# Exposure
- sales_pipeline_follow_up_dashboard (`models/marts/exposures.yml`), type dashboard, depends on the mart (read by Power BI over ODBC) and the five KPI metrics.

# Dashboard (Power BI)
- KPI summary - the five metrics
- Team-lead comparison - eligible, stale and follow-up pipeline amount by team lead.
- Pipeline bottleneck - eligible and stale amount by current stage (funnel order) with average days in stage as a line.
- Follow-up queue - opportunity, owner, team lead, stage, amount, days in stage, open and overdue tasks and the follow-up reason, for every opportunity that requires follow-up.
- Observation - It's fully wriiten by handy. If reporting date is change then these observation will not change. But I can generate it dynamically but there is no thresold value that's why observation value written by hand. 
