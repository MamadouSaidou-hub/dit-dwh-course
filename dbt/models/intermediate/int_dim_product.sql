-- Intermediate: dim_product (SCD Type 1 — simplified for teaching)
-- In production, dbt snapshots handle SCD2; here we do a simple overwrite

WITH staged AS (
    SELECT * FROM {{ ref('stg_products') }}
)

SELECT
    -- Surrogate key (hash-based for reproducibility)
    {{ dbt_utils.generate_surrogate_key(['product_id']) }} AS product_sk,
    product_id,
    product_name,
    category,
    subcategory,
    brand,
    unit_price,
    unit_cost,
    unit_margin,
    margin_pct,
    -- SCD2 metadata (simplified: always current)
    CURRENT_DATE AS effective_date,
    '9999-12-31'::DATE AS end_date,
    TRUE AS is_current
FROM staged
