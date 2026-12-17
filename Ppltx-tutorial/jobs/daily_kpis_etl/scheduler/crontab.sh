#  ╔═══════════════════════════════════════════╗
#  ║  final project - All jobs - Run daily kpi ║
#  ╚═══════════════════════════════════════════╝
#
# m h  dom mon dow   command
#Daily Aggregation
0 9 * * *  bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_daily_kpis_etl.sh

#Daily Logs monitor
10 9 * * *  bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_log_monitoring.sh

#Daily KPIs monitor
15 9 * * *  bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_kpi_monitoring.sh

