-- ============================================================
-- Project:   sql-ab-testing-statistical-analysis
-- Purpose:   Synthetic data for a mobile-game onboarding A/B test
-- Scale:     101 users: 50 control, 51 treatment
-- Note:      All users, dates, and revenue values are synthetic.
-- ============================================================

INSERT INTO experiments (
    experiment_id,
    experiment_name,
    hypothesis,
    start_date,
    end_date,
    primary_metric,
    baseline_rate,
    target_mde,
    alpha,
    stat_power,
    traffic_split,
    status
) VALUES (
    'G5_ONBOARD_Q2_2023',
    'Onboarding Flow Redesign - Q2 2023',
    'A simplified 3-step onboarding flow will increase D7 retention by at least 6 percentage points versus the existing 7-step flow.',
    '2023-04-01',
    '2023-04-14',
    'day7_retention_rate',
    0.3400,
    0.0600,
    0.050,
    0.800,
    0.500,
    'concluded'
);

-- Assignment design:
--   Control:   50 users, iOS 30 / Android 20, meta 20 / google 15 / organic 15
--   Treatment: 51 users, iOS 31 / Android 20, meta 21 / google 15 / organic 15
-- Primary metric:
--   Control retained D7:   17/50 = 34.00%
--   Treatment retained D7: 21/51 = 41.18%
-- Revenue metric:
--   Control ARPU:   $37.50 / 50 = $0.7500
--   Treatment ARPU: $42.19 / 51 = $0.8273 (+10.30%)

INSERT INTO experiment_assignments
    (assignment_id, experiment_id, user_id, variant, assigned_at, platform, channel)
