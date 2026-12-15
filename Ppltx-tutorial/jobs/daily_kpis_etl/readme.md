# Daily Aggregated KPIs ETL

This is a task from the final project.

## Description
Develop a Daily Aggregation ETL
Which aggregate data from Mobile gaming App.

You should define the KPIs you want to calculate.

Table source:
```dtd
`ppltx-tutorial-dev-ilya.gamepltx.fact`
```


## Job description
The daily ETL will run on a daily basis and will calculate the predefined KPIs

## KPIs
- Installs
- Daily User Panel 
- Last activity

## Commands
create schema 
```dtd
create schema fp_daily_kpis_etl options (description="contains tables of the daily kpis")
```


delete data from today
```dtd
delete from  `ppltx-tutorial-dev-ilya.fp_daily_kpis_etl.daily_user_panel`   where  dt = current_date();
delete from  `ppltx-tutorial-dev-ilya.fp_daily_kpis_etl.installs`   where  install_dt = current_date();
delete from  `ppltx-tutorial-dev-ilya.fp_daily_kpis_etl.last_activity`   where  last_activity_dt = current_date();

```


## Schedule on VM - Production
create bash file in order to run the scheduled ETL

[Crontab video](https://www.youtube.com/watch?v=Fsj9f-E5kz4&list=PLkKJj26K4JZ3NHY2C-G2MtlQ1EXOnC_tu&index=5)

Execute file name:
09:00

0 9 * * * bash
```bash
bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_daily_kpis_etl.sh
```

### Validation
Check that the ETL had run successfully and generated `end` log 
```bash
bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_log_monitoring.sh
```

Monitor changes in daily KPIs by configuration file 
```bash
bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_kpi_monitoring.sh
```
get error file
```bash
ls -al ~/workspace/Ppltx-Ilya/temp/logs/Ppltx-tutorial/jobs/daily_kpis_etl/
```

### Data sample
```bash
bq head -n=5 ppltx-tutorial-dev-ilya:fp_daily_kpis_etl.daily_user_panel
```


## Logs
get logs
```sql

SELECT
    datetime_diff(current_datetime(), ts, hour) > 24 as raise_flag,
    FORMAT_DATE('%Y-%m-%d %H',ts) AS lt,
    *
FROM
--  `ppltx-tutorial-dev-ilya.logs.log_*`
  `ppltx-tutorial-dev-ilya.logs.daily_logs`
WHERE
  TRUE
  AND job_name = 'daily_kpis'
  AND file_name = 'daily_kpis_etl.py'
  AND step_name = 'end'
  -- AND message like ''
ORDER BY
  ts desc
  Limit 10
```