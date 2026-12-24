from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.sensors.external_task import ExternalTaskSensor


DEFAULT_ARGS = {
    "owner": "itad",
    "depends_on_past": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=2),
}


with DAG(
    dag_id="dbt_transform",
    description="Ожидание RAW и автоматическое выполнение dbt-преобразований.",
    default_args=DEFAULT_ARGS,
    start_date=datetime(2026, 1, 1),
    end_date=datetime(2026, 1, 1),
    schedule="@daily",
    catchup=True,
    max_active_runs=1,
    tags=["dbt", "seoul_bike", "analytics"],
) as dag:

    wait_for_raw = ExternalTaskSensor(
        task_id="wait_for_raw",
        external_dag_id="ingest_raw",
        external_task_id="load_to_raw",
        allowed_states=["success"],
        failed_states=["failed", "upstream_failed"],
        check_existence=True,
        mode="reschedule",
        poke_interval=30,
        timeout=60 * 60,
    )

    dbt_build = BashOperator(
        task_id="dbt_build",
        bash_command="""
            set -euo pipefail

            dbt build \
                --project-dir /opt/airflow/project/dbt \
                --profiles-dir /opt/airflow/project/dbt \
                --target-path /tmp/dbt-target \
                --log-path /tmp/dbt-logs \
                --vars '{"source_ingested_on": "{{ ds }}"}'
        """,
    )

    wait_for_raw >> dbt_build
