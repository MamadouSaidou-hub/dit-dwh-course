-- Mart: Product performance analysis

WITH facts AS (
    SELECT * FROM {{ ref('int_fact_sales') }}
),

products AS (
    SELECT * FROM {{ ref('int_dim_product') }}
    WHERE is_current = TRUE
)

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory,
    p.brand,
    p.unit_price AS current_price,
    COUNT(*) AS nb_transactions,
    SUM(f.quantity) AS total_qty_sold,
    SUM(f.net_amount) AS total_revenue,
    SUM(f.margin) AS total_margin,
    ROUND(AVG(f.discount_pct), 2) AS avg_discount_pct,
    ROUND(SUM(f.margin) / NULLIF(SUM(f.net_amount), 0) * 100, 2) AS margin_pct,
    -- Revenue rank within category
    RANK() OVER (
        PARTITION BY p.category
        ORDER BY SUM(f.net_amount) DESC
    ) AS revenue_rank_in_category

FROM facts f
JOIN products p ON f.product_fk = p.product_sk

GROUP BY p.product_id, p.product_name, p.category, p.subcategory,
         p.brand, p.unit_price
