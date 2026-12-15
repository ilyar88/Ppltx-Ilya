/*
 KPI Name
 {kpis_name}
 
 Description
 {description}
 
 run_time
 {run_time}
 */
SELECT abs((t_installs - { d1 }) / { d1 }) > { thresh_in_percent } as raise_flag,
    "{kpis_name}" as kpi,
    dt,
    t_installs as metric,
    { d1 } as previous_metric,
    "{project}.{dataset}.{table_id}" as table_name --  DAU / d1 > 1.1 as raise_flag
FROM -- {project}.{dataset}.{table_id}
    (
        SELECT dt,
            t_installs,
            LAG(t_installs, 1) over (
                order by dt
            ) as { d1 }
        FROM (
                SELECT last_activity_dt as dt,
                    count(1) as t_installs
                FROM `{project}.{dataset}.{table_id}`
                group by all
                order by 1 desc
                limit 5
            )
    )
order by dt desc
limit 1