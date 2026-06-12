\set ON_ERROR_STOP on

\echo 'Loading schema'
\ir schema.sql

\echo 'Loading synthetic data'
\ir data.sql

\echo 'Running data validation'
\ir queries/00_data_validation.sql

\echo 'Running experiment setup and power analysis'
\ir queries/01_experiment_setup.sql

\echo 'Running SRM check'
\ir queries/02_srm_check.sql

\echo 'Running significance tests'
\ir queries/03_significance_test.sql

\echo 'Running confidence intervals'
\ir queries/04_confidence_intervals.sql

\echo 'Running effect size and business decision'
\ir queries/05_effect_size_decision.sql

\echo 'Running segment breakdown'
\ir queries/06_segment_breakdown.sql
