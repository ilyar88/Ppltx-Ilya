#!/usr/bin/env bash

# Collect the info of all tables
# bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/dwh_monitoring/scheduler/execute_daily_dwh_monitoring.sh
cd "$(dirname "$0")/../../.."
export PYTHONPATH=utilities

python3 jobs/dwh_monitoring/daily_dwh_monitoring.py  ppltx-tutorial-dev-ilya
