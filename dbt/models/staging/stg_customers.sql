-- Staging model: customers

WITH source AS (
    SELECT * FROM {{ source('raw', 'customers') }}
)

SELECT
    customer_id,
    first_name,
    last_name,
    first_name || ' ' || last_name AS full_name,
    email,
    city,
    country,
    gender,
    birth_date,
    -- Age calculation
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date))::INT AS age,
    CASE
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date)) < 25 THEN '18-24'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date)) < 35 THEN '25-34'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date)) < 45 THEN '35-44'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date)) < 55 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    registration_date,
    loaded_at
FROM source
