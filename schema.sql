-- ============================================================
-- Project:   sql-ab-testing-statistical-analysis
-- Purpose:   PostgreSQL schema for an A/B experiment analysis pipeline
-- Scenario:  Synthetic mobile-game onboarding experiment
-- Dialect:   PostgreSQL 15
-- ============================================================

DROP TABLE IF EXISTS experiment_events      CASCADE;
DROP TABLE IF EXISTS experiment_assignments CASCADE;
DROP TABLE IF EXISTS experiments            CASCADE;

-- ------------------------------------------------------------
-- 1. experiments
-- One row per experiment with design parameters used by the
-- downstream analysis queries.
-- ------------------------------------------------------------
CREATE TABLE experiments (
    experiment_id    VARCHAR(60)    PRIMARY KEY,
    experiment_name  VARCHAR(200)   NOT NULL,
    hypothesis       TEXT,
    start_date       DATE           NOT NULL,
    end_date         DATE,
    primary_metric   VARCHAR(100)   NOT NULL,
    baseline_rate    NUMERIC(6, 4)  NOT NULL,
    target_mde       NUMERIC(6, 4)  NOT NULL,
    alpha            NUMERIC(4, 3)  NOT NULL DEFAULT 0.050,
    stat_power       NUMERIC(4, 3)  NOT NULL DEFAULT 0.800,
    traffic_split    NUMERIC(4, 3)  NOT NULL DEFAULT 0.500,
    status           VARCHAR(20)    NOT NULL DEFAULT 'planned',

    CONSTRAINT chk_experiments_dates
        CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT chk_experiments_baseline_rate
        CHECK (baseline_rate > 0 AND baseline_rate < 1),
    CONSTRAINT chk_experiments_target_mde
        CHECK (target_mde > 0 AND baseline_rate + target_mde < 1),
    CONSTRAINT chk_experiments_alpha
        CHECK (alpha IN (0.010, 0.050, 0.100)),
    CONSTRAINT chk_experiments_power
        CHECK (stat_power IN (0.800, 0.900, 0.950)),
    CONSTRAINT chk_experiments_traffic_split
        CHECK (traffic_split > 0 AND traffic_split < 1),
    CONSTRAINT chk_experiments_status
        CHECK (status IN ('planned', 'running', 'concluded', 'abandoned'))
);

-- ------------------------------------------------------------
-- 2. experiment_assignments
-- One row per user per experiment. The unique constraint enforces
-- that each user sees exactly one variant within an experiment.
-- ------------------------------------------------------------
CREATE TABLE experiment_assignments (
    assignment_id   BIGINT         PRIMARY KEY,
    experiment_id   VARCHAR(60)    NOT NULL REFERENCES experiments(experiment_id)
                                      ON DELETE CASCADE,
    user_id         VARCHAR(50)    NOT NULL,
    variant         VARCHAR(20)    NOT NULL,
    assigned_at     TIMESTAMP      NOT NULL,
    platform        VARCHAR(20)    NOT NULL,
    channel         VARCHAR(50)    NOT NULL,
    country         CHAR(2)        NOT NULL DEFAULT 'US',

    CONSTRAINT uq_assignment_experiment_user
        UNIQUE (experiment_id, user_id),
    CONSTRAINT chk_assignments_variant
        CHECK (variant IN ('control', 'treatment')),
    CONSTRAINT chk_assignments_platform
        CHECK (platform IN ('iOS', 'Android')),
    CONSTRAINT chk_assignments_channel
        CHECK (channel IN ('meta', 'google', 'organic', 'tiktok')),
    CONSTRAINT chk_assignments_country
        CHECK (country ~ '^[A-Z]{2}$')
);

CREATE INDEX idx_assignments_exp_variant
    ON experiment_assignments (experiment_id, variant);

CREATE INDEX idx_assignments_exp_segments
    ON experiment_assignments (experiment_id, platform, channel, variant);

-- ------------------------------------------------------------
-- 3. experiment_events
-- Event grain table. Events reference valid experiment assignments
-- so orphaned user events cannot enter the analytical pipeline.
-- ------------------------------------------------------------
CREATE TABLE experiment_events (
    event_id        BIGINT         PRIMARY KEY,
    experiment_id   VARCHAR(60)    NOT NULL,
    user_id         VARCHAR(50)    NOT NULL,
    event_type      VARCHAR(60)    NOT NULL,
    event_value     NUMERIC(12, 2),
    event_date      DATE           NOT NULL,
    created_at      TIMESTAMP      NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_events_assignment
        FOREIGN KEY (experiment_id, user_id)
        REFERENCES experiment_assignments (experiment_id, user_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_events_type
        CHECK (event_type IN ('install', 'day7_active', 'purchase', 'level_complete')),
    CONSTRAINT chk_events_value
        CHECK (
            (event_type = 'purchase' AND event_value IS NOT NULL AND event_value >= 0)
            OR
            (event_type <> 'purchase' AND event_value IS NULL)
        )
);

CREATE INDEX idx_events_exp_user
    ON experiment_events (experiment_id, user_id);

CREATE INDEX idx_events_type_date
    ON experiment_events (event_type, event_date);

-- ------------------------------------------------------------
-- Convenience view: one row per assigned user with analysis-ready
-- flags and revenue. This pre-aggregates events before analysis
-- to avoid duplicate counts in downstream joins.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_experiment_analysis AS
WITH user_event_rollup AS (
    SELECT
        experiment_id,
        user_id,
        MAX(CASE WHEN event_type = 'day7_active' THEN 1 ELSE 0 END) AS retained_d7,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END)    AS converted,
        COALESCE(
            SUM(CASE WHEN event_type = 'purchase' THEN event_value END),
            0
        )                                                          AS total_revenue
    FROM experiment_events
    GROUP BY experiment_id, user_id
)
SELECT
    a.experiment_id,
    a.user_id,
    a.variant,
    a.platform,
    a.channel,
    a.country,
    a.assigned_at::DATE                                            AS install_date,
    COALESCE(r.retained_d7, 0)                                      AS retained_d7,
    COALESCE(r.converted, 0)                                        AS converted,
    COALESCE(r.total_revenue, 0)                                    AS total_revenue
FROM experiment_assignments a
LEFT JOIN user_event_rollup r
       ON a.experiment_id = r.experiment_id
      AND a.user_id       = r.user_id;
