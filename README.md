# A/B Testing and Statistical Analysis in SQL

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-336791?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-analytics-blue)

## Author

Created by **Andrey Loskutov**

- GitHub: [andreyloskutov](https://github.com/andreyloskutov)
- LinkedIn: [Andrey Loskutov](https://www.linkedin.com/in/andreyloskutov/)

## Project Summary

This project is a recruiter-ready SQL portfolio case study for analyzing a product A/B test end to end in PostgreSQL.

The synthetic business question:

> Does a simplified 3-step onboarding flow improve Day-7 retention compared with the existing 7-step onboarding flow?

The project walks through the same analytical workflow a Data Analyst, BI Analyst, Product Analyst, or Analytics Engineer would use in a real experimentation review:

1. Validate the experiment data.
2. Estimate required sample size and determine whether the sample is sufficiently powered.
3. Check sample-ratio mismatch before reading metric results.
4. Test the primary metric with a two-proportion Z-test.
5. Build confidence intervals for the treatment effect.
6. Estimate practical effect size and revenue upside.
7. Review exploratory segment breakdowns.
8. Translate statistical results into a business recommendation.

All data is synthetic. No real user data or proprietary company data is included.

## Business Context

A mobile gaming company is testing whether a shorter onboarding flow improves D7 retention. Retention is the primary metric because early engagement strongly affects downstream monetization, LTV, and paid acquisition efficiency.

The demo dataset is intentionally small so the project is easy to run locally:

| Item | Value |
|---|---:|
| Control users | 50 |
| Treatment users | 51 |
| Control D7 retention | 34.00% |
| Treatment D7 retention | 41.18% |
| Observed lift | +7.18 percentage points |
| Demo Z-test result | Not significant, underpowered |

The project also includes a clearly labeled production-scale projection to show how the same analysis would be interpreted if the observed lift repeated with adequate sample size.

## What This Demonstrates

| Skill | File |
|---|---|
| Data validation before analysis | `queries/00_data_validation.sql` |
| Experiment design and power analysis | `queries/01_experiment_setup.sql` |
| Sample Ratio Mismatch check | `queries/02_srm_check.sql` |
| Two-proportion Z-test | `queries/03_significance_test.sql` |
| Approximate p-value in SQL | `queries/03_significance_test.sql` |
| Welch's t-test for ARPU | `queries/03_significance_test.sql` |
| Confidence intervals | `queries/04_confidence_intervals.sql` |
| Cohen's h effect size | `queries/05_effect_size_decision.sql` |
| Revenue projection | `queries/05_effect_size_decision.sql` |
| Segment analysis | `queries/06_segment_breakdown.sql` |
| Novelty-effect check | `queries/06_segment_breakdown.sql` |
| Clean user-grain analytical view | `schema.sql` |

## Repository Structure

```text
sql-ab-testing-statistical-analysis/
|-- README.md
|-- LICENSE
|-- docker-compose.yml
|-- run_all.sql
|-- schema.sql
|-- data.sql
|-- queries/
|   |-- 00_data_validation.sql
|   |-- 01_experiment_setup.sql
|   |-- 02_srm_check.sql
|   |-- 03_significance_test.sql
|   |-- 04_confidence_intervals.sql
|   |-- 05_effect_size_decision.sql
|   `-- 06_segment_breakdown.sql
`-- results/
    `-- sample_output.md
```

## Data Model

### `experiments`

One row per experiment. Stores design parameters used by the analysis.

| Column | Meaning |
|---|---|
| `experiment_id` | Stable experiment identifier |
| `experiment_name` | Human-readable experiment name |
| `primary_metric` | Primary decision metric |
| `baseline_rate` | Historical baseline for power analysis |
| `target_mde` | Minimum detectable effect, absolute |
| `alpha` | Type I error threshold |
| `stat_power` | Target statistical power |
| `traffic_split` | Planned treatment allocation |
| `status` | Experiment lifecycle status |

### `experiment_assignments`

One row per assigned user per experiment.

| Column | Meaning |
|---|---|
| `user_id` | Synthetic user identifier |
| `variant` | `control` or `treatment` |
| `assigned_at` | Assignment timestamp |
| `platform` | `iOS` or `Android` |
| `channel` | Acquisition channel |
| `country` | ISO country code |

### `experiment_events`

Event-grain table with install, retention, and purchase events.

| Column | Meaning |
|---|---|
| `event_type` | `install`, `day7_active`, `purchase`, or `level_complete` |
| `event_value` | Purchase revenue for purchase events only |
| `event_date` | Event date |
| `created_at` | Event timestamp |

### `v_experiment_analysis`

Analysis-ready one-row-per-user view. It pre-aggregates events into:

- `retained_d7`
- `converted`
- `total_revenue`

This prevents duplicate counts when joining retention and purchase events.

## How to Run

Requirements:

- Docker Desktop

Start PostgreSQL with Docker:

```bash
docker compose up -d
```

Run the full pipeline from inside the Docker container:

```bash
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/run_all.sql
```

Optional: if `psql` is installed locally, connect through host port `15432`:

```bash
psql -h localhost -p 15432 -U postgres -d ab_testing -f run_all.sql
```

Default password:

```text
postgres
```

Run individual steps:

```bash
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/schema.sql
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/data.sql
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/queries/00_data_validation.sql
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/queries/01_experiment_setup.sql
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/queries/02_srm_check.sql
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/queries/03_significance_test.sql
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/queries/04_confidence_intervals.sql
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/queries/05_effect_size_decision.sql
docker compose exec postgres psql -U postgres -d ab_testing -f /workspace/queries/06_segment_breakdown.sql
```

## Key Results

### Power Analysis

The experiment design targets:

| Parameter | Value |
|---|---:|
| Baseline D7 retention | 34.0% |
| Minimum detectable effect | +6.0pp |
| Alpha | 5.0% |
| Power | 80.0% |
| Required sample size | 1,016 users per arm |

The demo has only 50/51 users, so it is intentionally underpowered.

### Primary Metric

| Metric | Control | Treatment | Lift |
|---|---:|---:|---:|
| Users | 50 | 51 | - |
| D7 retained users | 17 | 21 | - |
| D7 retention | 34.00% | 41.18% | +7.18pp |
| Relative lift | - | - | +21.11% |
| Z-statistic | - | - | 0.7444 |
| Approx p-value | - | - | 0.4567 |

Conclusion: the demo data is directionally positive but not statistically significant.

### Confidence Interval

| Estimate | Value |
|---|---:|
| Point estimate | +7.18pp |
| 95% CI | -11.66pp to +26.01pp |

The interval crosses zero, so the demo does not prove a positive effect.

### Revenue Projection

| Metric | Control | Treatment |
|---|---:|---:|
| ARPU | $0.7500 | $0.8273 |
| ARPU lift | - | +10.30% |

If this ARPU lift repeated at production scale with 75,000 treatment installs per day, the projected annual revenue lift would be about **$2.11M**. This is a projection only, not a launch decision from the underpowered demo.

## Segment Readout

Segment results are exploratory and are not corrected for multiple comparisons.

| Segment | Control | Treatment | Lift |
|---|---:|---:|---:|
| Android | 30.00% | 35.00% | +5.00pp |
| iOS | 36.67% | 45.16% | +8.49pp |
| Meta | 40.00% | 47.62% | +7.62pp |
| Google | 33.33% | 40.00% | +6.67pp |
| Organic | 26.67% | 33.33% | +6.67pp |

No segment shows a negative directional effect in the synthetic data.

## Final Interpretation

The correct business recommendation from this demo is:

> Do not ship based on the demo sample alone. The observed lift is promising and economically meaningful, but the sample is underpowered. Run the experiment to the required sample size, monitor SRM and guardrail metrics, and move to rollout review only if the lift repeats with a confidence interval fully above zero.

## Limitations

- The dataset is synthetic and intentionally small.
- The demo is designed to illustrate the workflow, not to prove a real product result.
- P-values use an approximation so the SQL remains self-contained.
- Segment analysis is exploratory and not corrected for multiple comparisons.
- Revenue projection assumes the observed ARPU lift repeats at production scale.

## Why This Project Is Portfolio-Relevant

This project shows more than SQL syntax. It demonstrates how to structure an experiment review around data quality, statistical validity, business interpretation, and reproducible analysis. That is the workflow hiring managers expect from strong Data Analyst, BI Analyst, Product Analyst, and Analytics Engineer candidates.