VALUES
-- Control / iOS / meta: 15 users
(  1,'G5_ONBOARD_Q2_2023','u_c_001','control','2023-04-01 08:12:05','iOS','meta'),
(  2,'G5_ONBOARD_Q2_2023','u_c_002','control','2023-04-01 09:34:17','iOS','meta'),
(  3,'G5_ONBOARD_Q2_2023','u_c_003','control','2023-04-01 11:05:44','iOS','meta'),
(  4,'G5_ONBOARD_Q2_2023','u_c_004','control','2023-04-02 08:22:30','iOS','meta'),
(  5,'G5_ONBOARD_Q2_2023','u_c_005','control','2023-04-02 10:44:12','iOS','meta'),
(  6,'G5_ONBOARD_Q2_2023','u_c_006','control','2023-04-02 13:15:58','iOS','meta'),
(  7,'G5_ONBOARD_Q2_2023','u_c_007','control','2023-04-03 09:01:23','iOS','meta'),
(  8,'G5_ONBOARD_Q2_2023','u_c_008','control','2023-04-03 11:47:36','iOS','meta'),
(  9,'G5_ONBOARD_Q2_2023','u_c_009','control','2023-04-04 08:55:04','iOS','meta'),
( 10,'G5_ONBOARD_Q2_2023','u_c_010','control','2023-04-04 14:22:11','iOS','meta'),
( 11,'G5_ONBOARD_Q2_2023','u_c_011','control','2023-04-05 09:30:00','iOS','meta'),
( 12,'G5_ONBOARD_Q2_2023','u_c_012','control','2023-04-05 12:18:42','iOS','meta'),
( 13,'G5_ONBOARD_Q2_2023','u_c_013','control','2023-04-06 08:04:51','iOS','meta'),
( 14,'G5_ONBOARD_Q2_2023','u_c_014','control','2023-04-06 10:33:19','iOS','meta'),
( 15,'G5_ONBOARD_Q2_2023','u_c_015','control','2023-04-07 09:12:07','iOS','meta'),
-- Control / iOS / google: 10 users
( 16,'G5_ONBOARD_Q2_2023','u_c_016','control','2023-04-07 11:45:33','iOS','google'),
( 17,'G5_ONBOARD_Q2_2023','u_c_017','control','2023-04-08 08:29:56','iOS','google'),
( 18,'G5_ONBOARD_Q2_2023','u_c_018','control','2023-04-08 13:01:22','iOS','google'),
( 19,'G5_ONBOARD_Q2_2023','u_c_019','control','2023-04-09 09:55:48','iOS','google'),
( 20,'G5_ONBOARD_Q2_2023','u_c_020','control','2023-04-09 14:17:05','iOS','google'),
( 21,'G5_ONBOARD_Q2_2023','u_c_021','control','2023-04-10 08:44:13','iOS','google'),
( 22,'G5_ONBOARD_Q2_2023','u_c_022','control','2023-04-10 11:22:40','iOS','google'),
( 23,'G5_ONBOARD_Q2_2023','u_c_023','control','2023-04-11 09:08:27','iOS','google'),
( 24,'G5_ONBOARD_Q2_2023','u_c_024','control','2023-04-11 13:44:55','iOS','google'),
( 25,'G5_ONBOARD_Q2_2023','u_c_025','control','2023-04-12 10:30:18','iOS','google'),
-- Control / iOS / organic: 5 users
( 26,'G5_ONBOARD_Q2_2023','u_c_026','control','2023-04-12 14:52:34','iOS','organic'),
( 27,'G5_ONBOARD_Q2_2023','u_c_027','control','2023-04-13 09:17:46','iOS','organic'),
( 28,'G5_ONBOARD_Q2_2023','u_c_028','control','2023-04-13 11:33:09','iOS','organic'),
( 29,'G5_ONBOARD_Q2_2023','u_c_029','control','2023-04-14 08:21:53','iOS','organic'),
( 30,'G5_ONBOARD_Q2_2023','u_c_030','control','2023-04-14 12:05:27','iOS','organic'),
-- Control / Android / google: 5 users
( 31,'G5_ONBOARD_Q2_2023','u_c_031','control','2023-04-01 15:44:02','Android','google'),
( 32,'G5_ONBOARD_Q2_2023','u_c_032','control','2023-04-02 16:22:38','Android','google'),
( 33,'G5_ONBOARD_Q2_2023','u_c_033','control','2023-04-03 14:11:55','Android','google'),
( 34,'G5_ONBOARD_Q2_2023','u_c_034','control','2023-04-04 15:48:19','Android','google'),
( 35,'G5_ONBOARD_Q2_2023','u_c_035','control','2023-04-05 13:27:44','Android','google'),
-- Control / Android / meta: 5 users
( 36,'G5_ONBOARD_Q2_2023','u_c_036','control','2023-04-06 14:55:08','Android','meta'),
( 37,'G5_ONBOARD_Q2_2023','u_c_037','control','2023-04-07 16:38:23','Android','meta'),
( 38,'G5_ONBOARD_Q2_2023','u_c_038','control','2023-04-08 15:14:47','Android','meta'),
( 39,'G5_ONBOARD_Q2_2023','u_c_039','control','2023-04-09 13:52:01','Android','meta'),
( 40,'G5_ONBOARD_Q2_2023','u_c_040','control','2023-04-10 14:29:35','Android','meta'),
-- Control / Android / organic: 10 users
( 41,'G5_ONBOARD_Q2_2023','u_c_041','control','2023-04-11 15:07:59','Android','organic'),
( 42,'G5_ONBOARD_Q2_2023','u_c_042','control','2023-04-11 16:45:13','Android','organic'),
( 43,'G5_ONBOARD_Q2_2023','u_c_043','control','2023-04-12 13:23:27','Android','organic'),
( 44,'G5_ONBOARD_Q2_2023','u_c_044','control','2023-04-12 15:01:41','Android','organic'),
( 45,'G5_ONBOARD_Q2_2023','u_c_045','control','2023-04-13 14:39:55','Android','organic'),
( 46,'G5_ONBOARD_Q2_2023','u_c_046','control','2023-04-13 16:18:09','Android','organic'),
( 47,'G5_ONBOARD_Q2_2023','u_c_047','control','2023-04-14 13:56:23','Android','organic'),
( 48,'G5_ONBOARD_Q2_2023','u_c_048','control','2023-04-14 15:34:37','Android','organic'),
( 49,'G5_ONBOARD_Q2_2023','u_c_049','control','2023-04-14 17:12:51','Android','organic'),
( 50,'G5_ONBOARD_Q2_2023','u_c_050','control','2023-04-14 18:51:05','Android','organic'),
-- Treatment / iOS / meta: 16 users
( 51,'G5_ONBOARD_Q2_2023','u_t_001','treatment','2023-04-01 08:15:22','iOS','meta'),
( 52,'G5_ONBOARD_Q2_2023','u_t_002','treatment','2023-04-01 09:47:38','iOS','meta'),
( 53,'G5_ONBOARD_Q2_2023','u_t_003','treatment','2023-04-01 11:24:54','iOS','meta'),
( 54,'G5_ONBOARD_Q2_2023','u_t_004','treatment','2023-04-02 08:32:10','iOS','meta'),
( 55,'G5_ONBOARD_Q2_2023','u_t_005','treatment','2023-04-02 10:09:26','iOS','meta'),
( 56,'G5_ONBOARD_Q2_2023','u_t_006','treatment','2023-04-02 12:46:42','iOS','meta'),
( 57,'G5_ONBOARD_Q2_2023','u_t_007','treatment','2023-04-03 09:23:58','iOS','meta'),
( 58,'G5_ONBOARD_Q2_2023','u_t_008','treatment','2023-04-03 11:01:14','iOS','meta'),
( 59,'G5_ONBOARD_Q2_2023','u_t_009','treatment','2023-04-03 13:38:30','iOS','meta'),
( 60,'G5_ONBOARD_Q2_2023','u_t_010','treatment','2023-04-04 08:15:46','iOS','meta'),
( 61,'G5_ONBOARD_Q2_2023','u_t_011','treatment','2023-04-04 10:53:02','iOS','meta'),
( 62,'G5_ONBOARD_Q2_2023','u_t_012','treatment','2023-04-05 09:30:18','iOS','meta'),
( 63,'G5_ONBOARD_Q2_2023','u_t_013','treatment','2023-04-05 12:07:34','iOS','meta'),
( 64,'G5_ONBOARD_Q2_2023','u_t_014','treatment','2023-04-06 08:44:50','iOS','meta'),
( 65,'G5_ONBOARD_Q2_2023','u_t_015','treatment','2023-04-06 11:22:06','iOS','meta'),
( 66,'G5_ONBOARD_Q2_2023','u_t_016','treatment','2023-04-07 09:59:22','iOS','meta'),
-- Treatment / iOS / organic: 5 users
( 67,'G5_ONBOARD_Q2_2023','u_t_017','treatment','2023-04-07 12:36:38','iOS','organic'),
( 68,'G5_ONBOARD_Q2_2023','u_t_018','treatment','2023-04-08 08:13:54','iOS','organic'),
( 69,'G5_ONBOARD_Q2_2023','u_t_019','treatment','2023-04-08 10:51:10','iOS','organic'),
( 70,'G5_ONBOARD_Q2_2023','u_t_020','treatment','2023-04-09 09:28:26','iOS','organic'),
( 71,'G5_ONBOARD_Q2_2023','u_t_021','treatment','2023-04-09 12:05:42','iOS','organic'),
-- Treatment / iOS / google: 10 users
( 72,'G5_ONBOARD_Q2_2023','u_t_022','treatment','2023-04-10 08:42:58','iOS','google'),
( 73,'G5_ONBOARD_Q2_2023','u_t_023','treatment','2023-04-10 11:20:14','iOS','google'),
( 74,'G5_ONBOARD_Q2_2023','u_t_024','treatment','2023-04-11 09:57:30','iOS','google'),
( 75,'G5_ONBOARD_Q2_2023','u_t_025','treatment','2023-04-11 13:34:46','iOS','google'),
( 76,'G5_ONBOARD_Q2_2023','u_t_026','treatment','2023-04-12 08:12:02','iOS','google'),
( 77,'G5_ONBOARD_Q2_2023','u_t_027','treatment','2023-04-12 10:49:18','iOS','google'),
( 78,'G5_ONBOARD_Q2_2023','u_t_028','treatment','2023-04-13 09:26:34','iOS','google'),
( 79,'G5_ONBOARD_Q2_2023','u_t_029','treatment','2023-04-13 12:03:50','iOS','google'),
( 80,'G5_ONBOARD_Q2_2023','u_t_030','treatment','2023-04-14 08:41:06','iOS','google'),
( 81,'G5_ONBOARD_Q2_2023','u_t_031','treatment','2023-04-14 11:18:22','iOS','google'),
-- Treatment / Android / google: 5 users
( 82,'G5_ONBOARD_Q2_2023','u_t_032','treatment','2023-04-01 15:55:38','Android','google'),
( 83,'G5_ONBOARD_Q2_2023','u_t_033','treatment','2023-04-02 17:32:54','Android','google'),
( 84,'G5_ONBOARD_Q2_2023','u_t_034','treatment','2023-04-03 16:10:10','Android','google'),
( 85,'G5_ONBOARD_Q2_2023','u_t_035','treatment','2023-04-04 15:47:26','Android','google'),
( 86,'G5_ONBOARD_Q2_2023','u_t_036','treatment','2023-04-05 14:24:42','Android','google'),
-- Treatment / Android / meta: 5 users
( 87,'G5_ONBOARD_Q2_2023','u_t_037','treatment','2023-04-06 16:01:58','Android','meta'),
( 88,'G5_ONBOARD_Q2_2023','u_t_038','treatment','2023-04-07 14:39:14','Android','meta'),
( 89,'G5_ONBOARD_Q2_2023','u_t_039','treatment','2023-04-08 15:16:30','Android','meta'),
( 90,'G5_ONBOARD_Q2_2023','u_t_040','treatment','2023-04-09 13:53:46','Android','meta'),
( 91,'G5_ONBOARD_Q2_2023','u_t_041','treatment','2023-04-10 16:31:02','Android','meta'),
-- Treatment / Android / organic: 10 users
( 92,'G5_ONBOARD_Q2_2023','u_t_042','treatment','2023-04-11 15:08:18','Android','organic'),
( 93,'G5_ONBOARD_Q2_2023','u_t_043','treatment','2023-04-11 17:45:34','Android','organic'),
( 94,'G5_ONBOARD_Q2_2023','u_t_044','treatment','2023-04-12 14:22:50','Android','organic'),
( 95,'G5_ONBOARD_Q2_2023','u_t_045','treatment','2023-04-12 16:00:06','Android','organic'),
( 96,'G5_ONBOARD_Q2_2023','u_t_046','treatment','2023-04-13 14:37:22','Android','organic'),
( 97,'G5_ONBOARD_Q2_2023','u_t_047','treatment','2023-04-13 17:14:38','Android','organic'),
( 98,'G5_ONBOARD_Q2_2023','u_t_048','treatment','2023-04-14 14:51:54','Android','organic'),
( 99,'G5_ONBOARD_Q2_2023','u_t_049','treatment','2023-04-14 16:29:10','Android','organic'),
(100,'G5_ONBOARD_Q2_2023','u_t_050','treatment','2023-04-14 18:06:26','Android','organic'),
(101,'G5_ONBOARD_Q2_2023','u_t_051','treatment','2023-04-14 19:43:42','Android','organic');

