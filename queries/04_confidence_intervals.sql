-- ============================================================
-- Project:          sql-ab-testing-statistical-analysis
-- File:             04_confidence_intervals.sql
-- Business question: What is the plausible range for the true
--                   treatment effect?
-- Dialect:          PostgreSQL 15
-- ============================================================

-- ============================================================
-- Part A: Confidence intervals for absolute lift
-- ============================================================
-- Uses the unpooled standard error, which is appropriate for
-- confidence intervals on a difference in proportions.

WITH variant_stats AS (
    SELECT
        variant,
        COUNT(*)         AS n,
        SUM(retained_d7) AS retained
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY variant
),
pivoted AS (
    SELECT
        MAX(CASE WHEN variant = 'control'   THEN n        END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n        END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN retained END) AS ret_c,
        MAX(CASE WHEN variant = 'treatment' THEN retained END) AS ret_t
    FROM variant_stats
),
rates AS (
    SELECT
        n_c,
        n_t,
        ret_c,
        ret_t,
        ret_c::NUMERIC / NULLIF(n_c, 0) AS p_c,
        ret_t::NUMERIC / NULLIF(n_t, 0) AS p_t
    FROM pivoted
),
ci_calc AS (
    SELECT
        *,
        p_t - p_c AS point_estimate,
        SQRT(
            p_c * (1 - p_c) / NULLIF(n_c, 0)
          + p_t * (1 - p_t) / NULLIF(n_t, 0)
        ) AS se_unpooled
    FROM rates
)
SELECT
    n_c                                                    AS n_control,
    n_t                                                    AS n_treatment,
    ROUND(p_c * 100, 2)                                   AS control_rate_pct,
    ROUND(p_t * 100, 2)                                   AS treatment_rate_pct,
    ROUND(point_estimate * 100, 2)                        AS point_estimate_pp,
    ROUND((point_estimate - 1.6449 * se_unpooled) * 100, 2) AS ci90_lower_pp,
    ROUND((point_estimate + 1.6449 * se_unpooled) * 100, 2) AS ci90_upper_pp,
    ROUND((point_estimate - 1.9600 * se_unpooled) * 100, 2) AS ci95_lower_pp,
    ROUND((point_estimate + 1.9600 * se_unpooled) * 100, 2) AS ci95_upper_pp,
    ROUND((point_estimate - 2.5760 * se_unpooled) * 100, 2) AS ci99_lower_pp,
    ROUND((point_estimate + 2.5760 * se_unpooled) * 100, 2) AS ci99_upper_pp,
    CASE
        WHEN (point_estimate - 1.9600 * se_unpooled) > 0
        THEN 'CI_ABOVE_ZERO'
        WHEN (point_estimate + 1.9600 * se_unpooled) < 0
        THEN 'CI_BELOW_ZERO'
        ELSE 'CI_CROSSES_ZERO_UNDERPOWERED_DEMO'
    END                                                   AS ci_interpretation
FROM ci_calc;

-- Expected demo result:
-- point estimate = +7.18pp
-- 95% CI = [-11.66pp, +26.01pp]


-- ============================================================
-- Part B: Confidence interval for relative lift
-- ============================================================
-- This uses a delta-method approximation:
-- relative_lift = (p_t - p_c) / p_c

WITH variant_stats AS (
    SELECT
        variant,
        COUNT(*)         AS n,
        SUM(retained_d7) AS retained
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY variant
),
pivoted AS (
    SELECT
        MAX(CASE WHEN variant = 'control'   THEN n        END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n        END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN retained END) AS ret_c,
        MAX(CASE WHEN variant = 'treatment' THEN retained END) AS ret_t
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
relative_ci AS (
    SELECT
        *,
        (p_t - p_c) / NULLIF(p_c, 0) AS relative_lift,
        SQRT(
            p_c * (1 - p_c) / NULLIF(n_c, 0)
          + p_t * (1 - p_t) / NULLIF(n_t, 0)
        ) / NULLIF(p_c, 0) AS se_relative
    FROM rates
)
SELECT
    ROUND(p_c * 100, 2)                                   AS control_rate_pct,
    ROUND(p_t * 100, 2)                                   AS treatment_rate_pct,
    ROUND(relative_lift * 100, 2)                         AS relative_lift_pct,
    ROUND((relative_lift - 1.9600 * se_relative) * 100, 2) AS ci95_relative_lower_pct,
    ROUND((relative_lift + 1.9600 * se_relative) * 100, 2) AS ci95_relative_upper_pct
FROM relative_ci;


-- ============================================================
-- Part C: Production-scale illustration
-- ============================================================
-- This projects the same observed point estimate onto a larger
-- sample size. It is an illustration only, not evidence from the
-- demo sample.

WITH variant_stats AS (
    SELECT
        variant,
        COUNT(*)         AS n,
        SUM(retained_d7) AS retained
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY variant
),
pivoted AS (
    SELECT
        MAX(CASE WHEN variant = 'control'   THEN n        END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n        END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN retained END) AS ret_c,
        MAX(CASE WHEN variant = 'treatment' THEN retained END) AS ret_t
    FROM variant_stats
),
rates AS (
    SELECT
        ret_c::NUMERIC / NULLIF(n_c, 0) AS p_c,
        ret_t::NUMERIC / NULLIF(n_t, 0) AS p_t
    FROM pivoted
),
projection AS (
    SELECT
        5000::NUMERIC AS projected_n_per_arm,
        p_c,
        p_t,
        p_t - p_c AS point_estimate,
        SQRT(
            p_c * (1 - p_c) / 5000.0
          + p_t * (1 - p_t) / 5000.0
        ) AS projected_se_unpooled,
        SQRT(
            ((p_c + p_t) / 2.0)
            * (1 - ((p_c + p_t) / 2.0))
            * (1.0 / 5000.0 + 1.0 / 5000.0)
        ) AS projected_se_pooled
    FROM rates
)
SELECT
    projected_n_per_arm,
    ROUND((point_estimate / NULLIF(projected_se_pooled, 0))::NUMERIC, 2)
        AS projected_z_statistic,
    CONCAT(
        CASE
            WHEN point_estimate - 1.9600 * projected_se_unpooled >= 0 THEN '+'
            ELSE ''
        END,
        ROUND(((point_estimate - 1.9600 * projected_se_unpooled) * 100)::NUMERIC, 2),
        'pp to ',
        CASE
            WHEN point_estimate + 1.9600 * projected_se_unpooled >= 0 THEN '+'
            ELSE ''
        END,
        ROUND(((point_estimate + 1.9600 * projected_se_unpooled) * 100)::NUMERIC, 2),
        'pp'
    ) AS projected_95_ci
FROM projection;
