-- Intermediate: dim_customer

WITH staged AS (
    SELECT * FROM {{ ref('stg_customers') }}
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['customer_id']) }} AS customer_sk,
    customer_id,
    first_name,
    last_name,
    full_name,
    email,
    city,
    country,
    gender,
    birth_date,
    age,
    age_group,
    registration_date,
    CURRENT_DATE AS effective_date,
    '9999-12-31'::DATE AS end_date,
    TRUE AS is_current
FROM staged