-- Install events for every assigned user.
INSERT INTO experiment_events
    (event_id, experiment_id, user_id, event_type, event_value, event_date, created_at)
SELECT
    ROW_NUMBER() OVER (ORDER BY assignment_id) AS event_id,
    experiment_id,
    user_id,
    'install'                                 AS event_type,
    NULL                                      AS event_value,
    assigned_at::DATE                         AS event_date,
    assigned_at                               AS created_at
FROM experiment_assignments
WHERE experiment_id = 'G5_ONBOARD_Q2_2023';

-- D7 active events. Retained users are distributed across platform
-- and channel so segment outputs are realistic and reproducible.
INSERT INTO experiment_events
    (event_id, experiment_id, user_id, event_type, event_value, event_date, created_at)
SELECT
    200 + ROW_NUMBER() OVER (ORDER BY assignment_id) AS event_id,
    experiment_id,
    user_id,
    'day7_active'                                    AS event_type,
    NULL                                             AS event_value,
    assigned_at::DATE + 7                            AS event_date,
    assigned_at + INTERVAL '7 days'                  AS created_at
FROM experiment_assignments
WHERE experiment_id = 'G5_ONBOARD_Q2_2023'
  AND user_id IN (
    -- Control retained users: 17
    'u_c_001','u_c_002','u_c_003','u_c_004','u_c_005','u_c_006',
    'u_c_016','u_c_017','u_c_018',
    'u_c_026','u_c_027',
    'u_c_031','u_c_032',
    'u_c_036','u_c_037',
    'u_c_041','u_c_042',
    -- Treatment retained users: 21
    'u_t_001','u_t_002','u_t_003','u_t_004','u_t_005','u_t_006','u_t_007','u_t_008',
    'u_t_017','u_t_018',
    'u_t_022','u_t_023','u_t_024','u_t_025',
    'u_t_032','u_t_033',
    'u_t_037','u_t_038',
    'u_t_042','u_t_043','u_t_044'
  );

