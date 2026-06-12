-- ============================================================
-- Project:          sql-ab-testing-statistical-analysis
-- File:             03_significance_test.sql
-- Business question: Is the observed treatment lift likely to be
--                   real, or could it be random noise?
-- Dialect:          PostgreSQL 15
-- ============================================================

-- ============================================================
-- Part A: Two-proportion Z-test for D7 retention
-- ============================================================
-- H0: p_treatment = p_control
-- H1: p_treatment != p_control
--
-- The test uses a pooled standard error under H0. The p-value is
-- approximated with a common normal CDF approximation so the query
-- stays self-contained in PostgreSQL.

WITH variant_stats AS (
    SELECT
        variant,
        COUNT(*)              AS n_users,
        SUM(retained_d7)      AS n_retained
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY variant
),
pivoted AS (
    SELECT
        MAX(CASE WHEN variant = 'control'   THEN n_users    END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_users    END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN n_retained END) AS retained_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_retained END) AS retained_t
    FROM variant_stats
),
rates AS (
    SELECT
        n_c,
        n_t,
        retained_c,
        retained_t,
        retained_c::NUMERIC / NULLIF(n_c, 0) AS p_control,
        retained_t::NUMERIC / NULLIF(n_t, 0) AS p_treatment,
        (retained_c + retained_t)::NUMERIC / NULLIF(n_c + n_t, 0) AS p_pooled
    FROM pivoted
),
z_calc AS (
    SELECT
        *,
        p_treatment - p_control AS absolute_lift,
        SQRT(
            p_pooled * (1 - p_pooled)
            * (1.0 / NULLIF(n_c, 0) + 1.0 / NULLIF(n_t, 0))
        ) AS se_pooled
    FROM rates
),
z_stats AS (
    SELECT
        *,
        absolute_lift / NULLIF(se_pooled, 0) AS z_statistic,
        ABS(absolute_lift / NULLIF(se_pooled, 0)) AS abs_z
    FROM z_calc
),
normal_terms AS (
    SELECT
        *,
        1.0 / (1.0 + 0.2316419 * abs_z) AS t,
        EXP(-POWER(abs_z, 2) / 2.0) / SQRT(2.0 * PI()) AS normal_density
    FROM z_stats
),
p_values AS (
    SELECT
        *,
        2.0 * normal_density
        * (
            0.319381530 * t
          - 0.356563782 * POWER(t, 2)
          + 1.781477937 * POWER(t, 3)
          - 1.821255978 * POWER(t, 4)
          + 1.330274429 * POWER(t, 5)
        ) AS two_sided_p_value
    FROM normal_terms
)
SELECT
    n_c                                                    AS n_control,
    n_t                                                    AS n_treatment,
    retained_c                                             AS retained_control,
    retained_t                                             AS retained_treatment,
    ROUND(p_control * 100, 2)                              AS rate_control_pct,
    ROUND(p_treatment * 100, 2)                            AS rate_treatment_pct,
    ROUND(absolute_lift * 100, 2)                          AS absolute_lift_pp,
    ROUND(absolute_lift / NULLIF(p_control, 0) * 100, 2)   AS relative_lift_pct,
    ROUND(se_pooled::NUMERIC, 6)                           AS se_pooled,
    ROUND(z_statistic::NUMERIC, 4)                         AS z_statistic,
    ROUND(two_sided_p_value::NUMERIC, 4)                   AS approx_two_sided_p_value,
    CASE
        WHEN abs_z >= 2.576 THEN 'SIGNIFICANT_AT_0_01'
        WHEN abs_z >= 1.960 THEN 'SIGNIFICANT_AT_0_05'
        WHEN abs_z >= 1.645 THEN 'MARGINAL_AT_0_10_DO_NOT_SHIP'
        ELSE 'NOT_SIGNIFICANT_UNDERPOWERED_DEMO'
    END                                                    AS significance_verdict
FROM p_values;

-- Expected demo result:
-- control = 17/50 = 34.00%
-- treatment = 21/51 = 41.18%
-- z = 0.7444, p ~= 0.4567, not significant


-- ============================================================
-- Part B: Welch's t-test for user-level ARPU
-- ============================================================
-- ARPU is calculated at user grain, including non-purchasers as $0.

WITH user_revenue AS (
    SELECT
        variant,
        user_id,
        total_revenue AS revenue
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
),
revenue_stats AS (
    SELECT
        variant,
        COUNT(*)              AS n,
        AVG(revenue)          AS mean_revenue,
        STDDEV_SAMP(revenue)  AS std_dev,
        VARIANCE(revenue)     AS variance
    FROM user_revenue
    GROUP BY variant
),
pivoted AS (
    SELECT
        MAX(CASE WHEN variant = 'control'   THEN n            END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n            END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN mean_revenue END) AS mean_c,
        MAX(CASE WHEN variant = 'treatment' THEN mean_revenue END) AS mean_t,
        MAX(CASE WHEN variant = 'control'   THEN variance     END) AS var_c,
        MAX(CASE WHEN variant = 'treatment' THEN variance     END) AS var_t
    FROM revenue_stats
),
t_calc AS (
    SELECT
        *,
        SQRT(var_c / NULLIF(n_c, 0) + var_t / NULLIF(n_t, 0)) AS se_welch
    FROM pivoted
)
SELECT
    n_c                                                    AS n_control,
    n_t                                                    AS n_treatment,
    ROUND(mean_c, 4)                                       AS mean_arpu_control,
    ROUND(mean_t, 4)                                       AS mean_arpu_treatment,
    ROUND(mean_t - mean_c, 4)                              AS arpu_lift_absolute,
    ROUND((mean_t - mean_c) / NULLIF(mean_c, 0) * 100, 2) AS arpu_lift_pct,
    ROUND(se_welch::NUMERIC, 6)                            AS se_welch,
    ROUND(((mean_t - mean_c) / NULLIF(se_welch, 0))::NUMERIC, 4)
                                                            AS t_statistic,
    ROUND(
        POWER(var_c / NULLIF(n_c, 0) + var_t / NULLIF(n_t, 0), 2)
        / NULLIF(
            POWER(var_c / NULLIF(n_c, 0), 2) / NULLIF(n_c - 1, 0)
          + POWER(var_t / NULLIF(n_t, 0), 2) / NULLIF(n_t - 1, 0),
            0
        ),
        1
    )                                                      AS df_welch,
    CASE
        WHEN ABS((mean_t - mean_c) / NULLIF(se_welch, 0)) >= 1.960
        THEN 'SIGNIFICANT_AT_0_05'
        ELSE 'NOT_SIGNIFICANT_UNDERPOWERED_DEMO'
    END                                                    AS t_test_verdict
FROM t_calc;
