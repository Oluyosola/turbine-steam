# Changelog

SPEC rule 3: every change made after `data/cases_locked.pl` was generated is listed here with its reason, and all experiments are rerun afterwards. Changes made during development on the dev set are recorded in `ENGINEERING_DICTIONARY.md` §8 (8.17–8.19 were found on the dev set) and in `docs/TEST_LOG.md`.

| Date | Change | Reason | Affects scores? | Rerun |
|---|---|---|---|---|
| 2026-12-04 | Locked set generated (300 cases, seed 91517, gen-1.0); SHA-256 stored in `VERSION` | Milestone M5 | — | — |
| 2026-12-04 | `src/explain.pl` imports `defaults` | The first `run_all` stopped with `explain:default_rule/2` unknown: the explanation printer had found `default_rule/2` through module `user` when run from `main.pl`, which `run_all` does not load. No rule, threshold, weight or reasoning predicate changed | No: explanation text only | Full `run_all` |

## Technical-validation phase (2026-12-14)

No diagnostic rule, threshold, evidence weight, inference behaviour or locked-set fact was changed in this phase. Behaviour fingerprints before and after are in `docs/validation/`. All historical results in `results/` (2026-12-04) are unchanged; new outputs are in `results/v2/`.

| Date | Change | Reason | Affects scores? | Rerun / evidence |
|---|---|---|---|---|
| 2026-12-14 | Baseline commit `d86cb48`: audit documents, `experiments/validation.pl`, snapshot `docs/validation/snapshot_before.txt` | Record the state before any change | No | — |
| 2026-12-14 | `tests/test_metrics.pl` (18 hand-calculated tests); `experiments/metrics.pl`: new `per_class_ext/2`, `summarise_ext/2`, `outcome_type/2`, `ambiguity_summary/2`; outcomes also carry `diagnoses-Ds` (commit `4adc9cc`) | Task 1–2: test the evaluation code; add per-class accuracy (eq. 36) and ambiguity-aware metrics | No: original predicates unchanged; no defect found | `docs/METRICS_AUDIT.md` |
| 2026-12-14 | `experiments/run_all.pl` restructured: output directory parameter, refusal of the historical directories and of non-empty directories without `overwrite(true)`, `historical` and `v2` modes, `reproduce_historical/1`, `compare_results/2`. `run_all/0` now writes to `results/v2/` | Prevent accidental overwriting of the 2026-12-04 results; produce the new metrics without redefining the old ones | No | `results/repro_20261214/` reproduces all 36 historical CSVs in every non-timing field; `results/v2/comparison_with_historical.csv` |
| 2026-12-14 | Validation artefacts moved from `results/v2/validation/` to `results/validation/` | Keep `results/v2/` for experiment outputs so the overwrite protection applies to it cleanly | No | — |
| 2026-12-14 | `experiments/multi_fault_analysis.pl` (read-only analysis); `results/v2/analysis/`; `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` | Task 5: root causes of the Test C failures | No | All 13 cases: subset-minimality with overlapping supporting causes. Found: F_D supporting T_in effect is in the warn band, contrary to dictionary 8.12 (decision pending; no data changed) |
| 2026-12-14 | `ENGINEERING_DICTIONARY.md` v0.4.1: eqs. 16–17 marked report-only (pre-processing outside the system); equation count corrected; new §5.11 | Task 4: documentation claimed the generator computes V_rms and a_rms from samples; it does not (approved: correct the documentation) | No | `docs/EQUATION_AUDIT.md` |
| 2026-12-14 | `experiments/interpolation_check.pl` → `results/v2/analysis/interpolation_holdout.csv` | Task 4: internal hold-out check of the steam-table interpolation (not an independent IAPWS-IF97 validation) | No | 74 comparisons; ≤ 0.1 % in h in the operating range |
| 2026-12-14 | `data/generator.pl`: optional noise model (`gen_variant/5`: `tolerance` or `spec_reference`), `generate_to/2` (refuses the data files), PlDoc mode fix; `experiments/noise_review.pl`; `results/v2/noise_review/`; `docs/NOISE_MODEL_REVIEW.md` | Task 3: compare the SPEC 5.2 noise model with the implemented tolerance model on development-set plants only | No: default path unchanged; dev and locked sets regenerate byte for byte | Decision on the noise model pending (recommendation: keep tolerance model, declare the deviation) |
