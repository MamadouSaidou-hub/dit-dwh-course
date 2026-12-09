"""
DAG: extract_load
Extracts data from OLTP source and loads into DWH staging schema.
Full-load pattern (truncate + insert) for simplicity in a teaching context.
"""

from datetime import datetime, timedelta
from airflow import DAG
from airflow.providers.postgres.hooks.postgres import PostgresHook
from airflow.operators.python import PythonOperator
import pandas as pd
import logging

logger = logging.getLogger(__name__)

TABLES = ["products", "stores", "customers", "sales"]

default_args = {
    "owner": "dwh-course",
    "depends_on_past": False,
    "email_on_failure": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=2),
}


def extract_and_load(table_name: str, **kwargs):
    """
    Extract a full table from source OLTP and load it
    into the staging schema of the DWH (truncate + insert).
    """
    source_hook = PostgresHook(postgres_conn_id="postgres_source")
    dwh_hook = PostgresHook(postgres_conn_id="postgres_dwh")

    # 1. Extract from source
    logger.info(f"Extracting table '{table_name}' from source...")
    df = source_hook.get_pandas_df(f"SELECT * FROM {table_name}")
    logger.info(f"  → {len(df)} rows extracted")

    if df.empty:
        logger.warning(f"  Table '{table_name}' is empty, skipping load.")
        return

    # 2. Column mapping: source → raw
    raw_table = f"raw.{table_name}"

    # 3. Truncate raw table
    dwh_hook.run(f"TRUNCATE TABLE {raw_table}")
    logger.info(f"  Truncated {raw_table}")

    # 4. Load into raw
    # Get raw columns (minus loaded_at which has a default)
    stg_cols_query = f"""
        SELECT column_name FROM information_schema.columns
        WHERE table_schema = 'raw' AND table_name = '{table_name}'
        AND column_name != 'loaded_at'
        ORDER BY ordinal_position
    """
    stg_cols_df = dwh_hook.get_pandas_df(stg_cols_query)
    stg_columns = stg_cols_df["column_name"].tolist()

    # Keep only columns that exist in both source and staging
    common_cols = [c for c in stg_columns if c in df.columns]
    df_to_load = df[common_cols]

    # Insert row by row via parameterized query (safe for teaching; not perf-optimal)
    conn = dwh_hook.get_conn()
    cursor = conn.cursor()

    cols_str = ", ".join(common_cols)
    placeholders = ", ".join(["%s"] * len(common_cols))
    insert_sql = f"INSERT INTO {raw_table} ({cols_str}) VALUES ({placeholders})"

    rows = [tuple(row) for row in df_to_load.itertuples(index=False, name=None)]
    cursor.executemany(insert_sql, rows)
    conn.commit()
    cursor.close()
    conn.close()

    logger.info(f"  Loaded {len(rows)} rows into {raw_table}")


with DAG(
    dag_id="extract_load",
    default_args=default_args,
    description="Extract from OLTP source → Load into DWH staging",
    schedule_interval="@daily",
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=["dwh-course", "extract", "load"],
) as dag:

    tasks = []
    for table in TABLES:
        task = PythonOperator(
            task_id=f"extract_load_{table}",
            python_callable=extract_and_load,
            op_kwargs={"table_name": table},
        )
        tasks.append(task)

    # All extractions run in parallel (no dependencies between tables)
    # Airflow handles parallelism via LocalExecutor
