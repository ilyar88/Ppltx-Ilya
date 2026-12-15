@echo off
REM Windows version of execute_daily_kpis_etl.sh
REM Run:  jobs\daily_kpis_etl\scheduler\execute_daily_kpis_etl.bat
cd /d "%~dp0..\..\.."
set PYTHONPATH=utilities
python jobs/daily_kpis_etl/daily_kpis_etl.py ppltx-tutorial-dev-ilya --etl-name daily_kpis --etl-action daily %*
