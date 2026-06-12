-- ============================================================
-- Project:          sql-ab-testing-statistical-analysis
-- File:             02_srm_check.sql
-- Business question: Did users get assigned to variants in the
--                   planned ratio?
-- Dialect:          PostgreSQL 15
-- ============================================================

-- Sample Ratio Mismatch (SRM) check using a chi-square statistic.
-- H0: observed assignment split matches the planned split.
-- For a two-arm experiment, df = 1 and the alpha 0.05 critical
-- value is 3.841.

WITH assignment_counts AS (
    SELECT
        variant,
        COUNT(DISTINCT user_id) AS observed_n
    FROM experiment_assignments
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY variant
),
totals AS (
    SELECT SUM(observed_n) AS total_assigned
    FROM assignment_counts
),
expected_counts AS (
    SELECT
        a.variant,
        a.observed_n,
        t.total_assigned,
        CASE
            WHEN a.variant = 'control'
            THEN t.total_assigned * (1 - e.traffic_split)
            ELSE t.total_assigned * e.traffic_split
        END AS expected_n
    FROM assignment_counts a
    CROSS JOIN totals t
    JOIN experiments e
      ON e.experiment_id = 'G5_ONBOARD_Q2_2023'
),
srm_components AS (
    SELECT
        variant,
        observed_n,
        expected_n,
        POWER(observed_n - expected_n, 2) / NULLIF(expected_n, 0) AS chi2_contribution,
        100.0 * (observed_n - expected_n) / NULLIF(expected_n, 0) AS deviation_pct
    FROM expected_counts
),
srm_summary AS (
    SELECT SUM(chi2_contribution) AS chi2_statistic
    FROM srm_components
)
SELECT
    c.variant,
    c.observed_n,
    ROUND(c.expected_n, 2)               AS expected_n,
    ROUND(c.deviation_pct, 2)            AS deviation_from_expected_pct,
    ROUND(c.chi2_contribution, 4)        AS chi2_contribution,
    ROUND(s.chi2_statistic, 4)           AS chi2_statistic,
    3.841                                AS critical_value_005,
    CASE
        WHEN s.chi2_statistic <= 3.841 THEN 'NO_SRM'
        WHEN s.chi2_statistic <= 5.000 THEN 'MILD_SRM_INVESTIGATE'
        ELSE 'SEVERE_SRM_STOP_ANALYSIS'
    END                                  AS srm_verdict
FROM srm_components c
CROSS JOIN srm_summary s
ORDER BY c.variant;

-- Expected result:
-- control observed = 50, treatment observed = 51
-- chi2_statistic = 0.0099
-- verdict = NO_SRM
