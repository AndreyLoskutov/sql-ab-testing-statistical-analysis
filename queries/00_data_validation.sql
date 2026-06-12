-- ============================================================
-- Project:          sql-ab-testing-statistical-analysis
-- File:             00_data_validation.sql
-- Purpose:          Data quality checks before statistical analysis
-- Dialect:          PostgreSQL 15
-- ============================================================

-- 1. Assignment counts by variant.
SELECT
    'assignment_counts' AS check_name,
    variant,
    COUNT(*)            AS users
FROM experiment_assignments
WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
GROUP BY variant
ORDER BY variant;

-- 2. Duplicate assignments. Expected result: 0 rows.
SELECT
    'duplicate_assignments' AS check_name,
    experiment_id,
    user_id,
    COUNT(*)                AS assignment_rows
FROM experiment_assignments
GROUP BY experiment_id, user_id
HAVING COUNT(*) > 1;

-- 3. Orphan events. Expected result: 0.
SELECT
    'orphan_events' AS check_name,
    COUNT(*)        AS orphan_event_count
FROM experiment_events e
WHERE NOT EXISTS (
    SELECT 1
    FROM experiment_assignments a
    WHERE a.experiment_id = e.experiment_id
      AND a.user_id       = e.user_id
);

-- 4. D7 active event date alignment. Expected result: 0.
SELECT
    'bad_d7_event_dates' AS check_name,
    COUNT(*)             AS bad_event_count
FROM experiment_events e
JOIN experiment_assignments a
  ON a.experiment_id = e.experiment_id
 AND a.user_id       = e.user_id
WHERE e.experiment_id = 'G5_ONBOARD_Q2_2023'
  AND e.event_type = 'day7_active'
  AND e.event_date <> a.assigned_at::DATE + 7;

-- 5. Purchase events before assignment. Expected result: 0.
SELECT
    'purchase_before_assignment' AS check_name,
    COUNT(*)                     AS bad_event_count
FROM experiment_events e
JOIN experiment_assignments a
  ON a.experiment_id = e.experiment_id
 AND a.user_id       = e.user_id
WHERE e.experiment_id = 'G5_ONBOARD_Q2_2023'
  AND e.event_type = 'purchase'
  AND e.created_at < a.assigned_at;

-- 6. Primary and revenue metric reconciliation by variant.
SELECT
    variant,
    COUNT(*)                                   AS users,
    SUM(retained_d7)                           AS retained_d7,
    ROUND(AVG(retained_d7) * 100, 2)           AS d7_retention_pct,
    SUM(converted)                             AS purchasers,
    ROUND(SUM(total_revenue), 2)               AS total_revenue,
    ROUND(AVG(total_revenue), 4)               AS arpu
FROM v_experiment_analysis
WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
GROUP BY variant
ORDER BY variant;

-- 7. Segment sample sizes. Segment analysis is exploratory, so
-- these counts should be inspected before interpreting segment lifts.
SELECT
    platform,
    channel,
    variant,
    COUNT(*) AS users
FROM v_experiment_analysis
WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
GROUP BY platform, channel, variant
ORDER BY platform, channel, variant;
