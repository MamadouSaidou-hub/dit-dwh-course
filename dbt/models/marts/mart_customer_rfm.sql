-- Mart: Customer RFM (Recency, Frequency, Monetary) analysis
-- Classic analytical pattern for Data Warehouse courses

WITH facts AS (
    SELECT * FROM {{ ref('int_fact_sales') }}
),

customers AS (
    SELECT * FROM {{ ref('int_dim_customer') }}
    WHERE is_current = TRUE
),

dates AS (
    SELECT * FROM {{ ref('int_dim_date') }}
),

customer_metrics AS (
    SELECT
        c.customer_id,
        c.full_name,
        c.city,
        c.country,
        c.age_group,
        c.gender,
        -- Recency: days since last purchase
        MAX(d.date_actual) AS last_purchase_date,
        CURRENT_DATE - MAX(d.date_actual) AS recency_days,
        -- Frequency: number of transactions
        COUNT(DISTINCT f.sale_id) AS frequency,
        -- Monetary: total spend
        SUM(f.net_amount) AS monetary,
        -- Additional metrics
        ROUND(AVG(f.net_amount), 2) AS avg_basket,
        MIN(d.date_actual) AS first_purchase_date

    FROM facts f
    JOIN customers c ON f.customer_fk = c.customer_sk
    JOIN dates d ON f.date_fk = d.date_key
    GROUP BY c.customer_id, c.full_name, c.city, c.country,
             c.age_group, c.gender
),

rfm_scores AS (
    SELECT
        *,
        -- RFM scoring (1-5, using quintiles)
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC)     AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)       AS m_score
    FROM customer_metrics
)

SELECT
    *,
    -- Combined RFM score
    r_score * 100 + f_score * 10 + m_score AS rfm_score,
    -- Segment classification
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Clients fidèles'
        WHEN r_score >= 4 AND f_score <= 2                   THEN 'Nouveaux clients'
        WHEN r_score <= 2 AND f_score >= 3                   THEN 'À risque'
        WHEN r_score <= 2 AND f_score <= 2                   THEN 'Clients perdus'
        ELSE 'Standard'
    END AS customer_segment

FROM rfm_scores
