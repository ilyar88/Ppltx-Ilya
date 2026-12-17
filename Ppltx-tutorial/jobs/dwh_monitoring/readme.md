# Database Monitoring
## Final project - 1

### Background
BigQuery public project contains many datasets,

It is impossible to monitor when each table had been updated

and what is the info on each table.

As a BI developer you have been requested to develop a daily job
which will monitor this data warehouse.

The job will extract the info on all the tables,

you need to define which properties you would like to extract and where to
save it.

### Action Items:
1. Define the KPIs you want to extract
2. Develop the python script which execute this operation
3. Draw a chart flow for the whole process
4. Which features will you add to the process?


## Solution
1. KPIs
- Created
- Last modified
- Number of rows
- Total logical bytes

## source
for the code I use

[list_datasets & table](https://cloud.google.com/bigquery/docs/listing-datasets?_gl=1*1vq5pf1*_ga*MTM4MzI5MzEzMC4xNjgyOTY5Mjg0*_ga_WH2QY8WWF5*MTcxNDEzNDg4OC4zMzUuMS4xNzE0MTM0ODkwLjAuMC4w&_ga=2.201461457.-1383293130.1682969284&_gac=1.250161012.1712762613.CjwKCAjw8diwBhAbEiwA7i_sJVC0mFm6ukT01fLnYjdpPFnVGXHLIaf5VMiq6ixoNfetlBqNOJkPEhoCug0QAvD_BwE#python)

[get table info](https://cloud.google.com/bigquery/docs/tables#get_information_about_tables)

[load df to table](https://cloud.google.com/bigquery/docs/samples/bigquery-load-table-dataframe?_gl=1*yln1py*_ga*MTM4MzI5MzEzMC4xNjgyOTY5Mjg0*_ga_WH2QY8WWF5*MTcxNDE0NDQ0NS4zMzcuMS4xNzE0MTQ0NDgxLjAuMC4w&_ga=2.223471067.-1383293130.1682969284&_gac=1.191620568.1712762613.CjwKCAjw8diwBhAbEiwA7i_sJVC0mFm6ukT01fLnYjdpPFnVGXHLIaf5VMiq6ixoNfetlBqNOJkPEhoCug0QAvD_BwE)

Process
For given project_id
we need to extract (list) all the datasets
for each dataset we need to list all the tables
and for each table extract the info
save all the data into a table in our project


create schema bi_final_project OPTIONS( description = 'Contains tables from final project')

## Run (from the Ppltx-tutorial folder, use `python` on Windows)
```bash
python3 jobs/dwh_monitoring/daily_dwh_monitoring.py
python3 jobs/dwh_monitoring/logs_monitoring.py
python3 jobs/dwh_monitoring/kpis_monitoring.py
```
On the VM the schedule is in `jobs/dwh_monitoring/scheduler/crontab.sh` - paste it into `crontab -e`.

## Data sample
```bash
bq head -n=5 ppltx-tutorial-dev-ilya:bi_final_project.tables_in_project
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
  AND job_name = 'dwh_monitoring'
  AND file_name = 'daily_dwh_monitoring.py'
  AND step_name = 'end'
  -- AND message like ''
ORDER BY
  ts desc
  Limit 10
```
