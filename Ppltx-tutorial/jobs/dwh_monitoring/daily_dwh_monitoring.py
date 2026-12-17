#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
Description
-----------
The job will extract the info on all the tables in the projects datasets

Reference
---------
in the readme file

Execution
---------

python3 Ppltx-tutorial/jobs/dwh_monitoring/daily_dwh_monitoring.py
python3 Ppltx-tutorial/jobs/dwh_monitoring/daily_dwh_monitoring.py ppltx-tutorial-dev-ilya --table-override
python3 Ppltx-tutorial/jobs/dwh_monitoring/daily_dwh_monitoring.py bigquery-public-data --table-override


bq show ppltx-tutorial-dev-ilya:bi_final_project.tables_in_project
bq rm  ppltx-tutorial-dev-ilya:bi_final_project.tables_in_project
bq rm -f ppltx-tutorial-dev-ilya:bi_final_project.tables_in_project

bq show ppltx-tutorial-dev-ilya:logs

bq query 'SELECT * FROM `ppltx-tutorial-dev-ilya.logs.daily_logs` ORDER BY ts DESC LIMIT  10'

QA
--
bq query --use_legacy_sql=false \
'SELECT * FROM  `ppltx-tutorial-dev-ilya.logs.daily_logs`
ORDER BY ts DESC LIMIT   3'
"""
from google.cloud import bigquery
import pandas as pd
from datetime import datetime
import sys
import argparse
import uuid
import os
import platform
from pathlib import Path


# paths relative to this file, so it works on Windows and Linux
tutorial_path = Path(__file__).resolve().parents[2]
temp_path = tutorial_path.parent / "temp/data/Ppltx-tutorial/jobs/dwh_monitoring"
sys.path.insert(0, str(tutorial_path / "utilities"))

from my_etl_files import ensureDirectory, writeFile, header


def process_command_line(argv):
    """
    Return a 2-tuple: (settings object, args list).
    `argv` is a list of arguments, or `None` for ``sys.argv[1:]``.
    """
    if argv is None:
        argv = sys.argv[1:]
    # initialize the parser object:
    '''
    parser = optparse.OptionParser(
        formatter=optparse.TitledHelpFormatter(width=78),
        add_help_option=None)
    '''
    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("project_id", nargs="?", choices=["ppltx-tutorial-dev-ilya", "ppltx-ba-course", "bigquery-public-data"],
                        help="""The project whose tables are monitored""",
                        default="ppltx-tutorial-dev-ilya")
    parser.add_argument("--table-override", help="""if True truncate the table""", action="store_true")

    return parser, argparse.Namespace()


parser, flags = process_command_line(sys.argv[1:])
x = sys.argv[1:]
parser.parse_args(x, namespace=flags)

# setup
file_name = os.path.basename(__file__).split(".")[0]
ensureDirectory(f"{temp_path}/{file_name}")
json_file_path = f"{temp_path}/{file_name}/data_to_load.csv"
# define the project_id
project_id = flags.project_id
step_id = 0

if flags.table_override:
    write_disposition = "WRITE_TRUNCATE"
else:
    write_disposition = "WRITE_APPEND"


# Construct a BigQuery client object.
# get the data from this project
client = bigquery.Client(project=project_id)

# client with permission to write
write_project = "ppltx-tutorial-dev-ilya"
client_write = bigquery.Client(project=write_project)
# the log and result tables need their datasets
client_write.create_dataset(f"{write_project}.logs", exists_ok=True)
client_write.create_dataset(f"{write_project}.bi_final_project", exists_ok=True)

log_table = f"{write_project}.logs.daily_logs"

# init log dict
log_dict = {'ts': datetime.now(),
            'dt': datetime.now().strftime("%Y-%m-%d"),
            'uid': str(uuid.uuid4())[:8],
            'username': platform.node(),
            'job_name': 'dwh_monitoring',
            'job_type': 'daily',
            'file_name': os.path.basename(__file__),
            'step_name': 'start',
            'step_id': step_id,
            'log_type': 'daily',
            'message': str(x)
            }


def set_log(log_dict, step, log_table=log_table):
    log_dict['step_name'] = step
    log_dict['step_id'] += 1
    log_dict['ts'] = datetime.now()
    log_dict['dt'] = datetime.now().strftime("%Y-%m-%d")
    job = client_write.load_table_from_dataframe(pd.DataFrame(log_dict, index=[0]), log_table)
    job.result() # Wait for the job to complete.


# start
set_log(log_dict, "start")

# List of all dataset objects
datasets = list(client.list_datasets())  # Make an API request.

# get project name
project = client.project

tables_info_list = []
run_time = datetime.now()
uid = str(uuid.uuid4())[:8]

if datasets:
    header("Datasets in project: `{}`:".format(project))
    for dataset in datasets:
        print("\t{}".format(dataset.dataset_id))
        dataset_id = dataset.dataset_id
        print("Tables contained in `{}.{}`:".format(project, dataset_id))
        # get tables from dataset
        tables = client.list_tables(dataset_id)  # Make an API request.

        # iterate over all tables
        for table_var in tables:
            table_id = "{}.{}.{}".format(table_var.project, table_var.dataset_id, table_var.table_id)
            print("\t\t{}".format(table_id))
            table = client.get_table(table_id)  # Make an API request.
            table_info = {
                "run_time": run_time,
                'uid': uid,
                "project_id": table.project,
                "dataset_id": table.dataset_id,
                "table_id": table.table_id,
                "num_rows": table.num_rows,
                "created": table.created,
                "modified": table.modified,
                "num_bytes": table.num_bytes,
            }
            tables_info_list.append(table_info)

if not tables_info_list:
    error_msg = "{} project does not contain any tables.".format(project)
    print(error_msg)
    log_dict["message"] = error_msg
    set_log(log_dict, "error")
    sys.exit(1)


job_config = bigquery.LoadJobConfig(
    write_disposition=write_disposition
    )


header("project list")
header("Load data to table")

# load tables data into a table
dst_table = f"{write_project}.bi_final_project.tables_in_project"
dataframe = pd.DataFrame(tables_info_list)

# write data to my pc - data folder
# writeJsonFile(json_file_path, dataframe.to_json())
writeFile(json_file_path, dataframe.to_csv())

job = client_write.load_table_from_dataframe(
    dataframe, dst_table, job_config=job_config
    )  # Make an API request.
job.result()  # Wait for the job to complete.

print(
    "Loaded {} rows and {} columns to {}".format(
        len(dataframe), len(dataframe.columns), dst_table
    )
)


print('end')
# End
set_log(log_dict, "end")
