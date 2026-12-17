#!/usr/bin/env bash

# Alert on tables that weren't modified recently
# bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/dwh_monitoring/scheduler/execute_kpi_monitoring.sh
cd "$(dirname "$0")/../../.."
export PYTHONPATH=utilities

python3 jobs/dwh_monitoring/kpis_monitoring.py  ppltx-tutorial-dev-ilya --etl-name kpis --etl-action daily
