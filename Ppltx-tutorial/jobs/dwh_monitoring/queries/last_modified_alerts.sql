/*
KPI Name
{kpis_name}

Description
{description}

run_time
{run_time}
*/

SELECT
  true as raise_flag,
  dt,
  case
    when date_diff(current_date(), date(modified), day) > {days} then "Not Updated more than {days} days"
    when date(created) = date(modified) then "Single day table"
  end as alert_reason,
  name,
FROM (
  -- the latest run of daily_db_monitor.py
  SELECT
    date(run_time) as dt,
    concat(project_id, '.', dataset_id, '.', table_id) as name,
    created,
    modified
  FROM
    `{project}.bi_final_project.tables_in_project`
  QUALIFY run_time = max(run_time) over ()
)
WHERE
  date_diff(current_date(), date(modified), day) > {days}
  OR date(created) = date(modified)
ORDER BY
  modified
