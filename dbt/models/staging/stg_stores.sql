-- Staging model: stores

WITH source AS (
    SELECT * FROM {{ source('raw', 'stores') }}
)

SELECT
    store_id,
    store_name,
    city,
    country,
    region,
    store_type,
    opened_date,
    loaded_at
FROM source
