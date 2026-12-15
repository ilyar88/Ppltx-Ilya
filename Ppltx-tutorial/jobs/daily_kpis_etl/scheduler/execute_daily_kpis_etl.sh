#!/usr/bin/env bash

#  ╔═══════════════════════════════════════════╗
#  ║    final project - Run daily KPIs ETL     ║
#  ╚═══════════════════════════════════════════╝

# Run the python script according to our configuration
cd "$(dirname "$0")/../../.."
export PYTHONPATH=utilities

# bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_daily_kpis_etl.sh


python3 jobs/daily_kpis_etl/daily_kpis_etl.py  ppltx-tutorial-dev-ilya --etl-name daily_kpis --etl-action daily


#get query logs
#ls -al ~/workspace/Ppltx-Ilya/temp/logs/Ppltx-tutorial/jobs/daily_kpis_etl/

# bq head -n=5 ppltx-tutorial-dev-ilya:fp_daily_kpis_etl.daily_user_panel