-- Intermediate: fact_sales
-- Joins staging sales with dimension surrogate keys
-- This is where the star schema assembly happens

WITH sales AS (
    SELECT * FROM {{ ref('stg_sales') }}
),

dim_product AS (
    SELECT product_sk, product_id, unit_cost
    FROM {{ ref('int_dim_product') }}
    WHERE is_current = TRUE
),

dim_store AS (
    SELECT store_sk, store_id
    FROM {{ ref('int_dim_store') }}
    WHERE is_current = TRUE
),

dim_customer AS (
    SELECT customer_sk, customer_id
    FROM {{ ref('int_dim_customer') }}
    WHERE is_current = TRUE
),

dim_date AS (
    SELECT date_key, date_actual
    FROM {{ ref('int_dim_date') }}
)

SELECT
    -- Degenerate dimension
    s.sale_id,
    -- Foreign keys (surrogate)
    dd.date_key      AS date_fk,
    dp.product_sk    AS product_fk,
    ds.store_sk      AS store_fk,
    dc.customer_sk   AS customer_fk,
    -- Payment method (mini-dimension)
    s.payment_method,
    -- Measures
    s.quantity,
    s.unit_price,
    s.discount_pct,
    s.gross_amount,
    s.discount_amount,
    s.net_amount,
    dp.unit_cost,
    -- Margin = net_amount - (quantity * unit_cost)
    ROUND(s.net_amount - (s.quantity * dp.unit_cost), 2) AS margin

FROM sales s
LEFT JOIN dim_product dp ON s.product_id = dp.product_id
LEFT JOIN dim_store ds ON s.store_id = ds.store_id
LEFT JOIN dim_customer dc ON s.customer_id = dc.customer_id
LEFT JOIN dim_date dd ON s.sale_date = dd.date_actual
