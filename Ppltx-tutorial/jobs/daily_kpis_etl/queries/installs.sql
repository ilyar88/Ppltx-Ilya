/*
run_time
{run_time}

*/

-- incremental data of today and yesterday
create or replace table `{project}.{dataset_dst}.{kpis_name}_inc`
partition by install_dt
options (description = "{description}")
as
SELECT
  user_id,
  DATE(MIN(time)) AS install_dt
FROM
  `{project}.{dataset_src}.{table_src}`
  where date(time) >= date("{date}")
--  where date(time) <= date("{date}")
GROUP BY
  1;


--insert new users into the install panel
insert into  `{project}.{dataset_dst}.{kpis_name}`
SELECT
  user_id,
  a.install_dt,
  -- b.install_dt
FROM
  `{project}.{dataset_dst}.{kpis_name}_inc` as a
  left join  `{project}.{dataset_dst}.{kpis_name}` as b
  using(user_id)
  where b.user_id is null


/*
--Validation - data distribution

SELECT
  install_dt,
  COUNT(1) AS t_events
FROM
  `{project}.{dataset_dst}.{kpis_name}`
GROUP BY
  1
ORDER BY
  1 desc
limit 10


*/