-- Intermediate: dim_date generator
-- Pre-generates a date dimension from 2020-01-01 to 2030-12-31
-- This is a classic pattern: the date dimension is generated, not extracted

WITH date_spine AS (
    SELECT generate_series(
        '2020-01-01'::date,
        '2030-12-31'::date,
        '1 day'::interval
    )::date AS date_actual
)

SELECT
    TO_CHAR(date_actual, 'YYYYMMDD')::INT AS date_key,
    date_actual,
    EXTRACT(YEAR FROM date_actual)::INT AS year,
    EXTRACT(QUARTER FROM date_actual)::INT AS quarter,
    EXTRACT(MONTH FROM date_actual)::INT AS month,
    TO_CHAR(date_actual, 'Month') AS month_name,
    TO_CHAR(date_actual, 'Mon') AS month_short,
    EXTRACT(WEEK FROM date_actual)::INT AS week_of_year,
    EXTRACT(DOW FROM date_actual)::INT AS day_of_week,
    TO_CHAR(date_actual, 'Day') AS day_name,
    EXTRACT(DOY FROM date_actual)::INT AS day_of_year,
    -- Fiscal year (starts July 1 in many West African orgs)
    CASE
        WHEN EXTRACT(MONTH FROM date_actual) >= 7
        THEN EXTRACT(YEAR FROM date_actual)::INT
        ELSE EXTRACT(YEAR FROM date_actual)::INT - 1
    END AS fiscal_year,
    -- Flags
    CASE WHEN EXTRACT(DOW FROM date_actual) IN (0, 6) THEN TRUE ELSE FALSE END AS is_weekend,
    -- West African holidays (simplified: Tabaski, Korité dates vary)
    CASE
        WHEN (EXTRACT(MONTH FROM date_actual) = 1 AND EXTRACT(DAY FROM date_actual) = 1) THEN 'Jour de l''An'
        WHEN (EXTRACT(MONTH FROM date_actual) = 4 AND EXTRACT(DAY FROM date_actual) = 4) THEN 'Fête de l''Indépendance SN'
        WHEN (EXTRACT(MONTH FROM date_actual) = 5 AND EXTRACT(DAY FROM date_actual) = 1) THEN 'Fête du Travail'
        WHEN (EXTRACT(MONTH FROM date_actual) = 12 AND EXTRACT(DAY FROM date_actual) = 25) THEN 'Noël'
        ELSE NULL
    END AS holiday_name
FROM date_spine
