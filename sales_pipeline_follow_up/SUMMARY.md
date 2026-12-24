# Summary: Sales Pipeline Follow-up
Full detail is in README.md

# Model design and final grain
The four source CSVs are loaded as seeds, cleaned in staging views, and combined in intermediate views. Finally feed one mart table, `fct_sales_pipeline_health`.

# Final grain: one row per CRM opportunity
Test, closed and unmapped opportunities are kept, and flags such as `is_eligible_active`, `is_stale` and `requires_follow_up` apply the business rules.

# Limitations and follow-up work
- The mart shows one reporting date, and the sources keep no history of owners or amounts.
- The missing owner, missing amount, unmapped stage and tasks without an opportunity should be fixed in the CRM.
