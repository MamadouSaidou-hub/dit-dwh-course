-- Staging model: sales

WITH source AS (
    SELECT * FROM {{ source('raw', 'sales') }}
)

SELECT
    sale_id,
    sale_date,
    product_id,
    store_id,
    customer_id,
    quantity,
    unit_price,
    discount_pct,
    payment_method,
    -- Calculated amounts
    quantity * unit_price AS gross_amount,
    ROUND(quantity * unit_price * discount_pct / 100, 2) AS discount_amount,
    ROUND(quantity * unit_price * (1 - discount_pct / 100), 2) AS net_amount,
    loaded_at
FROM source
