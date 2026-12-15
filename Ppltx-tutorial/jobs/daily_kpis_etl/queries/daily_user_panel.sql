/*
run_time
{run_time}

*/

create or replace table `{project}.{dataset_dst}.{kpis_name}_inc`
partition by dt
options (description = "{description}")
as
SELECT
  user_id,
  DATE(time) AS dt,
  Count(1) as t_events,
  SUM(coins_added) as t_coins_added
FROM
  `{project}.{dataset_src}.{table_src}`
 where date(time) >= date("{date}")
GROUP BY
  all;


--clear the recent 2 days from the daily_user_panel
delete from `{project}.{dataset_dst}.{kpis_name}`
where dt >= date("{date}") ;


--insert the incremental table into the panel
insert into `{project}.{dataset_dst}.{kpis_name}`
SELECT *
FROM `{project}.{dataset_dst}.{kpis_name}_inc`


/*
--Validation - data distribution

SELECT
  dt,
  COUNT(1) AS t_events
FROM
  `{project}.{dataset_dst}.{kpis_name}`
GROUP BY
  1
ORDER BY
  1 desc
limit 10
*/
