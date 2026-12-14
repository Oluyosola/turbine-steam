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
| 2026-12-14 | `data/cases_handmade.pl`: demonstration cases `hm_11`–`hm_16` (built by the new `data/handmade_builder.pl`); `tests/test_end_to_end.pl`: their expectations and a test that every class has a worked example | Task 6: worked examples for F_V, F_S, F_G, F_R, F_E, F_T (approved, option A). Not part of the evaluation sets | No: evaluation sets unchanged; historical mode of the runner keeps the original 12 handmade cases | 261 tests pass |
| 2026-12-14 | `USER_GUIDE.md` (one example per class), `README.md` (results layout, protected commands, test count, file lists), `VERSION` (editor, dictionary version), PlDoc headers for the internal helpers cited in the documents (comments only), `docs/gen_docs.pl` (more files; `PREDICATES.md` 188 predicates), handover and gap analysis updated, scratchpad warnings removed from the handover | Task 6: documentation and reproducibility | No | `experiments/check_doc_claims.pl`: 549 claims, 0 unresolved |
| 2026-12-14 | `experiments/check_doc_claims.pl` | Verify that every predicate, file and test named in the formal documents exists | No | Found and fixed `noise/4` → `noise/5` and `add_noise/4` → `add_noise/5` |
| 2026-12-14 | `docs/TECHNICAL_VALIDATION_REPORT.md`; `docs/validation/snapshot_after.txt`, `environment_after.txt`; `results/validation/behaviour_after.csv`; `results/v2/` rerun with `overwrite(true)` to add the demonstration-case traces | Close the phase: record the after state | No | Snapshot identical to the baseline (locked checksum, 368 historical files, behaviour on 420 cases × 7 configurations); `results/v2/` identical to the previous v2 in every non-timing field |

## Phase 1 closure (2026-12-14)

Approved decisions implemented as documentation only. No diagnostic rule, threshold, evidence weight, inference behaviour, generator code, data file or historical result was changed.

| Date | Change | Reason | Affects scores? | Rerun / evidence |
|---|---|---|---|---|
| 2026-12-14 | `ENGINEERING_DICTIONARY.md` v0.4.2: 8.17 extended (approved noise-model deviation: formulation, units, rationale, interpretation of σ as a synthetic perturbation); 8.12 corrected; new 8.20 (F_D generator discrepancy) and 8.21 (logical sufficiency vs diagnostic completeness) | Decisions 1, 2 and 4 | No | — |
| 2026-12-14 | New `docs/SPEC_DEVIATION_REGISTER.md` (18 entries); pointer added to `SPEC.md` | Decision 7: one register of all deviations from and interpretations of the SPEC | No | — |
| 2026-12-14 | `experiments/headline_table.pl` → `results/v2/headline_metrics.csv`, `.tex` (read from `results/v2/ablation.csv`, no rerun); `docs/METRICS_AUDIT.md` §7 | Decision 3: strict exact match primary, union credit secondary, for every configuration; per-class accuracy limitation | No | — |
| 2026-12-14 | `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §7; `docs/NOISE_MODEL_REVIEW.md` decision paragraph; README headline; `docs/executive_summary.md` (strict exact match primary; 300 words); handover, gap analysis and research traceability updated; `docs/TECHNICAL_VALIDATION_REPORT.md` §8 | Decisions 1–4 and 7 | No | — |
| 2026-12-14 | Removed the empty folder `docs/archive` | Decision 5, after confirming it was empty (including hidden entries), untracked, absent from history and not ignored | No | — |
| 2026-12-14 | `docs/validation/snapshot_phase1_closure.txt`, `environment_phase1_closure.txt`; `results/validation/behaviour_phase1_closure.csv` | Repeat the preservation checks | No | Identical to the baseline |
