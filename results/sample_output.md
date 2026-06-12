# Sample Output: Onboarding A/B Test

All data is synthetic. The demo sample is intentionally underpowered.

## 00. Data Validation

Assignment counts:

| variant | users |
|---|---:|
| control | 50 |
| treatment | 51 |

Expected quality checks:

| check | expected result |
|---|---:|
| duplicate assignments | 0 rows |
| orphan events | 0 |
| bad D7 event dates | 0 |
| purchases before assignment | 0 |

Metric reconciliation:

| variant | users | retained_d7 | d7_retention_pct | purchasers | total_revenue | arpu |
|---|---:|---:|---:|---:|---:|---:|
| control | 50 | 17 | 34.00 | 15 | 37.50 | 0.7500 |
| treatment | 51 | 21 | 41.18 | 19 | 42.19 | 0.8273 |

## 01. Sample Size Requirements

| baseline_rate_pct | target_rate_pct | mde_pp | alpha_pct | power_pct | n_per_arm_min | n_total_min | current_control_n | current_treatment_n | power_status |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 34.0 | 40.0 | 6.0 | 5.0 | 80.0 | 1,016 | 2,032 | 50 | 51 | UNDERPOWERED_DEMO |

Interpretation: the demo is not large enough to prove or reject the target effect. At 5,000 installs/day with 50/50 allocation, the experiment would pass the sample-size requirement in about one day.

## 02. SRM Check

| variant | observed_n | expected_n | deviation_from_expected_pct | chi2_contribution | chi2_statistic | verdict |
|---|---:|---:|---:|---:|---:|---|
| control | 50 | 50.50 | -0.99 | 0.0050 | 0.0099 | NO_SRM |
| treatment | 51 | 50.50 | 0.99 | 0.0050 | 0.0099 | NO_SRM |

Decision: no sample-ratio mismatch detected.

## 03. Significance Test

Primary metric: D7 retention.

| n_control | n_treatment | control_rate_pct | treatment_rate_pct | absolute_lift_pp | relative_lift_pct | z_statistic | approx_p_value | verdict |
|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 50 | 51 | 34.00 | 41.18 | 7.18 | 21.11 | 0.7444 | 0.4567 | NOT_SIGNIFICANT_UNDERPOWERED_DEMO |

Secondary metric: ARPU.

| arpu_control | arpu_treatment | arpu_lift_absolute | arpu_lift_pct | t_statistic | df_welch | verdict |
|---:|---:|---:|---:|---:|---:|---|
| 0.7500 | 0.8273 | 0.0773 | 10.30 | 0.2894 | 98.0 | NOT_SIGNIFICANT_UNDERPOWERED_DEMO |

## 04. Confidence Intervals

| control_rate_pct | treatment_rate_pct | point_estimate_pp | ci90_lower_pp | ci90_upper_pp | ci95_lower_pp | ci95_upper_pp | ci99_lower_pp | ci99_upper_pp |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 34.00 | 41.18 | 7.18 | -8.63 | 22.99 | -11.66 | 26.01 | -17.58 | 31.93 |

Interpretation: the 95% CI crosses zero, so the demo result is not confirmatory.

Production-scale illustration from `queries/04_confidence_intervals.sql`, Part C, if the same point estimate repeated with 5,000 users per arm:

| projected_n_per_arm | projected_z_statistic | projected_95_ci |
|---:|---:|---|
| 5,000 | 7.41 | +5.28pp to +9.07pp |

This row is a projection, not a claim from the demo dataset.

## 05. Effect Size and Business Projection

| control_d7_pct | treatment_d7_pct | absolute_lift_pp | relative_lift_pct | cohens_h | effect_size_label |
|---:|---:|---:|---:|---:|---|
| 34.00 | 41.18 | 7.18 | 21.11 | 0.1483 | SMALL_EFFECT |

Revenue projection:

| arpu_control | arpu_treatment | arpu_lift_pct | projected_daily_lift_usd | projected_annual_lift_usd | readout |
|---:|---:|---:|---:|---:|---|
| 0.7500 | 0.8273 | 10.30 | 5,794 | 2,114,853 | BUSINESS_VALUE_HIGH_RUN_POWERED_ROLLOUT |

Interpretation: the projected value is meaningful, but the demo is underpowered. The right recommendation is to run the test to the required sample size.

## 06. Segment Breakdown

By platform:

| platform | n_control | n_treatment | d7_control_pct | d7_treatment_pct | lift_pp | lift_pct |
|---|---:|---:|---:|---:|---:|---:|
| Android | 20 | 20 | 30.00 | 35.00 | 5.00 | 16.67 |
| iOS | 30 | 31 | 36.67 | 45.16 | 8.49 | 23.17 |

By acquisition channel:

| channel | n_control | n_treatment | d7_control_pct | d7_treatment_pct | lift_pp | lift_pct |
|---|---:|---:|---:|---:|---:|---:|
| meta | 20 | 21 | 40.00 | 47.62 | 7.62 | 19.05 |
| google | 15 | 15 | 33.33 | 40.00 | 6.67 | 20.00 |
| organic | 15 | 15 | 26.67 | 33.33 | 6.67 | 25.00 |

Segment readout: all segments are directionally positive, but each segment is too small for confirmatory inference.

## Final Recommendation

Do not ship from this demo sample alone. The observed lift and projected business value are promising, but the experiment is underpowered. The professional recommendation is to run the experiment until it reaches at least 1,016 users per arm, keep SRM clean, monitor guardrails, and move to rollout review only if the powered result confirms a positive lift.
