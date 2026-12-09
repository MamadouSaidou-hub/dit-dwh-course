FROM python:3.11-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc libpq-dev git curl && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Pin dbt versions to match the Airflow sidecar venv so both
# runtimes behave identically across all student machines.
RUN pip install --no-cache-dir \
    dbt-core==1.12.8 \
    dbt-postgres==1.11.0

WORKDIR /opt/dbt

# Install dbt packages (dbt_utils) during image build so the first
# `dbt run` works offline. This bakes packages.yml/dbt_project.yml
# into the image; a mount at /opt/dbt overrides them at runtime.
COPY packages.yml dbt_project.yml profiles.yml ./
RUN dbt deps --profiles-dir /opt/dbt --project-dir /opt/dbt || true
