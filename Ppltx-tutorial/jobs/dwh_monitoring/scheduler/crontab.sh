# Final project - DWH monitoring. Paste into `crontab -e`, don't run with bash
# m h  dom mon dow   command
#Daily table info
0 8 * * 0  bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/dwh_monitoring/scheduler/execute_daily_dwh_monitoring.sh

#Daily Logs monitor
10 8 * * 0  bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/dwh_monitoring/scheduler/execute_log_monitoring.sh

#Daily tables monitor
15 8 * * 0  bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/dwh_monitoring/scheduler/execute_kpi_monitoring.sh
