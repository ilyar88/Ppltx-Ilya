/*
exec time
{run_time}
{description}
*/

SELECT
    COALESCE(DATE_DIFF(CURRENT_DATE(), MAX({date_column}), DAY) > {thresh_in_days}, TRUE) AS raise_flag,
    '{table}' AS kpi_name,
    MAX({date_column}) AS last_dt,
    COUNT(1) AS total_rows
FROM
  `{project}.{dataset}.{table}`
