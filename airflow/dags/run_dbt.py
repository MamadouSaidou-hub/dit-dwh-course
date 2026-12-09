"""
DAG: run_dbt
Triggers dbt run and dbt test inside the dbt sidecar container.
Depends on successful completion of extract_load DAG.
"""

from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator
from airflow.utils.session import create_session
from airflow.utils.state import DagRunState
from airflow.models import DagRun

default_args = {
    "owner": "dwh-course",
    "depends_on_past": False,
    "email_on_failure": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=2),
}

# dbt is installed inside the Airflow container (via requirements.txt)
# and /opt/dbt is mounted as a shared volume
DBT_BIN = "/opt/dbt-venv/bin/dbt"
DBT_DIR = "/opt/dbt"
DBT_ARGS = f"--profiles-dir {DBT_DIR} --project-dir {DBT_DIR}"
DBT_DEPS_CMD = f"{DBT_BIN} deps {DBT_ARGS}"
DBT_RUN_CMD = f"{DBT_BIN} run {DBT_ARGS}"
DBT_TEST_CMD = f"{DBT_BIN} test {DBT_ARGS}"
DBT_SNAPSHOT_CMD = f"{DBT_BIN} snapshot {DBT_ARGS}"

with DAG(
    dag_id="run_dbt",
    default_args=default_args,
    description="Run dbt transformations (staging → dwh → marts)",
    schedule_interval="@daily",
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=["dwh-course", "dbt", "transform"],
) as dag:

    # Check that extract_load has a successful run in the last 24h.
    # Robust to manual triggers whose execution_date does not align with extract_load.
    def _check_extract_load_success(**context):
        cutoff = context["logical_date"] - timedelta(hours=24)
        with create_session() as session:
            latest = (
                session.query(DagRun)
                .filter(
                    DagRun.dag_id == "extract_load",
                    DagRun.state == DagRunState.SUCCESS,
                    DagRun.execution_date >= cutoff,
                )
                .order_by(DagRun.execution_date.desc())
                .first()
            )
        if latest is None:
            raise ValueError(
                "No successful extract_load run found in the last 24h. "
                "Trigger extract_load first."
            )
        return f"Found extract_load success at {latest.execution_date}"

    wait_for_extract = PythonOperator(
        task_id="wait_for_extract_load",
        python_callable=_check_extract_load_success,
    )

    # dbt deps (install packages from packages.yml)
    dbt_deps = BashOperator(
        task_id="dbt_deps",
        bash_command=DBT_DEPS_CMD,
    )

    # dbt snapshot (SCD2 processing)
    dbt_snapshot = BashOperator(
        task_id="dbt_snapshot",
        bash_command=DBT_SNAPSHOT_CMD,
    )

    # dbt run (all models: staging → intermediate → marts)
    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command=DBT_RUN_CMD,
    )

    # dbt test (data quality checks)
    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command=DBT_TEST_CMD,
    )

    wait_for_extract >> dbt_deps >> dbt_snapshot >> dbt_run >> dbt_test