-- Purchase events. Values are synthetic net revenue per user.
-- User-level ARPU, including non-purchasers:
--   Control:   $37.50 / 50 = $0.7500
--   Treatment: $42.19 / 51 = $0.8273 (+10.30%)
WITH purchase_seed(user_id, event_value, days_after_assignment) AS (
    VALUES
    ('u_c_001', 0.99, 2), ('u_c_002', 1.99, 2), ('u_c_003', 2.99, 2),
    ('u_c_004', 0.99, 2), ('u_c_016', 2.49, 2), ('u_c_017', 1.99, 2),
    ('u_c_018', 4.99, 2), ('u_c_026', 0.99, 2), ('u_c_027', 2.49, 2),
    ('u_c_031', 1.99, 2), ('u_c_032', 0.99, 2), ('u_c_036', 2.49, 2),
    ('u_c_037', 4.99, 2), ('u_c_041', 1.99, 2), ('u_c_042', 5.14, 2),
    ('u_t_001', 0.99, 2), ('u_t_002', 1.99, 2), ('u_t_003', 2.49, 2),
    ('u_t_004', 0.99, 2), ('u_t_005', 2.49, 2), ('u_t_006', 1.99, 2),
    ('u_t_017', 4.99, 2), ('u_t_018', 0.99, 2), ('u_t_022', 2.49, 2),
    ('u_t_023', 1.99, 2), ('u_t_024', 0.99, 2), ('u_t_025', 2.49, 2),
    ('u_t_032', 4.99, 2), ('u_t_033', 1.99, 2), ('u_t_037', 2.49, 2),
    ('u_t_038', 0.99, 2), ('u_t_042', 1.99, 2), ('u_t_043', 2.49, 2),
    ('u_t_044', 2.37, 2)
)
INSERT INTO experiment_events
    (event_id, experiment_id, user_id, event_type, event_value, event_date, created_at)
SELECT
    300 + ROW_NUMBER() OVER (ORDER BY a.assignment_id) AS event_id,
    a.experiment_id,
    a.user_id,
    'purchase'                                        AS event_type,
    p.event_value                                     AS event_value,
    a.assigned_at::DATE + p.days_after_assignment     AS event_date,
    a.assigned_at + (p.days_after_assignment * INTERVAL '1 day') + INTERVAL '2 hours'
                                                        AS created_at
FROM purchase_seed p
JOIN experiment_assignments a
  ON a.experiment_id = 'G5_ONBOARD_Q2_2023'
 AND a.user_id = p.user_id
ORDER BY a.assignment_id;
