/*
Make sure that the process run today and calculated the data

*/

SELECT
  *
FROM
  `ppltx-tutorial-dev-ilya.fp_daily_kpis_etl.daily_user_panel`
order by dt desc
limit 5;

SELECT
  *
FROM
  `ppltx-tutorial-dev-ilya.fp_daily_kpis_etl.installs`
order by install_dt desc
limit 5;


SELECT
  *
FROM
  `ppltx-tutorial-dev-ilya.fp_daily_kpis_etl.last_activity`
order by last_activity_dt desc
limit 5;