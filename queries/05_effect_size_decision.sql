-- ============================================================
-- Project:          sql-ab-testing-statistical-analysis
-- File:             05_effect_size_decision.sql
-- Business question: How large is the effect, and what decision
--                   does it support?
-- Dialect:          PostgreSQL 15
-- ============================================================

-- ============================================================
-- Part A: Cohen's h for the primary metric
-- ============================================================
-- Cohen's h = 2 * (asin(sqrt(p_t)) - asin(sqrt(p_c)))

WITH variant_stats AS (
    SELECT
        variant,
        COUNT(*)         AS n_users,
        SUM(retained_d7) AS n_retained
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY variant
),
pivoted AS (
    SELECT
        MAX(CASE WHEN variant = 'control'   THEN n_users    END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_users    END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN n_retained END) AS ret_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_retained END) AS ret_t
    FROM variant_stats
),
rates AS (
    SELECT
        n_c,
        n_t,
        ret_c::NUMERIC / NULLIF(n_c, 0) AS p_c,
        ret_t::NUMERIC / NULLIF(n_t, 0) AS p_t
    FROM pivoted
),
effect_size AS (
    SELECT
        *,
        2 * (ASIN(SQRT(p_t)) - ASIN(SQRT(p_c))) AS cohens_h
    FROM rates
)
SELECT
    ROUND(p_c * 100, 2)                                  AS control_d7_pct,
    ROUND(p_t * 100, 2)                                  AS treatment_d7_pct,
    ROUND((p_t - p_c) * 100, 2)                          AS absolute_lift_pp,
    ROUND((p_t - p_c) / NULLIF(p_c, 0) * 100, 2)         AS relative_lift_pct,
    ROUND(cohens_h::NUMERIC, 4)                          AS cohens_h,
    CASE
        WHEN ABS(cohens_h) < 0.20 THEN 'SMALL_EFFECT'
        WHEN ABS(cohens_h) < 0.50 THEN 'MEDIUM_EFFECT'
        ELSE 'LARGE_EFFECT'
    END                                                  AS effect_size_label
FROM effect_size;


-- ============================================================
-- Part B: Revenue projection from user-level ARPU
-- ============================================================
-- This is a projection only. The demo sample is intentionally
-- underpowered, so the decision should not be "ship" from demo data.

WITH variant_stats AS (
    SELECT
        variant,
        COUNT(*)            AS n_users,
        SUM(retained_d7)    AS retained_d7,
        SUM(converted)      AS purchasers,
        SUM(total_revenue)  AS total_revenue
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY variant
),
pivoted AS (
    SELECT
        MAX(CASE WHEN variant = 'control'   THEN n_users       END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_users       END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN retained_d7   END) AS ret_c,
        MAX(CASE WHEN variant = 'treatment' THEN retained_d7   END) AS ret_t,
        MAX(CASE WHEN variant = 'control'   THEN purchasers    END) AS purchasers_c,
        MAX(CASE WHEN variant = 'treatment' THEN purchasers    END) AS purchasers_t,
        MAX(CASE WHEN variant = 'control'   THEN total_revenue END) AS rev_c,
        MAX(CASE WHEN variant = 'treatment' THEN total_revenue END) AS rev_t
    FROM variant_stats
),
business_calc AS (
    SELECT
        *,
        rev_c / NULLIF(n_c, 0) AS arpu_c,
        rev_t / NULLIF(n_t, 0) AS arpu_t,
        75000::NUMERIC         AS projected_treatment_installs_per_day,
        500000::NUMERIC        AS annual_lift_threshold_usd
    FROM pivoted
)
SELECT
    ROUND(ret_c::NUMERIC / NULLIF(n_c, 0) * 100, 2)       AS control_d7_pct,
    ROUND(ret_t::NUMERIC / NULLIF(n_t, 0) * 100, 2)       AS treatment_d7_pct,
    purchasers_c                                          AS purchasers_control,
    purchasers_t                                          AS purchasers_treatment,
    ROUND(arpu_c, 4)                                      AS arpu_control,
    ROUND(arpu_t, 4)                                      AS arpu_treatment,
    ROUND((arpu_t - arpu_c) / NULLIF(arpu_c, 0) * 100, 2) AS arpu_lift_pct,
    ROUND((arpu_t - arpu_c) * projected_treatment_installs_per_day, 0)
                                                              AS projected_daily_revenue_lift_usd,
    ROUND((arpu_t - arpu_c) * projected_treatment_installs_per_day * 365, 0)
                                                              AS projected_annual_revenue_lift_usd,
    CASE
        WHEN (arpu_t - arpu_c) * projected_treatment_installs_per_day * 365 >= annual_lift_threshold_usd
        THEN 'BUSINESS_VALUE_HIGH_RUN_POWERED_ROLLOUT'
        WHEN (arpu_t - arpu_c) * projected_treatment_installs_per_day * 365 > 0
        THEN 'BUSINESS_VALUE_POSITIVE_BUT_SMALL'
        ELSE 'NO_POSITIVE_REVENUE_SIGNAL'
    END                                                   AS projection_readout
FROM business_calc;


-- ============================================================
-- Part C: Final stakeholder summary card
-- ============================================================

WITH summary AS (
    SELECT
        e.experiment_name,
        e.start_date,
        e.end_date,
        COUNT(*) FILTER (WHERE a.variant = 'control')     AS n_c,
        COUNT(*) FILTER (WHERE a.variant = 'treatment')   AS n_t,
        AVG(a.retained_d7) FILTER (WHERE a.variant = 'control')   AS p_c,
        AVG(a.retained_d7) FILTER (WHERE a.variant = 'treatment') AS p_t,
        AVG(a.total_revenue) FILTER (WHERE a.variant = 'control') AS arpu_c,
        AVG(a.total_revenue) FILTER (WHERE a.variant = 'treatment') AS arpu_t
    FROM experiments e
    JOIN v_experiment_analysis a
      ON a.experiment_id = e.experiment_id
    WHERE e.experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY e.experiment_name, e.start_date, e.end_date
)
SELECT
    experiment_name,
    start_date,
    end_date,
    n_c                                                    AS users_control,
    n_t                                                    AS users_treatment,
    ROUND(p_c * 100, 2)                                   AS d7_retention_control_pct,
    ROUND(p_t * 100, 2)                                   AS d7_retention_treatment_pct,
    ROUND((p_t - p_c) * 100, 2)                           AS absolute_lift_pp,
    ROUND((p_t - p_c) / NULLIF(p_c, 0) * 100, 2)          AS relative_lift_pct,
    ROUND(arpu_c, 4)                                      AS arpu_control,
    ROUND(arpu_t, 4)                                      AS arpu_treatment,
    'Demo data is directionally positive but underpowered. A powered production run with the same lift would justify rollout review.'
                                                           AS business_narrative
FROM summary;
