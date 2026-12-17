#!/usr/bin/env bash

# Alert when the daily job didn't run
# bash ~/workspace/Ppltx-Ilya/Ppltx-tutorial/jobs/dwh_monitoring/scheduler/execute_log_monitoring.sh
cd "$(dirname "$0")/../../.."
export PYTHONPATH=utilities

python3 jobs/dwh_monitoring/logs_monitoring.py  ppltx-tutorial-dev-ilya --etl-name log --etl-action daily
