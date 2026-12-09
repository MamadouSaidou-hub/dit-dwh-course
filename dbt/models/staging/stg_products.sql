-- Staging model: products
-- Source: staging.stg_products (loaded by Airflow extract_load DAG)
-- Materialized as: view (default for staging)

WITH source AS (
    SELECT * FROM {{ source('raw', 'products') }}
)

SELECT
    product_id,
    product_name,
    category,
    subcategory,
    brand,
    unit_price,
    unit_cost,
    -- Calculated fields
    unit_price - unit_cost AS unit_margin,
    ROUND((unit_price - unit_cost) / NULLIF(unit_price, 0) * 100, 2) AS margin_pct,
    loaded_at
FROM source
