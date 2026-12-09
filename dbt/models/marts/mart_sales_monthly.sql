-- Mart: Monthly sales aggregation
-- Materialized as table for fast BI queries

WITH facts AS (
    SELECT * FROM {{ ref('int_fact_sales') }}
),

dates AS (
    SELECT * FROM {{ ref('int_dim_date') }}
),

stores AS (
    SELECT * FROM {{ ref('int_dim_store') }}
)

SELECT
    d.year,
    d.month,
    d.month_name,
    d.quarter,
    st.country,
    st.city,
    st.store_name,
    COUNT(*) AS nb_transactions,
    SUM(f.quantity) AS total_quantity,
    SUM(f.gross_amount) AS total_gross,
    SUM(f.discount_amount) AS total_discount,
    SUM(f.net_amount) AS total_revenue,
    SUM(f.margin) AS total_margin,
    ROUND(AVG(f.net_amount), 2) AS avg_basket,
    ROUND(SUM(f.margin) / NULLIF(SUM(f.net_amount), 0) * 100, 2) AS margin_pct

FROM facts f
JOIN dates d ON f.date_fk = d.date_key
JOIN stores st ON f.store_fk = st.store_sk

GROUP BY d.year, d.month, d.month_name, d.quarter,
         st.country, st.city, st.store_name
ORDER BY d.year, d.month, st.country, st.city
