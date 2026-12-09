-- Intermediate: dim_store

WITH staged AS (
    SELECT * FROM {{ ref('stg_stores') }}
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['store_id']) }} AS store_sk,
    store_id,
    store_name,
    city,
    country,
    region,
    store_type,
    opened_date,
    CURRENT_DATE AS effective_date,
    '9999-12-31'::DATE AS end_date,
    TRUE AS is_current
FROM staged
