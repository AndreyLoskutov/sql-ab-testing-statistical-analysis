-- ============================================================
-- Project:          sql-ab-testing-statistical-analysis
-- File:             06_segment_breakdown.sql
-- Business question: Does the treatment effect look consistent
--                   across platform and acquisition channel?
-- Dialect:          PostgreSQL 15
-- ============================================================

-- Segment analysis is exploratory. Segment-level p-values are not
-- adjusted for multiple comparisons and should not be used as the
-- sole basis for launch decisions.

-- ============================================================
-- Part A: D7 retention by platform
-- ============================================================

WITH platform_stats AS (
    SELECT
        platform,
        variant,
        COUNT(*)         AS n_users,
        SUM(retained_d7) AS n_retained
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY platform, variant
),
pivoted AS (
    SELECT
        platform,
        MAX(CASE WHEN variant = 'control'   THEN n_users    END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_users    END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN n_retained END) AS ret_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_retained END) AS ret_t
    FROM platform_stats
    GROUP BY platform
),
calc AS (
    SELECT
        *,
        ret_c::NUMERIC / NULLIF(n_c, 0) AS p_c,
        ret_t::NUMERIC / NULLIF(n_t, 0) AS p_t,
        (ret_c + ret_t)::NUMERIC / NULLIF(n_c + n_t, 0) AS p_pool
    FROM pivoted
)
SELECT
    platform,
    n_c                                                    AS n_control,
    n_t                                                    AS n_treatment,
    ROUND(p_c * 100, 2)                                   AS d7_control_pct,
    ROUND(p_t * 100, 2)                                   AS d7_treatment_pct,
    ROUND((p_t - p_c) * 100, 2)                           AS lift_pp,
    ROUND((p_t - p_c) / NULLIF(p_c, 0) * 100, 2)          AS lift_pct,
    ROUND(
        (p_t - p_c)
        / NULLIF(SQRT(p_pool * (1 - p_pool) * (1.0 / NULLIF(n_c, 0) + 1.0 / NULLIF(n_t, 0))), 0)::NUMERIC,
        3
    )                                                      AS z_stat_exploratory,
    CASE
        WHEN LEAST(n_c, n_t) < 100 THEN 'DIRECTIONAL_SMALL_SEGMENT'
        ELSE 'REVIEW_WITH_MULTIPLE_COMPARISON_CONTROL'
    END                                                    AS segment_readout
FROM calc
ORDER BY platform;


-- ============================================================
-- Part B: D7 retention by acquisition channel
-- ============================================================

WITH channel_stats AS (
    SELECT
        channel,
        variant,
        COUNT(*)         AS n_users,
        SUM(retained_d7) AS n_retained
    FROM v_experiment_analysis
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY channel, variant
),
pivoted AS (
    SELECT
        channel,
        MAX(CASE WHEN variant = 'control'   THEN n_users    END) AS n_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_users    END) AS n_t,
        MAX(CASE WHEN variant = 'control'   THEN n_retained END) AS ret_c,
        MAX(CASE WHEN variant = 'treatment' THEN n_retained END) AS ret_t
    FROM channel_stats
    GROUP BY channel
)
SELECT
    channel,
    n_c                                                    AS n_control,
    n_t                                                    AS n_treatment,
    ROUND(ret_c::NUMERIC / NULLIF(n_c, 0) * 100, 2)       AS d7_control_pct,
    ROUND(ret_t::NUMERIC / NULLIF(n_t, 0) * 100, 2)       AS d7_treatment_pct,
    ROUND(
        (ret_t::NUMERIC / NULLIF(n_t, 0)
       - ret_c::NUMERIC / NULLIF(n_c, 0)) * 100,
        2
    )                                                      AS lift_pp,
    ROUND(
        (ret_t::NUMERIC / NULLIF(n_t, 0)
       - ret_c::NUMERIC / NULLIF(n_c, 0))
        / NULLIF(ret_c::NUMERIC / NULLIF(n_c, 0), 0) * 100,
        2
    )                                                      AS lift_pct
FROM pivoted
ORDER BY lift_pp DESC, channel;


-- ============================================================
-- Part C: Full segment cross-tab
-- ============================================================

SELECT
    platform,
    channel,
    variant,
    COUNT(*)                           AS n_users,
    SUM(retained_d7)                   AS n_retained_d7,
    ROUND(AVG(retained_d7) * 100, 2)   AS d7_retention_pct,
    SUM(converted)                     AS purchasers,
    ROUND(SUM(total_revenue), 2)       AS total_revenue,
    ROUND(AVG(total_revenue), 4)       AS arpu
FROM v_experiment_analysis
WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
GROUP BY platform, channel, variant
ORDER BY platform, channel, variant;


-- ============================================================
-- Part D: Novelty effect check by assignment week
-- ============================================================

SELECT
    DATE_TRUNC('week', install_date)::DATE AS assignment_week,
    variant,
    COUNT(*)                               AS n_users,
    SUM(retained_d7)                       AS n_retained,
    ROUND(AVG(retained_d7) * 100, 2)       AS d7_retention_pct
FROM v_experiment_analysis
WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
GROUP BY DATE_TRUNC('week', install_date)::DATE, variant
ORDER BY assignment_week, variant;
