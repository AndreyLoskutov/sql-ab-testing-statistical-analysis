-- ============================================================
-- Project:          sql-ab-testing-statistical-analysis
-- File:             01_experiment_setup.sql
-- Business question: How many users are needed per arm before
--                   the experiment can detect the target effect?
-- Dialect:          PostgreSQL 15
-- ============================================================

-- ============================================================
-- Part A: Sample size calculator for a two-proportion Z-test
-- ============================================================
-- Standard approximation for equal allocation:
--
-- n per arm =
--   [z_alpha * sqrt(2 * p_bar * (1 - p_bar))
--    + z_beta * sqrt(p0 * (1 - p0) + p1 * (1 - p1))]^2
--   / (p1 - p0)^2
--
-- p0 = baseline rate
-- p1 = baseline rate + minimum detectable effect
-- p_bar = (p0 + p1) / 2
-- z_alpha = 1.96 for two-sided alpha 0.05
-- z_beta = 0.8416 for 80% power
-- ============================================================

WITH experiment_params AS (
    SELECT
        experiment_id,
        experiment_name,
        baseline_rate                              AS p0,
        baseline_rate + target_mde                 AS p1,
        target_mde                                 AS mde,
        alpha,
        stat_power,
        CASE
            WHEN alpha = 0.010 THEN 2.5760
            WHEN alpha = 0.050 THEN 1.9600
            WHEN alpha = 0.100 THEN 1.6449
        END                                        AS z_alpha,
        CASE
            WHEN stat_power = 0.800 THEN 0.8416
            WHEN stat_power = 0.900 THEN 1.2816
            WHEN stat_power = 0.950 THEN 1.6449
        END                                        AS z_beta
    FROM experiments
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
),
current_sample AS (
    SELECT
        experiment_id,
        COUNT(*) FILTER (WHERE variant = 'control')   AS current_control_n,
        COUNT(*) FILTER (WHERE variant = 'treatment') AS current_treatment_n
    FROM experiment_assignments
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
    GROUP BY experiment_id
),
sample_size_calc AS (
    SELECT
        p.*,
        (p0 + p1) / 2.0 AS p_bar,
        CEIL(
            POWER(
                z_alpha * SQRT(2 * ((p0 + p1) / 2.0) * (1 - ((p0 + p1) / 2.0)))
              + z_beta  * SQRT(p0 * (1 - p0) + p1 * (1 - p1)),
                2
            )
            / POWER(mde, 2)
        ) AS n_per_arm_min
    FROM experiment_params p
)
SELECT
    s.experiment_id,
    s.experiment_name,
    ROUND(s.p0 * 100, 1)                         AS baseline_rate_pct,
    ROUND(s.p1 * 100, 1)                         AS target_rate_pct,
    ROUND(s.mde * 100, 1)                        AS mde_pp,
    ROUND(s.alpha * 100, 1)                      AS alpha_pct,
    ROUND(s.stat_power * 100, 1)                 AS power_pct,
    s.n_per_arm_min,
    s.n_per_arm_min * 2                          AS n_total_min,
    c.current_control_n,
    c.current_treatment_n,
    CASE
        WHEN LEAST(c.current_control_n, c.current_treatment_n) >= s.n_per_arm_min
        THEN 'POWERED'
        ELSE 'UNDERPOWERED_DEMO'
    END                                          AS power_status,
    CEIL((s.n_per_arm_min * 2) / 5000.0)         AS days_needed_at_5k_installs_per_day
FROM sample_size_calc s
JOIN current_sample c
  ON c.experiment_id = s.experiment_id;

-- Expected result for this demo:
-- baseline_rate_pct = 34.0
-- target_rate_pct   = 40.0
-- n_per_arm_min     = 1016
-- current sample    = 50 control / 51 treatment
-- power_status      = UNDERPOWERED_DEMO


-- ============================================================
-- Part B: Production traffic sensitivity table
-- ============================================================
WITH params AS (
    SELECT
        baseline_rate                              AS p0,
        baseline_rate + target_mde                 AS p1,
        target_mde                                 AS mde,
        CASE
            WHEN alpha = 0.010 THEN 2.5760
            WHEN alpha = 0.050 THEN 1.9600
            WHEN alpha = 0.100 THEN 1.6449
        END                                        AS z_alpha,
        CASE
            WHEN stat_power = 0.800 THEN 0.8416
            WHEN stat_power = 0.900 THEN 1.2816
            WHEN stat_power = 0.950 THEN 1.6449
        END                                        AS z_beta
    FROM experiments
    WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
),
required_n AS (
    SELECT
        CEIL(
            POWER(
                z_alpha * SQRT(2 * ((p0 + p1) / 2.0) * (1 - ((p0 + p1) / 2.0)))
              + z_beta  * SQRT(p0 * (1 - p0) + p1 * (1 - p1)),
                2
            )
            / POWER(mde, 2)
        ) AS n_per_arm_min
    FROM params
),
daily_schedule AS (
    SELECT unnest(ARRAY[1, 3, 7, 14, 21]) AS days_running
)
SELECT
    d.days_running,
    d.days_running * 5000 / 2              AS projected_n_per_arm,
    r.n_per_arm_min,
    CASE
        WHEN d.days_running * 5000 / 2 >= r.n_per_arm_min
        THEN 'TARGET_REACHED'
        ELSE 'UNDERPOWERED'
    END                                    AS power_status
FROM daily_schedule d
CROSS JOIN required_n r
ORDER BY d.days_running;
