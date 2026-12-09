-- ============================================
-- DWH Database Initialization
-- ============================================
-- Four schemas:
--   raw     → brut depuis l'OLTP (Airflow extract_load)
--   staging → vues dbt (nettoyage, typage)
--   dwh     → vues intermédiaires + dimensions + faits (dbt)
--   marts   → tables analytiques (dbt)
-- ============================================

CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dwh;
CREATE SCHEMA IF NOT EXISTS marts;

-- ──────────────────────────────────────────
-- RAW TABLES
-- Truncate & reload par Airflow extract_load.
-- ──────────────────────────────────────────

CREATE TABLE IF NOT EXISTS raw.products (
    product_id      VARCHAR(20),
    product_name    VARCHAR(150),
    category        VARCHAR(50),
    subcategory     VARCHAR(50),
    brand           VARCHAR(80),
    unit_price      NUMERIC(12,2),
    unit_cost       NUMERIC(12,2),
    loaded_at       TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS raw.stores (
    store_id        VARCHAR(10),
    store_name      VARCHAR(100),
    city            VARCHAR(50),
    country         VARCHAR(50),
    region          VARCHAR(50),
    store_type      VARCHAR(30),
    opened_date     DATE,
    loaded_at       TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS raw.customers (
    customer_id     VARCHAR(20),
    first_name      VARCHAR(50),
    last_name       VARCHAR(50),
    email           VARCHAR(100),
    city            VARCHAR(50),
    country         VARCHAR(50),
    gender          VARCHAR(10),
    birth_date      DATE,
    registration_date DATE,
    loaded_at       TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS raw.sales (
    sale_id         VARCHAR(20),
    sale_date       DATE,
    product_id      VARCHAR(20),
    store_id        VARCHAR(10),
    customer_id     VARCHAR(20),
    quantity        INT,
    unit_price      NUMERIC(12,2),
    discount_pct    NUMERIC(5,2),
    payment_method  VARCHAR(30),
    loaded_at       TIMESTAMP DEFAULT NOW()
);
