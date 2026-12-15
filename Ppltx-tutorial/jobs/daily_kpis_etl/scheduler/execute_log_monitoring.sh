#!/usr/bin/env bash

#  ╔═══════════════════════════════════════════╗
#  ║    final project - Run daily Logs monito  ║
#  ╚═══════════════════════════════════════════╝

# Run the python script according to our configuration
cd "$(dirname "$0")/../../.."
export PYTHONPATH=utilities
# bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/daily_kpis_etl/scheduler/execute_log_monitoring.sh

python3 jobs/daily_kpis_etl/logs_monitoring.py  ppltx-tutorial-dev-ilya --etl-name log --etl-action daily --days-back 2