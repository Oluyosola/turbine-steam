# Traceability

From each requirement (SPEC section or dictionary entry) to the code that implements it, the tests that check it, and the result that measures it.

| Requirement | Implementation | Tests | Evidence in results |
|---|---|---|---|
| SPEC 0.1 Prolog only | every file | — | `README.md` requirements |
| SPEC 0.2 No invented results | `experiments/run_all.pl` writes all of `results/` | — | `results/*` |
| SPEC 0.3 Locked set, checksum | `data/generator.pl` (refuses overwrite), `run_all.pl:check_locked/0`, `VERSION` | `generator:locked_distribution` | `run_all` log line "checksum OK" |
| SPEC 0.4 Failures recorded | `docs/TEST_LOG.md`, `docs/CHANGELOG.md` | — | — |
| SPEC 0.5, 4.2 Missing is not false | `symptoms.pl` (unknown), `engine.pl` coverage gate, `rules_deductive:exclusions_clear/4` | `symptoms:missing_*`, `engine:all_missing_insufficient`, `engine:coverage_gate`, `rules:negative_missing`, `abduction:unknown_does_not_refute` | `by_test.csv` row E; `hm_08` |
| SPEC 0.6 Green cuts | `% CUT` comments | `tests/test_cuts.pl` (every cut in `src/`, cut-free copies compared) | — |
| SPEC 0.7 Declarative knowledge | `signatures.pl`, `rules_deductive.pl`, `thresholds.pl`, `planner.pl` facts | `rules:clauses_match_mechanisms` | `docs/RULES.md` |
| SPEC 0.8 Documented predicates | PlDoc comments | — | `docs/PREDICATES.md` (generated) |
| SPEC 3.1 Universal knowledge | `ontology.pl`, `thresholds.pl`, `signatures.pl` | `thresholds:*` | — |
| SPEC 3.2 Case facts | `case_db.pl`, `data/schema.md` | `generator:dev_file_well_formed` | — |
| SPEC 3.3, dict 4.0 Four-valued symptoms, bands | `symptoms.pl`, `thresholds:band/7` | `thresholds:edges_*`, `symptoms:edges_t_b`, `symptoms:*` | — |
| Dict 4.8 Not evaluated | `symptoms:applicable/2`, `not_evaluated/3` | `symptoms:not_evaluated`, `symptoms:speed_offset_above_limit` | trace steps `not_evaluated` |
| Dict 4.9 Composite, order and flag symptoms | `symptoms.pl` | `symptoms:composite`, `order_*`, `flag_values`, `trip_not_effective`, `impossible_value` | — |
| SPEC 3.4, dict 6.1/6.3-1 Deductive rules | `rules_deductive.pl` | `rules:positive`, `rules:negative_*`, exclusion tests | `ablation.csv` C1 |
| SPEC 3.5 Defaults and exceptions, safety rule | `defaults.pl`, `symptoms:discounted/4` | `defaults:*`, `defaults:safety_rule` | `engine:defaults_ablation`; `ablation.csv` C3 vs C4 |
| Dict 4.4 Trip test | `thresholds` trip_test row, `symptoms:trip_test_outcome/2` | `defaults:trip_test_*` | `hm_04` |
| SPEC 4.1 diagnose/3 contract, determinism | `engine.pl` | `engine:deterministic`, `engine:*` | — |
| SPEC 4.3.2 Abduction | `abduction.pl` | `abduction:*` incl. the four crossing pairs | `ablation.csv` C2 |
| SPEC 4.3.3 Consistency, hitting sets | `consistency.pl` | `consistency:*` | `ablation.csv` C3 |
| SPEC 4.4 Instrumentation first | `defaults:suspect_sensor/4`, `symptoms:discount/7` | `defaults:d5_*` | `by_test.csv` rows G, H |
| SPEC 4.5 Conflict resolution, ties | `engine:rank/6`, `conclude/9` | `engine:tie_flagged`, `engine:safety_first`, `engine:single_fault_mode_tied_top` | — |
| SPEC 4.6 Evidence (not probability) | `evidence.pl` | `evidence:*`, `evidence:evidence_never_creates` | `ablation.csv` C4 vs C5 |
| SPEC 4.7 SLD traces | `trace_sld.pl` | `cuts:solve_traced` (traced = direct solutions) | `results/traces/sld_*.txt` |
| SPEC 5 Dataset | `data/generator.pl` | `generator:*` | `data/cases_*.pl` |
| SPEC 6 Explanations, completeness | `explain.pl` | `explain:*` | ER in `ablation.csv`, `by_test.csv` row I |
| SPEC 7 Planner, validity | `planner.pl` | `planner:*` incl. broken plans | PV and action match in `by_test.csv` row J |
| SPEC 8 Evaluation | `experiments/*.pl` | — | `results/` |
| SPEC 9 Tests | `tests/` | 241 tests, 548 sub-tests | `docs/TEST_LOG.md` |
| SPEC 10 M1–M7 | all of the above | — | this file |
| SPEC 11 Example queries | `src/main.pl` | `end_to_end:*` | `USER_GUIDE.md` |
