# ============================================
# Stage 1: build dbt in an isolated venv.
# Uses the same base as the dbt sidecar container so the two
# runtimes stay compatible and share package versions.
# ============================================
FROM python:3.11-slim AS dbt-builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc libpq-dev && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

RUN python -m venv /opt/dbt-venv && \
    /opt/dbt-venv/bin/pip install --no-cache-dir \
        dbt-core==1.12.8 \
        dbt-postgres==1.11.0

# ============================================
# Stage 2: Airflow image with dbt venv copied in.
# dbt lives in its own venv so pip never resolves dbt deps
# against Airflow's constraints (that is what used to drop
# the `airflow` binary from PATH).
# ============================================
FROM apache/airflow:2.9.3-python3.11

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc libpq-dev curl && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=dbt-builder /opt/dbt-venv /opt/dbt-venv

COPY scripts/init-airflow.sh /opt/airflow/scripts/init-airflow.sh
RUN chmod +x /opt/airflow/scripts/init-airflow.sh

USER airflow

COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt
