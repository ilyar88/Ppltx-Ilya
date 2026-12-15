/*
run_time
{run_time}

*/

-- incremental data of today and yesterday
create or replace table `{project}.{dataset_dst}.{kpis_name}_inc`
options (description = "{description}")
as
SELECT
  user_id,
  DATE(MAX(time)) AS last_activity_dt
FROM
  `{project}.{dataset_src}.{table_src}`
  where date(time) >= date("{date}")
GROUP BY
  1;


--update the last activity of the existing users and insert the new users
merge `{project}.{dataset_dst}.{kpis_name}` as t
using `{project}.{dataset_dst}.{kpis_name}_inc` as s
on t.user_id = s.user_id
when matched then
  update set t.last_activity_dt = s.last_activity_dt
when not matched then
  insert (user_id, last_activity_dt) values (s.user_id, s.last_activity_dt)


/*
--Validation - data distribution

SELECT
  last_activity_dt,
  COUNT(1) AS t_users
FROM
  `{project}.{dataset_dst}.{kpis_name}`
GROUP BY
  1
ORDER BY
  1 desc
limit 10


*/
