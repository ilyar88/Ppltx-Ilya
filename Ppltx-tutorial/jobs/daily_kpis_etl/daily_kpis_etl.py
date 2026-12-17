#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
Free text

Run Commands


python3 jobs/daily_kpis_etl/daily_kpis_etl.py  ppltx-tutorial-dev-ilya --etl-name daily_kpis --etl-action daily --days-back 1


python3 jobs/daily_kpis_etl/daily_kpis_etl.py  ppltx-tutorial-dev-ilya --etl-name daily_kpis --etl-action daily --dry-run

DELETE FROM `ppltx-tutorial-dev-ilya.gamepltx.fact` WHERE date(time) > "2025-03-17"


SELECT
  *
FROM
  `logs.daily_logs`
  order by ts desc
LIMIT
  1000

"""

from pathlib import Path
import os
import requests
import json
import re
import sys
from google.cloud import bigquery
import argparse
from datetime import datetime, timedelta, date
import uuid
import platform
import pandas as pd


# adapt the env to mac or windows
home = Path(__file__).resolve().parents[3]


# get repository name
repo_name = re.search(r"(.*)[/\\](?:workspace|Ppltx-Ilya)[/\\]([^/\\]+)", __file__).group(2)
repo_tail = re.search(r".*[/\\]"+repo_name+r"[/\\](.+)[/\\]", __file__).group(1)


sys.path.insert(0, str(home / repo_name / "utilities"))
from my_etl_files import get_paths, readJsonFile, ensureDirectory, writeFile, readFile, header
from df_to_string_table import format_dataframe_for_slack

bi_path, bi_auth, data_path, logs_path, folder_name = get_paths(repo_name, home, __file__, repo_tail)

def process_command_line(argv):
    if argv is None:
        argv = sys.argv[1:]
    # initialize the parser object:

    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("project_id", nargs="?", choices=["ppltx-tutorial-dev-ilya",
                                               "ppltx-ba-course", "ppltx-bi-developer"],
                        help="""Operation to perform. The arguments for each option are:
                        Full_Load:   --date""",
                        default="ppltx-tutorial-dev-ilya")
    parser.add_argument("--etl-action", choices=["init", "daily", "delete"], default="daily", help="""The action the etl job""")
    parser.add_argument("--etl-name", help="""The name of the etl job""", default="daily_kpis")
    parser.add_argument("--dry-run", help="""if True don't execute the queries""", action="store_true")
    parser.add_argument("--days-back", help="""The number of days we want to go back""",
                        default=1)

    return parser, argparse.Namespace()


parser, flags = process_command_line(sys.argv[1:])
x = sys.argv[1:]
parser.parse_args(x, namespace=flags)

# define the project_id
project_id = flags.project_id
etl_name = flags.etl_name
etl_action = flags.etl_action
days_back = int(flags.days_back)

step_id = 0
env_type = 'daily'
log_table = f"{project_id}.logs.daily_logs"

ensureDirectory(logs_path)
ensureDirectory(data_path)

# Construct a BigQuery client object.
client = bigquery.Client(project=project_id)

# Get dates
date_today = date.today()
run_time = datetime.now()
y_m_d = (date_today + timedelta(days=-days_back)).strftime("%Y-%m-%d")
ymd = y_m_d.replace("-", "")


# init log dict
log_dict = {'ts': datetime.now(),
            'dt': datetime.now().strftime("%Y-%m-%d"),
            'uid': str(uuid.uuid4())[:8],
            'username': platform.node(),
            'job_name': etl_name,
            'job_type': etl_action,
            'file_name': os.path.basename(__file__),
            'step_name': 'start',
            'step_id': step_id,
            'log_type': env_type,
            'message': str(x)
            }


# functions
def set_log(log_dict, step, log_table=log_table):
    log_dict['step_name'] = step
    log_dict['step_id'] += 1
    log_dict['ts'] = datetime.now()
    log_dict['dt'] = datetime.now().strftime("%Y-%m-%d")
    job = client.load_table_from_dataframe(pd.DataFrame(log_dict, index=[0]), log_table)
    job.result() # Wait for the job to complete.


if not flags.dry_run:
    client.create_dataset(f"{project_id}.logs", exists_ok=True)  # the log table needs the dataset
    set_log(log_dict, "start")



# get kpis configuration
kpis_configuration = readJsonFile(folder_name / f"config/{etl_name}_config.json")

# dictionary for queries
query_dict = {}
failed_kpis = []

# Iterate all the KPIs groups in the conf
for kpis_group_name, group_conf in kpis_configuration.items():
    header(kpis_group_name)

    query_params_base = { "date" : y_m_d,
                          "run_time" : run_time,
                          "project": project_id
    }

    for kpis_name, kpis_conf in group_conf["kpis"].items():
        print(kpis_name)
        if not kpis_conf["isEnable"]:
            continue

        query_sql = readFile(folder_name / f"queries/{kpis_name}.sql")

        query_params_base["kpis_name"] = kpis_name

        # enriched query params
        query_params = query_params_base
        query_params.update(kpis_conf)
        # use only the table `<project>.gamepltx.fact` as the source
        query_params.update(dataset_src="gamepltx", table_src="fact")

        # assign the params to the base query
        query = query_sql.format(**query_params)

        # Write query to log

        writeFile(logs_path / f"{kpis_name}.sql", query)

        # run the query
        if not flags.dry_run:
            try:
                job_id = client.query(query)
                # query_df = job_id.to_dataframe()
                query_dict[kpis_name] = {}
                # get job details
                job_id.result()  # wait for the query, so errors are caught here
                # save a preview of the KPI table to temp/data and show it in the terminal
                query_df = client.query(f"SELECT * FROM `{project_id}.{kpis_conf['dataset_dst']}.{kpis_name}` LIMIT 10").to_dataframe()
                query_df.to_csv(data_path / f"{kpis_name}.csv", index=False)
                print(query_df)

                # union the queries results
                # if len(query_dict.keys()) == 1:
                #     df_all = query_df
                # else:
                #     df_all = pd.concat([df_all, query_df], ignore_index=True)
            except Exception as s:
                failed_kpis.append(kpis_name)
                msg_error = f"The error is {s}"
                header(f"Hi BI Developer we have a problem\nOpen file {str(logs_path)}/{kpis_name}_error.md")
                print(msg_error)
                writeFile(logs_path / f"{kpis_name}_error.md", msg_error)
                # To send alert in Slack


if not flags.dry_run:
    set_log(log_dict, "error" if failed_kpis else "end")

if failed_kpis:
    sys.exit(f"Failed KPIs: {failed_kpis}")