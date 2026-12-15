#!/usr/bin/env bash

#  ╔═══════════════════════════════════════════╗
#  ║  final project - Run daily kpi monitoring ║
#  ╚═══════════════════════════════════════════╝

# Run the python script according to our configuration
cd "$(dirname "$0")/../../.."
export PYTHONPATH=utilities
# bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_kpi_monitoring.sh

python3 jobs/daily_kpis_etl/kpis_monitoring.py  ppltx-tutorial-dev-ilya --etl-name kpis --etl-action daily

#get error files
#ls -al ~/workspace/Ppltx-Ilya/temp/logs/Ppltx-tutorial/jobs/daily_kpis_etl/
#get error file
#cat ~/workspace/Ppltx-Ilya/temp/logs/Ppltx-tutorial/jobs/daily_kpis_etl/kpis_monitoring_msg.md
