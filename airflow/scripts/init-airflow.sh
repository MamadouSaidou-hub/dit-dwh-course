#!/usr/bin/env bash
# ============================================
# Airflow entrypoint — idempotent initialisation
#
# Runs once per container start and must succeed before the
# scheduler/webserver boot. Fails loudly if any step fails so
# students see the real error instead of a silent broken DAG run.
# ============================================
set -euo pipefail

echo "[init-airflow] Running database migrations..."
airflow db migrate

echo "[init-airflow] Ensuring admin user exists..."
airflow users create \
    --username "${AIRFLOW_ADMIN_USER:-admin}" \
    --password "${AIRFLOW_ADMIN_PASSWORD:-admin}" \
    --firstname Admin \
    --lastname DWH \
    --role Admin \
    --email admin@dwh-course.local \
    || echo "[init-airflow] Admin user already exists, skipping."

# Helper: add-or-update a Postgres connection. Idempotent.
add_pg_conn () {
    local conn_id="$1" host="$2" port="$3" login="$4" password="$5" schema="$6"
    echo "[init-airflow] Registering connection '${conn_id}'..."
    airflow connections delete "${conn_id}" >/dev/null 2>&1 || true
    airflow connections add "${conn_id}" \
        --conn-type postgres \
        --conn-host "${host}" \
        --conn-port "${port}" \
        --conn-login "${login}" \
        --conn-password "${password}" \
        --conn-schema "${schema}"
}

add_pg_conn "postgres_source" \
    "postgres-source" "5432" \
    "${SOURCE_DB_USER}" "${SOURCE_DB_PASSWORD}" "${SOURCE_DB_NAME}"

add_pg_conn "postgres_dwh" \
    "postgres-dwh" "5432" \
    "${DWH_DB_USER}" "${DWH_DB_PASSWORD}" "${DWH_DB_NAME}"

echo "[init-airflow] Starting scheduler (background) and webserver (foreground)..."
airflow scheduler &
exec airflow webserver
