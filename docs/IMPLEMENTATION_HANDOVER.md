# Implementation handover: explainable Prolog expert system for steam-turbine fault diagnosis

Audit date 2026-12-14. Repository `turbine_es`, commit `8cce2d3` (working tree clean apart from an empty, untracked docs/archive (since removed) folder). Controlling specification: *MSc KRR Mini-Project 15 Framework* (13 pages, "the framework"; section numbers below such as §2.4 or RQ5 refer to it). The project's own contracts are `SPEC.md` (v0.4) and `ENGINEERING_DICTIONARY.md` (v0.4, "the dictionary").

**How this audit was done.** Every claim below was checked against the code, the tests or the generated outputs on the audit date: source read, test suite run (`241 tests, 548 sub-tests, all passed`), dataset counted with Prolog queries, result files read, documented commands executed. Where the documentation and the code disagree, this document follows the code and lists the disagreement in §11. Numbers in §8 are copied from `results/`, produced by `experiments/run_all.pl` on 2026-12-04; no number was produced or changed during this audit.

**All data are synthetic.** No case, threshold or result in this repository comes from a real plant.

> **Phase 1 closure (2026-12-14):** approved decisions on the noise model, the F_D generator discrepancy, the headline metrics and the multi-fault limitation are recorded in `docs/SPEC_DEVIATION_REGISTER.md` and `docs/TECHNICAL_VALIDATION_REPORT.md` §8. The primary case-level accuracy is now strict exact match (C5 0.923); figures below that say "exact match" are the historical union-credit values.
>
> **Update after the technical-validation phase (2026-12-14; commits listed in `docs/TECHNICAL_VALIDATION_REPORT.md` §3).** This handover records the state at commit `8cce2d3`. Rows that the validation phase changed are corrected below and marked *(updated)*. The phase added: hand-calculated tests of the evaluation metrics, per-class accuracy and ambiguity-aware metrics (`docs/METRICS_AUDIT.md`); a protected experiment runner and the current results in `results/v2/` (historical results unchanged); the multiple-fault failure analysis, equation audit and noise-model review; six demonstration cases `hm_11`–`hm_16`; and a documentation-claims check (`experiments/check_doc_claims.pl`). No diagnostic rule, threshold, weight, inference behaviour or locked-set fact changed.

Companion documents: `docs/IMPLEMENTATION_GAP_ANALYSIS.md` (outstanding work) and `docs/RESEARCH_TRACEABILITY.md` (RQ1–RQ12 and objectives 1–22).

---

## 1. Summary for the report writer

| Area | State on 2026-12-14 |
|---|---|
| Software (framework §3, §5) | Complete and tested. Strictly Prolog (SWI-Prolog 10.1.5); no other language anywhere in the repository |
| Reasoning modes (§3.5) | Deductive, abductive and consistency-based all implemented, tested and ablated |
| Defaults/exceptions, evidence, explanations, planner | Implemented and tested |
| Dataset (§4.1–4.3) | 12 handmade, 108 development and 300 locked synthetic cases; locked set checksummed |
| Experiments (§4.4–4.5) | Tests A–J, 7 ablation configurations, 60-point sensitivity grid, timing: all run |
| Research report (§6.1 item 1) | **Not written.** Only `docs/executive_summary.md` exists |
| Literature (§1.9) | **23 verified references** (`docs/literature/`); the framework asks for 70–90, ≥60 % recent |
| Figures (§6.3) | **None produced** |
| Engineering validation | Thresholds: 2 of 28 rows from standards, 26 engineering assumptions, 0 yet backed by literature |

---

## 2. Implementation status by framework requirement

Status key: **IT** implemented and tested · **IU** implemented but inadequately tested · **P** partially implemented · **N** not implemented. "Report task" marks items the framework expects in the written report rather than in software.

| Framework § | Requirement | Status | Evidence |
|---|---|---|---|
| 1.5 | Literature-derived research-gap table | N (report task) | No file. Needs the literature review |
| 1.9 | 70–90 sources, EndNote, APA 7 | P | `docs/literature/shortlist.ris` (23 records, DOIs checked 2026-12-04), `shortlist.md`. Not APA-formatted; mostly classic (pre-2010) sources |
| 2.2 | Fault universe F_V…F_N (13 classes) | IT | `src/ontology.pl` `fault_class/3`; `tests/test_thresholds.pl:thirteen_classes`; every abnormal class has ≥1 rule with positive and negative tests (`tests/test_rules.pl`) |
| 2.3 | Observation vector; measured vs calculated vs reference vs inferred | IT | `ontology.pl` `variable/5` (25 variables, kind `m` or `c`); references `thresholds.pl` `ref/2`, `indicators.pl` `reference_at/3`; inferred states = symptom statuses (`symptoms.pl`). See §4 for differences from the framework's example vector |
| 2.4 | ≥25 meaningful equations | IT for the computed ones | *(updated)* 55 numbered, 43 implemented, 46 mathematically distinct, 32 meaningful applications (`docs/EQUATION_AUDIT.md`); indicator tests to 1e-6 and the design-point check (`tests/test_indicators.pl`) |
| 2.4.5 | Evidence quantities declared heuristic, not probability | IT | `src/evidence.pl` module comment; `tests/test_evidence.pl:evidence_never_creates`; explanation text says "not a probability" |
| 2.4.6 | Bayesian expressions only if probabilities are estimated | N (deliberate) | Eqs. 32–33 not implemented; dictionary §5.6 marks them report-only. This satisfies the framework's condition |
| 2.4.7 | Formal abductive / consistency definitions, minimality | IT | Dictionary §5.7, §6.3; `src/abduction.pl`, `src/consistency.pl`; `tests/test_abduction.pl`, `tests/test_consistency.pl` |
| 2.4.8 | Accuracy, precision, recall, F1, coverage, T_mean, ER, PV; macro/micro | IT *(updated)* | `experiments/metrics.pl`; 18 hand-calculated tests (`tests/test_metrics.pl`); per-class accuracy (eq. 36) and ambiguity-aware metrics added (`docs/METRICS_AUDIT.md`). "Accuracy" in the historical tables is union-credit exact match (eq. 54) |
| 2.5 | Concept→predicate mapping; universal rules vs case facts; negated/exceptional conditions | IT | `ontology.pl`, `signatures.pl` (universal); `case_db.pl`, `data/schema.md` (case facts); `excludes/2`, `default_exception/3` (negated/exceptional) |
| 2.6 | Unification, SLD, deduction, abduction, consistency, defaults, conflict handling; ≥2 worked traces | IT | `src/trace_sld.pl`; `results/traces/sld_hm_05.txt`, `sld_hm_07.txt`; `tests/test_cuts.pl:solve_traced` (traced = direct solutions) |
| 3.1 | Functional/non-functional requirements, user roles, constraints | P (report task) | `SPEC.md` is a build contract; there is no FR/NFR list or user-role definition |
| 3.2 | Layered architecture | IT (software) / N (figure) | Modules match the layers (§3 below); no diagram |
| 3.3 | Knowledge-acquisition table: source → proposition → predicate → rule → validation status → location | P | `docs/KNOWLEDGE_ACQUISITION.md` (by source type, not per proposition); dictionary status codes; no per-proposition table |
| 3.4 | Strict Prolog; predicate catalogue; source traceability; recursion, backtracking, unification, cuts, NAF, meta-predicates explained | IT (software) / P (explanation) | `docs/PREDICATES.md` (135 PlDoc-documented predicates, generated); every cut marked and tested; the explanation of these Prolog features is not yet written up |
| 3.5 | ≥3 reasoning modes; conflict resolution; cut does not suppress alternatives | IT | `src/engine.pl` `run_modes/7`, `rank/6`, `conclude/9`; `tests/test_engine.pl`; `tests/test_cuts.pl` |
| 3.6 | Evidence origin, normalisation, calibration, limits; hard vs soft; missing ≠ absent | P | Origin and normalisation: dictionary 8.7, 8.18. **No calibration** (scores are heuristic by design). Hard/soft separation and missing-data handling tested |
| 3.7 | Per fault: actions, prerequisites, priority, safety constraints, verification; disclaimer | IT (software) | `src/planner.pl`; `tests/test_planner.pl` (valid plan per class, 7 broken-plan tests). Actions are generic and **not reviewed by a turbine engineer** |
| 3.8 | Trace with observations, indicators, rules, hypotheses/consistency, evidence, action; human and machine readable | IT | `src/engine.pl` `build_trace/2`, `src/explain.pl`; `results/traces/*.pl` (machine), `explain_hm_*.txt` (human) |
| 4.1 | Dataset fields incl. reference values, evidence source, missingness/noise, expected diagnosis and action | IT with one gap | `data/schema.md`. Reference values are computed from formulas (`reference_at/3`), not stored per case |
| 4.2 | Tests A–J | IT | `results/by_test.csv`. Tests I and J are measured as ER, PV and action match over all cases |
| 4.3 | Development / locked separation; counts, balance, regimes, missingness, perturbation, seeds | IT | Seeds in `VERSION`; locked SHA-256 checked by `run_all`; distribution in §7 |
| 4.4 | Confusion matrices; per-fault and macro metrics; false alarms; time; ER; PV | IT | `results/confusion_c*.csv`, `metrics_c*.csv`, `false_alarms.csv`, `timing.csv` |
| 4.5 | ≥2 configurations; vary thresholds/weights; coverage, FP, FN, time | IT | `results/ablation.csv` (C1–C7), `results/sensitivity.csv` (60 settings) |
| 4.6 | RQ traceability | P | Produced in this audit: `docs/RESEARCH_TRACEABILITY.md`. Conclusions per RQ still to be written in the report |
| 5.1 | OS, Prolog version, editor/IDE, dependencies, directory structure, execution | IT *(updated)* | `VERSION` (editor recorded), `README.md` |
| 5.2 | Development sequence; requirements→predicates→tests matrix | P | `docs/TRACEABILITY.md` maps SPEC (not framework) requirements; `TEST_LOG.md`, `CHANGELOG.md`, dictionary §8 record changes; no written narrative of the sequence |
| 5.3 | Unit, rule, inference, explanation, end-to-end tests; failed tests reported | IT | *(updated)* 14 test files, 261 tests (+608 sub-tests); `docs/TEST_LOG.md` (14 recorded failures and fixes) |
| 5.4 | README, install, commands, expected outputs, schema, protocol, version | IT | `README.md`, `USER_GUIDE.md`, `data/schema.md`, `VERSION`; commands verified (§10) |
| 5.5 | User guide with ≥5 example queries | IT | `USER_GUIDE.md` (10 queries) |
| 6.1 | Ten deliverables | P | Items 2–9 exist; item 1 (report) not written; item 8 figures missing; item 10 partial |
| 6.2 | Sixteen required tables | P | See gap analysis G-T |
| 6.3 | Ten required figures | N | None |
| App. A | Predicate reference with signatures, modes, examples, locations | P | *(updated)* `docs/PREDICATES.md`: 188 documented predicates, including the internal helpers cited in the documentation; remaining internal helpers undocumented |
| App. B | Queries for normal, **each fault class**, multi, incomplete, conflicting, explanation, maintenance | IT *(updated)* | `USER_GUIDE.md` has one worked example per class (demonstration cases `hm_11`–`hm_16` added for F_V, F_S, F_G, F_R, F_E, F_T; `tests/test_end_to_end.pl:every_class_has_a_worked_example`) |
| App. C | Variable and threshold dictionary | IT | Dictionary §3–4, `thresholds.pl` |
| App. F | Locked set or generator; expected and observed outputs | P | Both present; observed outputs in `results/traces/lk_*.pl`; expected *status* is not stored per case (only labels and actions) |
| App. G | Dataset documentation | IT | `data/schema.md`, dictionary §7, 8.12–8.17, `data/generator.pl` |
| App. H | Objectives/requirements → predicates → tests → evidence | P | `docs/TRACEABILITY.md` (SPEC) + `docs/RESEARCH_TRACEABILITY.md` (framework, this audit) |
| App. I | Full supplementary results | IT | `results/` |
| App. J | Complete source | IT | `src/`, `data/`, `experiments/`, `tests/` |

---

## 3. System architecture (as implemented)

### 3.1 Layers and modules

The framework's layered architecture (§3.2) maps onto the modules as follows (`src/` unless stated):

| Framework layer | Modules | Responsibility |
|---|---|---|
| Sensor/case observations | `case_db.pl`; data files in `data/` | Case store: `case/3`, `obs/3`, `flag/3`, `label/2`, `expected_actions/2`, `meta/3`, `provenance/2`. `load_cases/1` rejects any other term |
| Pre-processing and diagnostic indicators | `steam_props.pl`, `numeric.pl`, `indicators.pl` | Steam-table lookup and interpolation; `indicator/3` evaluates eqs. 1–7, 13–15, 18–22, 26, 44–50 |
| Engineering + KRR knowledge base | `ontology.pl`, `thresholds.pl`, `signatures.pl`, `symptoms.pl`, `defaults.pl`, `rules_deductive.pl`, `planner.pl` (action facts) | Components, regimes, variables, fault classes; limit bands; mechanism/causal/exclusion tables; symptom definitions; defaults and exceptions; Horn rules; maintenance actions |
| Prolog inference engine (SLD / abduction / consistency) | `rules_deductive.pl`, `abduction.pl`, `consistency.pl`, `evidence.pl`, `engine.pl` | The three modes, rejection, evidence ranking, conclusion |
| Explanation facility | `explain.pl`, `trace_sld.pl` | Plain-English explanation from the trace; completeness check; SLD meta-interpreter |
| Corrective maintenance planner | `planner.pl` | Plan items, priorities, prerequisites, safety constraints, verification, validity check |
| Diagnosis, confidence, trace and recommendation | `engine.pl` `diagnose/3` result term; `main.pl` CLI | `result(Case, Status, Diagnoses, Ranked, Trace, Plan)` |
| (Outside the run-time system) | `data/generator.pl`, `experiments/*.pl`, `tests/*.pl`, `docs/gen_docs.pl` | Case generation, evaluation, tests, generated documentation |

### 3.2 Data flow for one case

1. **Observations enter** as facts in a case file loaded by `load_cases/1` (`case_db.pl`), or asserted directly. A variable without an `obs/3` fact is missing; a flag without `flag/3` is unknown. No sentinel values exist.
2. **Indicators**: `indicator(+Case, ?Name, -Value)` computes each equation only if every input is observed (`indicator_inputs/2`); otherwise it fails and the symptom becomes `unknown` (`missing_inputs/3`).
3. **Sensor checks first** (SPEC 4.4): `defaults:suspect_sensor/4` flags frozen channels, physically impossible values, an oil drain colder than the supply, redundant-probe disagreement (eq. 50) and the power residual (eq. 47).
4. **Symptoms**: `symptoms:symptom_detail/5` maps each indicator or variable to a band status with `thresholds:band/7`; applies regime applicability (`applicable/2`, `not_evaluated/3`); discounts suspect inputs (`discount/7`, default d5); applies the regime exceptions d2 and d3 (`defaults:apply_exceptions/6`). Statuses: `present(warn|severe)`, `borderline`, `absent`, `unknown`, `transient`, `expected`. `symptom_table/3` computes all 28 once per case.
5. **Candidate faults**: deductive rules (`rules_deductive:fault_rule/5`), abductive explanations (`abduction:abduce/3`) and consistency-based diagnoses (`consistency:consistent_diagnoses/3`) are unioned (`engine:candidates/5`).
6. **Rejection**: when the consistency mode is on, `consistency:reject/4` removes candidates that leave a present symptom unexplained, contain a refuted fault, or fail set-level exclusion.
7. **Ranking and conclusion**: `engine:rank/6` orders by safety severity (primary severe symptom of F_O, F_D or F_L first), size, then relative confidence (eq. 31); ties form the top group. `engine:conclude/9` sets the status: `diagnosed`, `normal` (nothing present and coverage κ ≥ 0.80), `insufficient_evidence` or `inconsistent_observations`.
8. **Plan**: `planner:make_plan/5` builds `plan_item/6` terms for the predicted faults.
9. **Trace and explanation**: `engine:build_trace/2` assembles `step/2` terms; `explain:print_explanation/2` prints them as numbered English.

### 3.3 Main predicates

| Predicate | File | Purpose |
|---|---|---|
| `diagnose/3` | `engine.pl` | Top-level contract: `diagnose(+Case, config(Modes, Options), -Result)`, deterministic |
| `predicted_faults/2`, `full_config/1`, `default_options/1` | `engine.pl` | Committed fault set; full-system configuration; option defaults |
| `fault_rule/4,5`, `exclusions_clear/4`, `present/4` | `rules_deductive.pl` | 24 Horn rules (one per mechanism group); positive exclusion test |
| `mechanism/3`, `role/3`, `causes/2`, `excludes/2`, `weight/3`, `safety_class/1` | `signatures.pl` | Dictionary §6 tables |
| `symptom/3,4`, `symptom_detail/5`, `symptom_table/3`, `not_evaluated/3`, `applicable/2`, `effective_coverage/5`, `trip_test_outcome/2` | `symptoms.pl` | Qualitative layer |
| `default_rule/2`, `normally/2`, `default_exception/3`, `governs/3`, `apply_exceptions/6`, `suspect_sensor/3,4`, `suspects/4` | `defaults.pl` | Defaults d1, d2, d3, d5 and sensor trust |
| `abduce/3`, `refuted/2`, `set_excluded/3`, `covers/2`, `minimal_sets/2`, `subsets_of_size/3` | `abduction.pl` | Parsimonious covering |
| `expected/4`, `conflicts/2`, `minimal_hitting_sets/3`, `consistent_diagnoses/3`, `reject/4` | `consistency.pl` | Reiter-style diagnosis |
| `symptom_evidence/4`, `weight/4`, `evidence/4,5`, `confidence/4,5` | `evidence.pl` | Eqs. 30, 31, 51 (as defined in dictionary 8.7) |
| `action/4`, `prerequisites/2`, `safety_constraint/2`, `make_plan/5`, `required_priority/3`, `plan_check/4`, `plan_valid/2`, `actions_for/2` | `planner.pl` | Maintenance planning and validation |
| `explanation_complete/1`, `print_explanation/1,2`, `print_plan/2`, `write_trace_term/2` | `explain.pl` | Explanation facility |
| `solve_traced/3`, `print_trace/1,2` | `trace_sld.pl` | SLD meta-interpreter |
| `indicator/3`, `indicator_inputs/2`, `indicator_eq/2`, `reference_at/3`, `cv_rel/2`, `coverage/3` | `indicators.pl` | Equations |
| `limit/8`, `band/7`, `classify/4,5`, `physical_range/3`, `core_variable/1`, `ref/2`, `valve_cv/2` | `thresholds.pl` | Thresholds and reference values |
| `diagnose/1`, `explain/1`, `plan/1`, `run_case/1`, `load_all_cases/0` | `main.pl` | User interface |

The full catalogue with argument descriptions is `docs/PREDICATES.md` (generated by `docs/gen_docs.pl` from the PlDoc comments).

### 3.4 Multiple and conflicting faults

- **Multiple faults**: the deductive mode can only propose single faults. The abductive mode searches fault sets of size 1–3 (`max_faults`, default 3) that cover every present symptom and are subset-minimal. Set-level exclusion (dictionary §6.3 rule 3) lets a pair such as {F_B, F_L} survive when F_L causes the symptom that excludes F_B. Consistency rejects singletons that leave a symptom unexplained. Example: `hm_07` → deductive `[[fc_condenser],[fl_lubrication]]`; full system `[[fc_condenser, fl_lubrication]]` (`tests/test_end_to_end.pl:multi_fault_modes`).
- **Conflicting observations**: implausible sensor relations make the channel suspect and raise F_I through four sensor-check symptoms that are always evaluated on raw values. If symptoms are present but every candidate is rejected, the status is `inconsistent_observations`.
- **Ties**: all tied top candidates are kept and the conclusion is flagged `ambiguous(true)`; nothing is chosen silently.

### 3.5 User interaction

`swipl src/main.pl` loads everything and every case file present. Queries: `run_case/1`, `diagnose/1`, `explain/1`, `plan/1`, `diagnose/3` with explicit modes and options, `solve_traced/3` + `print_trace/1`. Cases are entered as facts (`USER_GUIDE.md`). There is no graphical interface and no interactive question-asking: the system reasons over a complete snapshot.

---

## 4. Engineering and mathematical foundation

Numbering: framework eqs. 1–43, project additions 44–55 (dictionary §5). Status: **Computed** = evaluated by the code and used in diagnosis, sensor checking or evaluation; **Computed, display only** = evaluated and shown in the explanation trace, but no symptom or rule uses it; **Not implemented** = report-only.

### 4.1 Implemented equations

| # | Expression | Meaning | Variables (units) | Where | Role |
|---|---|---|---|---|---|
| 1 | Π_s = P_in / (P_ex/100) | Pressure ratio | P_in bar(a), P_ex kPa(a) | `indicator(C, pressure_ratio, V)` | Display only |
| 2 | Ẇ_t = ṁ_s Δh_a / 1000 | Internal power, MW | ṁ_s kg/s, Δh kJ/kg | `internal_power` | Input to eq. 47 |
| 3 | η_t = (h_in − h_ex,a)/(h_in − h_ex,s) | Isentropic efficiency | — | used **inversely**: Δh_a = η_t (h_in − h_ex,s) in `enthalpy_drop`; η_t is an observed input | Input to eq. 2 |
| 4, 6 | τ = P_sh·10⁶ / ω | Shaft torque | P_sh MW, ω rad/s, τ N m | `torque` | Display only |
| 5 | ω = 2πN_r/60 | Angular speed | N_r rpm | `omega` | Used by eq. 6 only |
| 7 | Δh_t = h_in − h_ex | Enthalpy drop | kJ/kg | `enthalpy_drop`, `isentropic_drop` | Input to eq. 2 |
| 13 | Q_v = C_v,rel(φ_v) √(ΔP_v/2.5) | Normalised valve flow (liquid-sizing **proxy**, dictionary 4.6) | ΔP_v bar | `expected_valve_flow`, `cv_rel/2`, `valve_cv/2` | Input to eq. 15 |
| 14 | φ_v = x_v/100 | Valve fraction | x_v % | `valve_fraction` | Input to eq. 13 |
| 15 | r_Q = (Q_v − λ)/λ | Valve flow residual | — | `valve_flow_residual` | Symptom `valve_flow_residual_high` (F_V) |
| 18 | e_N = (N_r − N_ref)/N_ref | Speed error | N_ref = 3000 rpm | `speed_error` | Symptom `speed_offset` (F_G) |
| 19 | e_b = (T_b − T_b,ref)/T_b,ref | Bearing temperature deviation | °C | `bearing_temp_dev` | Display only (the symptom uses the T_b band) |
| 20 | e_o = (P_o − P_o,ref)/P_o,ref | Oil pressure deviation | bar(g) | `oil_pressure_dev` | Display only |
| 21 | K_v = V_rms/V_ref | Vibration ratio | mm/s | `vibration_ratio` | Display only |
| 22 | ΔT_l = T_l,out − T_l,in | Oil temperature rise | K | `oil_temp_rise` | Symptom `oil_temp_rise_high` (F_L) |
| 26 | P_l,dev = abs(P_o − P_o,ref)/P_o,ref | Absolute oil pressure deviation | — | `oil_pressure_abs_dev` | Display only |
| 27 | r_x = (x − x_ref)/x_ref | Relative deviation | — | `rel_dev/3` | Used by eqs. 18–20 |
| 28 | z_x = (x − μ)/σ | z-score | — | `zscore/4` | **Implemented and unit-tested, never called by the reasoning** |
| 29 | d_x = abs(x − x_ref)/max(abs(x_ref), ε) | Normalised deviation | — | `abs_dev/3` | Used by eq. 26 |
| 30 | E(H) = Σ_s max_{f∈H} w(f,s)·e_s | Evidence of a fault set | — | `evidence:evidence/4,5` | Ranking. Set-based variant of the framework's per-fault sum (dictionary 8.7, 8.18) |
| 31 | C(H) = E(H)/(Σ E + ε) | Relative confidence (heuristic) | — | `evidence:confidence/4,5` | Ranking and display |
| 34 | KB ∪ H ⊨ Obs⁺ | Abductive explanation | — | `abduction:abduce/3` | Candidate generation |
| 35 | KB ∪ Obs ∪ Diag ⊭ ⊥ | Consistency | — | `consistency:consistent_diagnoses/3`, `reject/4` | Candidate generation and rejection |
| 37–39 | Precision, recall, F1 | Per class | — | `metrics:per_class/2` | Evaluation |
| 40 | Coverage = N_answered/N | — | — | `metrics:summarise/2` | Evaluation |
| 41 | T_mean | Mean CPU time | ms | `summarise/2` (`mean_ms`); medians of 50 runs in `run_all.pl:time_case/4` | Evaluation |
| 42, 43 | ER, PV | Explanation rate, plan validity | — | `summarise/2` with `explain:explanation_complete/1`, `planner:plan_check/4` | Evaluation |
| 44 | λ = ṁ_s/24 | Load fraction | kg/s | `load_fraction`; references in `reference_at/3` | Scales references; eq. 15 |
| 45 | h_ex,s = h_f + x_s h_fg, x_s = (s_in − s_f)/s_fg | Isentropic exhaust enthalpy | kJ/kg | `steam_props:isentropic_exhaust_enthalpy/4`, indicator `h_ex_s` | Input to eq. 7 |
| 46 | ΔT_sh = T_in − T_sat(P_in) | Superheat margin | K | `superheat` | Symptom `low_superheat` (F_T) |
| 47 | r_Pw = (P_sh − η_m Ẇ_t)/(η_m Ẇ_t) | Power residual (analytical redundancy) | η_m = 0.97 | `power_residual` | Symptom `power_residual_high` (F_I) and sensor check |
| 48 | r_P1 = (P_1/ṁ_s)/(P_1/ṁ_s)_clean − 1 | First-stage pressure residual | bar s/kg | `stage_pressure_residual` | Symptoms `stage_pressure_residual_high/low` (F_E) |
| 49 | Δη_t = η_clean − η_t | Efficiency drop | — | `efficiency_drop` | Symptom `efficiency_drop` (F_E) |
| 50 | δ_V = abs(V_rms − V_rms,2)/max(V_rms, ε) | Redundant-probe disagreement | mm/s | `vib_disagreement` | Symptom `sensor_disagreement` (F_I) and sensor check |
| 51 | e_i = min(1, d_x/d_x,alarm) | Normalised evidence | — | Generic helper `evidence_norm/3` **is not used**; `evidence.pl` `e_i/6` implements the dictionary 8.7 definition (distance past the normal edge over distance to warn) | Ranking |
| 52 | Hamming loss | Multi-label error | — | `summarise/2` | Evaluation |
| 53 | Macro-/micro-F1 | Aggregation | — | `summarise/2` (macro over classes occurring in the subset) | Evaluation |
| 54 | Exact-match accuracy | — | — | `summarise/2` | Evaluation (reported as "accuracy") |
| 55 | κ = observed and trusted core variables / 23 | Observation coverage | — | `symptoms:effective_coverage/5` (`indicators:coverage/3` without sensor discount) | Gate for concluding F_N |

The steam properties are linear interpolation in small IAPWS-IF97 tables typed into `steam_props.pl` (saturation 5–50 kPa; T_sat 4–8 MPa; superheated 5, 6, 7 MPa at 300–600 °C). Outside these ranges a lookup fails and the dependent symptoms are `unknown`. Design-point check (dictionary §5.10) passes: h_in 3375.02 kJ/kg, x_s 0.8155, Δh_s 1241.5 kJ/kg, Ẇ_t 25.03 MW, power residual 0 (`tests/test_indicators.pl:design_point`).

Generator-only relations (dictionary §7): ṁ_s = 24λ, P_1 = 1.75 ṁ_s (1 + r_P1), ΔP_v,ref = max(1.5, 2.5 + 55(1 − λ)), x_v,ref by inverse interpolation of the valve table, T_ex = T_sat(P_ex) + U(0, 2) K, T_l,out = T_l,in + ΔT_l, e_g = 100(N_r − 3000)/3000, Box–Muller noise. These are used to build cases, not to reason.

Count *(updated)*: see `docs/EQUATION_AUDIT.md`: 55 numbered, 43 implemented (eq. 36 added in the validation phase), 46 mathematically distinct formulations, 32 engineering and computationally meaningful applications. Eq. 28 is implemented but never called; eqs. 1, 4, 5, 6, 19, 20, 21, 26 and 29 are display-only. The earlier figure of 33 counted the general form eq. 27 separately.

### 4.2 Not implemented (proposed or report-only)

| # | Expression | Status |
|---|---|---|
| 8 | Q̇ = ṁ c_p (T_out − T_in) | Not implemented; general form of eq. 23 |
| 9, 10, 11 | ṁ = ρAv, Re, Ma | Not implemented; report-only (dictionary §5.2) |
| 12 | ΔP_v = P_u − P_d | Not computed: ΔP_v is a measured input (`dp_v`) |
| 16, 17 | V_rms, a_rms from samples | Not implemented: pre-processing outside the system; V_rms and a_rms are observed inputs. *(updated)* The dictionary previously claimed the generator computes them from samples; corrected in dictionary v0.4.1 (approved) |
| 23, 24, 25 | Oil heat flow, cooler effectiveness, thermal resistance | Not implemented; report-only |
| 32, 33 | Bayes' rule, chain rule | Not implemented by design: no calibrated probabilities |
| 36 | Per-class accuracy (TP + TN)/N | *(updated)* Implemented in the validation phase: `metrics:per_class_ext/2`, output in `results/v2/metrics_c*.csv` |

---

## 5. Knowledge representation and reasoning

### 5.1 Facts and rules

- **Universal facts**: `fault_class/3` (13), `part_of/2` (13 components), `regime/1` (5), `variable/5` (25), `limit/8` (28 band rows), `physical_range/3` (25), `ref/2` (18 references), `valve_cv/2` (6 rows), `mechanism/3` (24), `role/3` (57 cause links: 25 primary, 32 supporting), `excludes/2` (6), `action/4` (24), `prerequisites/2` (24), `safety_constraint/2` (9).
- **Case-specific facts**: `case/3`, `obs/3`, `flag/3`, `label/2`, `expected_actions/2`, `meta/3`, `provenance/2` (`data/schema.md`).
- **Rules**: indicator definitions (`indicator/3`), symptom definitions (`symptom_detail_/5` and helpers), defaults (`default_exception/3`), Horn diagnostic rules (`fault_rule/5`), causal predicates (`causes/2`, `refuted/2`), planning rules (`required_priority/3`, `plan_violation/5`).

### 5.2 Horn clauses and first-order reading

Each diagnostic rule is a definite clause. Example (`src/rules_deductive.pl`):

```prolog
fault_rule(m_fl_cooling, fl_lubrication, C, Opts, Support) :-
    present(C, oil_temp_high, Opts, S1),
    exclusions_clear(fl_lubrication, C, Opts, U),
    append([S1], U, Support).
```

First-order reading: ∀C (OilTempHigh(C) ∧ ExclusionsClear(FL, C) → Fault(FL, C)). `exclusions_clear/4` retrieves each exclusion symptom's status and tests it positively; it applies `\+` only to a fully computed list (`\+ memberchk(_-present(_), Pairs)`), never to a possibly unknown symptom. The FOL formalisation is in prose and set notation in dictionary §5.7 and §6.3; **it is not yet written out as formulas** for the report.

### 5.3 Unification and SLD resolution

`trace_sld:solve_traced/3` is a meta-interpreter over `rules_deductive`, `symptoms`, `indicators`, `case_db` and `signatures`. Each step records the selected goal (before unification), the clause used (renamed apart), the unifier restricted to the goal's arguments and the resolvent. `findall/3`, `forall/2`, arithmetic and library predicates are executed directly and recorded as `builtin`; beyond the depth limit, goals are recorded as `depth_limit`. `tests/test_cuts.pl:solve_traced` checks that traced and direct execution give the same solutions for three goal families on four cases. Worked traces: `results/traces/sld_hm_05.txt` (depth 12; F_L from low oil pressure) and `sld_hm_07.txt` (two derivations, F_C and F_L). Because helper predicates are called as builtins below depth 12, the traces show the rule-level derivation in detail and the symptom computation in summary.

### 5.4 Deductive diagnosis

One clause per mechanism group (24 clauses, `docs/RULES.md`). A rule fires iff all group symptoms are `present` and no exclusion symptom is `present`; `unknown`, `borderline`, `transient` or `expected` exclusions are reported as `unverified_exclusion(S)`. Example: `hm_05` (T_b 112 °C, P_o 0.85 bar(g)) — `m_fb_thermal` is blocked by `oil_pressure_low`; `m_fl_pressure` fires. Tests: one positive and two negative tests per rule (design point, inputs missing), six exclusion tests and three unverified-exclusion tests (`tests/test_rules.pl`).

### 5.5 Abductive diagnosis

`abduce/3`: candidate faults are those causing ≥1 present symptom and not refuted (every mechanism group has an `absent` member). Sets of size 1..3 are searched in order of size; a set is kept iff it covers every present symptom, passes set exclusion and contains no previously accepted set. Example: `hm_10` (hot bearing, oil measurements missing) → `[[fb_bearing],[fl_lubrication]]`, because missing data cannot refute F_L. Tests include the four exclusion-crossing pairs {F_B,F_L}, {F_V,F_G}, {F_V,F_E}, {F_T,F_D} (`tests/test_abduction.pl`). In single-fault mode the search returns unrefuted singletons that cause any present symptom (dictionary 8.9).

### 5.6 Consistency-based diagnosis

Weak "ok" model: `expected(Component, ok, Symptom, absent)` for every symptom the component's fault can cause. Each present symptom gives a conflict (the components that could cause it); `conflicts/2` keeps the minimal ones. `minimal_hitting_sets/3` is a bounded recursive HS search (tested on the 3-conflict example [[a,b],[b,c],[c,d]] → [[a,c],[b,c],[b,d]]). `consistent_diagnoses/3` enumerates component sets of size ≤ 3 that hit every conflict, maps them to faults and filters them with the fault model (refutation and set exclusion). `reject/4` removes candidates from other modes. With a component-per-fault mapping and conflicts built from the same causal table, consistency diagnoses coincide with abductive explanations; the mode's measurable effect is the **rejection** of deductive singletons in multi-fault cases (e.g. `hm_07`).

### 5.7 Defaults and exceptions

`default_rule/2`: d1 (load-scaled references; trace only, dictionary 8.5), d2 (vibration in the critical-speed band 1700–2100 rpm during start-up or shutdown → `transient`), d3 (start-up without vacuum → high exhaust pressure and temperature `expected`), d5 (sensor trust). `normally(Id, C)` holds unless `default_exception(Id, C, Reason)` is positively established; missing observations, a missing flag or an unrecognised regime never establish an exception. Safety rule: only `present(warn)` can be lowered; `present(severe)` is never lowered (`tests/test_defaults.pl:safety_rule`, run for every governed symptom). d5 discounts suspect channels to `unknown`, but keeps a severe reading as severe unless the value is physically impossible (dictionary 8.2). Overspeed trip tests use a regime-specific threshold row, not an exception.

### 5.8 Weighted evidence and uncertainty

Evidence ranks only candidates already derived by a logic mode (`tests/test_evidence.pl:evidence_never_creates`). e_i = 1 for present symptoms, a fraction for borderline symptoms, 0 otherwise. Weights: primary 1.0, supporting 0.5, borderline capped at the supporting weight. C(H) is relative to the case's candidates and is labelled "relative confidence, not a probability" in every output. There is **no calibration against data**: the weights are design parameters, varied in the sensitivity study.

### 5.9 Conflict handling

Order (SPEC 4.5): consistency rejection; safety severity (a severe *primary* symptom of F_O, F_D or F_L, dictionary 8.19); parsimony (set size); relative confidence; ties → all kept, flagged ambiguous. Without evidence, ties fall back to alphabetical display order and are flagged. Cuts: every `% CUT` in `src/` is tested against a cut-free copy (`tests/test_cuts.pl`), and `diagnose/3` collects candidates with `findall/3`, so no cut removes a diagnosis.

### 5.10 Explainable inference

Every result carries a trace of `step/2` terms: observations, missing core variables, sensor checks, indicators with equation numbers, symptoms with the limit and source compared, not-evaluated symptoms, defaults and exceptions, trip-test outcome, fired rules with support, abductive candidates, conflicts and rejections, evidence scores, unexplained symptoms, coverage, watch items, conclusion, plan and plan basis. `explanation_complete/1` checks the SPEC 6 conditions. Example: `results/traces/explain_hm_05.txt`.

---

## 6. Fault diagnosis and maintenance planning

Common to all faults:
- **Conclusion**: the fault appears in `Diagnoses` of `result/6` (status `diagnosed`).
- **Explanation**: the trace steps of §5.10, printed by `explain/1`.
- **Priority** (`required_priority/3`, dictionary 8.11, 8.19): severe → `p2_urgent_24h`, warn → `p3_planned`, otherwise `p4_next_outage`; a severe *primary* symptom of F_O, F_D or F_L → `p1_immediate`; F_O never below `p2`; F_E and F_I never below `p3`.
- **Post-maintenance verification**: `verify(Key, Condition)` for each present symptom the fault causes, using the normal edge of the key (for example `verify(p_o, ge(1.3))`, `verify(t_b, le(95))`), `verify(drain_alarm, eq(false))`, `verify(x_v, le(2.0))`, `verify(V, varying)` for frozen channels and `verify(V, between(Lo, Hi))` for impossible values.
- **Disclaimer**: every printed plan ends with "Decision support only. Execute under the site's authorised procedures, permits and OEM instructions."
- **Plan validity** (`plan_check/4`): actions belong to diagnosed faults, priority ≥ required, prerequisites non-empty, verification refers to an abnormal key, safety constraints satisfied, inspect + correct action present.

Per fault (generated from the knowledge base on the audit date; the symptom's variable or indicator is in brackets):


#### `fv_valve`: Valve / governing-valve fault (component `control_valve`)

- Rule `m_fv_response`: `valve_flow_residual_high` (valve_flow_residual) all present
- Exclusions (block the single-fault rule when present): `stage_pressure_residual_high` (stage_pressure_residual)
- Supporting symptoms (evidence weight 0.5, abduction cover): speed_hunting, speed_offset, efficiency_drop
- Action `a_fv_stroke_test` (inspect): Stroke-test the control valve; compare position feedback with the command; check strainer differential pressure. Prerequisites: `[permit_to_work,operations_approval]`. Safety constraints: `[]`
- Action `a_fv_repair` (correct): Free or repair the valve stem and actuator, clean the strainer, recalibrate the positioner. Prerequisites: `[permit_to_work,loto(steam_isolation),unit_tripped]`. Safety constraints: `[requires(loto(steam_isolation))]`

#### `fb_bearing`: Bearing fault (component `journal_bearing`)

- Rule `m_fb_thermal`: `bearing_temp_high` (t_b) all present
- Rule `m_fb_damage`: `hf_accel_high` (a_rms) all present
- Exclusions (block the single-fault rule when present): `oil_pressure_low` (p_o), `oil_temp_high` (t_l_in)
- Supporting symptoms (evidence weight 0.5, abduction cover): oil_temp_rise_high, subsync_whirl, vibration_high_1x_2x, axial_shift
- Action `a_fb_confirm` (inspect): Confirm bearing metal temperature against the second thermocouple; trend vibration and high-frequency acceleration. Prerequisites: `[permit_to_work]`. Safety constraints: `[]`
- Action `a_fb_replace` (correct): Inspect the journal bearing at shutdown; replace damaged pads or re-babbitt. Prerequisites: `[permit_to_work,loto(steam_isolation),loto(lube_oil_system),unit_tripped]`. Safety constraints: `[requires(unit_tripped)]`

#### `fl_lubrication`: Lubrication fault (component `lube_system`)

- Rule `m_fl_pressure`: `oil_pressure_low` (p_o) all present
- Rule `m_fl_cooling`: `oil_temp_high` (t_l_in) all present
- Rule `m_fl_flow`: `oil_temp_rise_high` (oil_temp_rise) all present
- Exclusions (block the single-fault rule when present): none
- Supporting symptoms (evidence weight 0.5, abduction cover): bearing_temp_high, subsync_whirl, hf_accel_high, water_in_oil_high, gland_pressure_abnormal
- Action `a_fl_check` (inspect): Check oil header pressure, filter differential pressure and cooler water flow; start the standby pump or change over the filter or cooler. Prerequisites: `[permit_to_work,operations_approval]`. Safety constraints: `[]`
- Action `a_fl_correct` (correct): Repair the pump or relief valve, clean the cooler or filter, take an oil sample. Prerequisites: `[permit_to_work,loto(lube_oil_system),unit_tripped,hot_work_prohibited(lube_system)]`. Safety constraints: `[requires(hot_work_prohibited(lube_system)),requires(unit_tripped)]`

#### `fs_seal`: Seal / gland fault (component `gland_seal`)

- Rule `m_fs_water`: `water_in_oil_high` (w_oil) all present
- Rule `m_fs_gland`: `gland_pressure_abnormal` (p_gl) all present
- Exclusions (block the single-fault rule when present): none
- Supporting symptoms (evidence weight 0.5, abduction cover): vibration_high_1x_2x, efficiency_drop
- Action `a_fs_check` (inspect): Check the gland-steam header regulator and gland exhauster; test the oil for water. Prerequisites: `[permit_to_work]`. Safety constraints: `[]`
- Action `a_fs_correct` (correct): Adjust or repair the gland-steam regulator; purify the oil; renew gland seals at the next outage. Prerequisites: `[permit_to_work,loto(gland_steam)]`. Safety constraints: `[]`

#### `fg_governor`: Governor / control fault (component `governor`)

- Rule `m_fg_hunting`: `speed_hunting` (sigma_n) all present
- Rule `m_fg_offset`: `speed_offset` (speed_error) all present
- Exclusions (block the single-fault rule when present): `valve_flow_residual_high` (valve_flow_residual)
- Supporting symptoms (evidence weight 0.5, abduction cover): overspeed, trip_not_effective
- Action `a_fg_check` (inspect): Verify the speed pick-ups and controller settings against trends of speed, command and valve position. Prerequisites: `[permit_to_work,operations_approval]`. Safety constraints: `[]`
- Action `a_fg_retune` (correct): Retune the speed controller or replace the faulty pick-up or module under the control-system procedure. Prerequisites: `[permit_to_work,operations_approval,control_change_authorised]`. Safety constraints: `[requires(control_change_authorised)]`

#### `fr_rotor`: Rotor / shaft fault (component `rotor`)

- Rule `m_fr_sync`: `vibration_high_1x_2x` (v_rms) all present
- Exclusions (block the single-fault rule when present): none
- Supporting symptoms (evidence weight 0.5, abduction cover): bearing_temp_high, hf_accel_high, axial_shift, casing_dt_high, drain_alarm
- Action `a_fr_analyse` (inspect): Take vibration spectrum and phase readings; review alignment and balance records. Prerequisites: `[permit_to_work]`. Safety constraints: `[]`
- Action `a_fr_correct` (correct): Balance or realign the rotor; inspect for rub, bow or crack at shutdown. Prerequisites: `[permit_to_work,loto(steam_isolation),unit_tripped]`. Safety constraints: `[requires(unit_tripped)]`

#### `fc_condenser`: Condenser / exhaust-side abnormality (component `condenser`)

- Rule `m_fc_vacuum`: `exhaust_pressure_high` (p_ex) all present
- Exclusions (block the single-fault rule when present): none
- Supporting symptoms (evidence weight 0.5, abduction cover): exhaust_temp_high, efficiency_drop
- Action `a_fc_check` (inspect): Check air ejectors or vacuum pumps and cooling-water flow; run an air in-leakage test. Prerequisites: `[permit_to_work]`. Safety constraints: `[]`
- Action `a_fc_correct` (correct): Repair the air leak, restore cooling-water flow or clean the condenser tubes; reduce load meanwhile. Prerequisites: `[permit_to_work,loto(cooling_water),operations_approval]`. Safety constraints: `[]`

#### `fe_fouling`: Erosion / deposition / fouling (component `steam_path`)

- Rule `m_fe_deposit`: `efficiency_drop` (efficiency_drop) AND `stage_pressure_residual_high` (stage_pressure_residual) all present
- Rule `m_fe_erosion`: `efficiency_drop` (efficiency_drop) AND `stage_pressure_residual_low` (stage_pressure_residual) all present
- Exclusions (block the single-fault rule when present): none
- Supporting symptoms (evidence weight 0.5, abduction cover): valve_flow_residual_high, axial_shift
- Action `a_fe_test` (inspect): Run a performance test; check steam purity (silica, sodium). Prerequisites: `[permit_to_work,operations_approval]`. Safety constraints: `[]`
- Action `a_fe_clean` (correct): Plan an on-line wash or blade cleaning or repair at the next outage. Prerequisites: `[permit_to_work,loto(steam_isolation),unit_tripped]`. Safety constraints: `[requires(loto(steam_isolation))]`

#### `ft_steam_condition`: Thermal / steam-condition abnormality (component `steam_supply`)

- Rule `m_ft_superheat`: `low_superheat` (superheat) all present
- Rule `m_ft_inlet`: `inlet_out_of_range` (p_in/t_in) all present
- Exclusions (block the single-fault rule when present): `casing_dt_high` (dt_case), `drain_alarm` (flag drain_alarm)
- Supporting symptoms (evidence weight 0.5, abduction cover): efficiency_drop
- Action `a_ft_boiler` (inspect): Notify boiler control; check the superheater and attemperator against inlet pressure and temperature. Prerequisites: `[operations_approval]`. Safety constraints: `[]`
- Action `a_ft_restrict` (correct): Restrict or hold load until inlet pressure, temperature and superheat are back in band. Prerequisites: `[operations_approval]`. Safety constraints: `[]`

#### `fd_water_induction`: Drainage / water-induction abnormality (component `casing_drains`)

- Rule `m_fd_casing`: `casing_dt_high` (dt_case) all present
- Rule `m_fd_drain`: `drain_alarm` (flag drain_alarm) all present
- Exclusions (block the single-fault rule when present): none
- Supporting symptoms (evidence weight 0.5, abduction cover): vibration_high_1x_2x, axial_shift, low_superheat, inlet_out_of_range
- Action `a_fd_drains` (inspect): Open casing and steam-line drains; check drain pots and attemperator spray valves. Prerequisites: `[operations_approval]`. Safety constraints: `[]`
- Action `a_fd_hold` (correct): Trip or hold the unit while casing temperature difference stays high; do not restart until drains are clear. Prerequisites: `[operations_approval]`. Safety constraints: `[]`

#### `fi_instrument`: Instrumentation fault (component `instrumentation`)

- Rule `m_fi_disagree`: `sensor_disagreement` (vib_disagreement) all present
- Rule `m_fi_power`: `power_residual_high` (power_residual) all present
- Rule `m_fi_range`: `impossible_value` (all obs vs physical_range) all present
- Rule `m_fi_frozen`: `frozen` (flag frozen_vars) all present
- Exclusions (block the single-fault rule when present): none
- Supporting symptoms (evidence weight 0.5, abduction cover): none
- Action `a_fi_validate` (inspect): Cross-check the suspect sensor against redundant and analytical values; mark it untrusted in the control system. Prerequisites: `[permit_to_work]`. Safety constraints: `[]`
- Action `a_fi_replace` (correct): Recalibrate or replace the sensor or transmitter. Prerequisites: `[permit_to_work,instrument_isolation]`. Safety constraints: `[requires(instrument_isolation)]`

#### `fo_overspeed`: Overspeed / trip-protection abnormality (component `overspeed_protection`)

- Rule `m_fo_speed`: `overspeed` (n_r) all present
- Rule `m_fo_trip`: `trip_not_effective` (flag trip_cmd + x_v) all present
- Exclusions (block the single-fault rule when present): none
- Supporting symptoms (evidence weight 0.5, abduction cover): speed_hunting, speed_offset
- Action `a_fo_trip` (correct): Trip the unit or close the stop valves manually; confirm that speed is falling. Prerequisites: `[operations_approval]`. Safety constraints: `[]`
- Action `a_fo_test` (inspect): Inspect the trip valve and overspeed protection; repeat the trip test before return to service. Prerequisites: `[permit_to_work,loto(steam_isolation),unit_tripped]`. Safety constraints: `[requires(unit_tripped)]`

#### `fn_normal`: Normal operation

- No rule. Concluded by `engine:conclude/9` iff no symptom is `present`, no mode produced a candidate, and κ ≥ 0.80 (`effective_coverage/5`, dictionary §6.4). Borderline symptoms are listed as watch items. No maintenance plan.

Measured per-class results of the full system on the locked set are in §8.3.

---

## 7. Dataset

### 7.1 Structure and provenance

Schema: `data/schema.md`. Files:

| File | Cases | Provenance | Use |
|---|---|---|---|
| `data/cases_handmade.pl` | 12 (`hm_00`…`hm_10`, `hm_empty`) | `handmade(Description)`; values computed from the reference formulas | Unit/end-to-end tests, worked examples |
| `data/cases_dev.pl` | 108 | `synthetic(20261204, 'gen-1.0')` | Development and tuning record |
| `data/cases_locked.pl` | 300 | `synthetic(91517, 'gen-1.0')` | Evaluation; read-only; SHA-256 `fb352ef7…9082` in `VERSION` |

All 408 generated cases and the 12 handmade cases are synthetic, built around a reference machine (dictionary §1: 24 MW, 3000 rpm, 60 bar(a)/480 °C inlet, 8 kPa(a) exhaust, 24 kg/s). None is a plant measurement.

Generator (`data/generator.pl`): per case, (1) operating point λ and N_r for the regime; (2) one mechanism per injected fault, with supporting effects at probability 0.6 in the borderline band; (3) coupled variables recomputed (dictionary §7); (4) Gaussian noise (Box–Muller) with standard deviation (σ/100)·10·H_V, H_V the variable's normal half-band (dictionary 8.17); (5) deliberate sensor breaks for instrument and conflicting cases; (6) missingness. Case i uses seeds Seed·10000 + i (structure) and Seed·10000 + 5000 + i (noise). Effect ranges: `primary/3`, `supp/2`, `sensor_break/4`, `conflict_break/4`. The generator refuses to overwrite the locked file (verified on the audit date).

### 7.2 Distribution (counted on the audit date)

| | Locked (300) | Dev (108) |
|---|---|---|
| Test A normal | 30 (6 per regime) | 10 |
| Test B single fault | 144 (12 per fault class) | 48 |
| Test C multiple | 30 (8 exclusion-crossing pairs, 16 random pairs, 6 triples) | 12 (4, 6, 2) |
| Test D ambiguous | 20 (6 patterns, dictionary 8.13) | 8 |
| Test E incomplete | 24 (18 with 1–3 core variables removed, 6 with 5–8) | 10 (7 + 3) |
| Test F noisy (σ = 5) | 24 | 10 |
| Test G conflicting | 16 | 6 |
| Test H instrument | 12 (frozen, impossible, disagreement, power residual × 3) | 4 |
| Regimes | full_load 100, part_load 98, startup 48, shutdown 41, trip_test 13 | 33, 44, 12, 14, 5 |
| Noise σ | 0: 74, 1: 108, 2: 94, 5: 24 | 0: 30, 1: 40, 2: 28, 5: 10 |
| Label size | 1: 262, 2: 32, 3: 6 | 1: 94, 2: 12, 3: 2 |

Class occurrences in locked labels: F_V 20, F_B 28, F_L 28, F_S 18, F_G 22, F_R 21, F_C 18, F_E 30, F_T 25, F_D 20, F_I 45, F_O 17, F_N 52.

Mechanism balance inside Test B is uneven because the mechanism is drawn at random: e.g. `m_fb_thermal` 3 vs `m_fb_damage` 9; `m_fi_disagree` 1, `m_fi_frozen` 2, `m_fi_power` 4, `m_fi_range` 5.

### 7.3 Scenario coverage

Normal (all regimes, including start-up through the critical-speed band and before vacuum), single, multiple, ambiguous, incomplete, noisy, conflicting and instrument scenarios are all present (Tests A–H). Test H is evaluated on 24 cases (12 H cases + the 12 F_I cases of B), as SPEC 5.3 specifies.

---

## 8. Experimental validation (results from `results/`, run 2026-12-04)

### 8.1 Protocol and metrics

`experiments/run_all.pl`: checks the locked SHA-256 (stops on mismatch — verified by test on 2026-12-04, exit code 1), runs configurations C1–C7 (`experiments/configs.pl`) on the 300 locked cases, writes per-config metrics and confusion matrices, Test A–J table, false alarms, timing (median of 50 runs per case, C5 and C7), traces, worked examples, the sensitivity grid and dev results, then LaTeX tables. Metric definitions: `experiments/metrics.pl`. A prediction is the union of the top-ranked tied sets; `insufficient_evidence` and `inconsistent_observations` count as unanswered. Exact match therefore credits a tie whose union equals a multi-fault label, which is why label-in-candidates (0.923) can be slightly below exact match (0.927).

### 8.2 Ablation (locked set, `results/ablation.csv`)

| Config | Modes / options | Exact match | Label in candidates | Coverage | Macro-F1 | Micro-F1 | Hamming | FP | FN | ER | PV | Action match | Mean ms |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| C1 | deductive | 0.863 | 0.820 | 0.970 | 0.921 | 0.921 | 0.0136 | 18 | 35 | 1 | 1 | 0.877 | 0.48 |
| C2 | + abductive | 0.713 | 0.920 | 0.987 | 0.845 | 0.851 | 0.0282 | 80 | 30 | 1 | 1 | 0.679 | 0.49 |
| C3 | + consistency | 0.703 | 0.897 | 0.987 | 0.844 | 0.850 | 0.0290 | 89 | 24 | 1 | 1 | 0.667 | 0.53 |
| C4 | + defaults | 0.730 | 0.923 | 0.987 | 0.859 | 0.866 | 0.0259 | 82 | 19 | 1 | 1 | 0.693 | 0.88 |
| C5 | + evidence (full) | **0.927** | 0.923 | 0.987 | **0.959** | 0.962 | 0.0067 | 7 | 19 | 1 | 1 | 0.934 | 0.92 |
| C6 | C5, single-fault | 0.853 | 0.853 | 0.987 | 0.915 | 0.917 | 0.0136 | 3 | 50 | 1 | 1 | 0.844 | 0.85 |
| C7 | C5, explain off | 0.927 | 0.923 | 0.987 | 0.959 | 0.962 | 0.0067 | 7 | 19 | n/a | 1 | 0.934 | 0.70 |

Reading: abduction and consistency without evidence (C2–C4) widen the candidate set (label-in-candidates rises from 0.82 to 0.92) but create unresolved ties, whose union adds false positives; evidence ranking (C5) resolves them. Single-fault mode (C6) loses multi-fault cases (FN 50). Mean ms here is the mean single-run CPU time within the ablation run; the timing table (§8.5) gives medians of 50 runs.

### 8.3 Full system (C5) by test and per class

| Test | n | Exact match | Label in cand. | Coverage | Macro-F1 | FP | FN |
|---|---|---|---|---|---|---|---|
| A normal | 30 | 1.000 | 1.000 | 1.000 | 1.000 | 0 | 0 |
| B single | 144 | 0.986 | 0.986 | 1.000 | 0.916 | 2 | 2 |
| C multiple | 30 | 0.600 | 0.567 | 1.000 | 0.894 | 0 | 12 |
| D ambiguous | 20 | 1.000 | 1.000 | 1.000 | 1.000 | 0 | 0 |
| E incomplete | 24 | 0.833 | 0.833 | 0.833 | 0.767 | 0 | 4 |
| F noisy | 24 | 0.833 | 0.833 | 1.000 | 0.881 | 5 | 1 |
| G conflicting | 16 | 1.000 | 1.000 | 1.000 | 1.000 | 0 | 0 |
| H instrument (24) | 24 | 1.000 | 1.000 | 1.000 | 1.000 | 0 | 0 |
| I explanations | 300 | ER = 1.000 (every case concluded `diagnosed` has a complete explanation) | | | | | |
| J plans | 300 | PV = 1.000; action match 0.934 | | | | | |

Per class (C5, `results/metrics_c5.csv`): precision / recall / F1 — F_V 1.000/0.850/0.919; F_B 1.000/0.929/0.963; F_L 0.964/0.964/0.964; F_S 1.000/0.889/0.941; F_G 1.000/0.864/0.927; F_R 1.000/0.857/0.923; F_C 1.000/1.000/1.000; F_E 0.968/1.000/0.984; F_T 1.000/0.920/0.958; F_D 0.952/1.000/0.976; F_I 0.957/1.000/0.978; F_O 1.000/0.941/0.970; F_N 0.962/0.962/0.962.

False alarms: `results/false_alarms.csv` has no rows — no normal case was diagnosed as faulty. The 2 F_N false positives are fault cases concluded normal (Test E, fault variable removed).

Confusion (C5, `results/confusion_c5.csv`): it covers all 210 locked cases with a single abnormal label (Tests B–H, not only B). In 205 of them the prediction contains the true class. Off-diagonal counts: F_B row → F_L 1, F_I 1; F_L row → F_D 1, F_I 1, `insufficient_evidence` 1; F_S row → F_N 2; F_C row → F_E 1; F_O row → `insufficient_evidence` 1. A prediction with several faults counts once in each of their columns, so row sums can exceed the number of cases.

Note: ER is a *structural* completeness check (`explanation_complete/1`), not a judgement of explanation quality; PV is a structural validity check; and "action match" compares with `expected_actions/2`, which the generator derives from the same planner table (`actions_for/2`). These three measures therefore test internal consistency, not engineering adequacy.

### 8.4 Sensitivity (`results/sensitivity.csv`, 60 settings, noise variants of the locked plants)

| σ | Macro-F1 range | FP range | FN range | Min coverage |
|---|---|---|---|---|
| 0 | 0.894–0.972 | 0–53 | 16–18 | 0.987 |
| 1 | 0.889–0.969 | 1–53 | 17–19 | 0.987 |
| 2 | 0.892–0.965 | 2–52 | 17–19 | 0.987 |
| 5 | 0.796–0.895 | 44–121 | 33–47 | 0.963 |

At k = 1.0 and weights 1/0.5, macro-F1 falls from 0.972 (σ 0) to 0.895 (σ 5), with FP 0 → 47. Threshold scale k = 0.8 costs 0.010 macro-F1 at σ 0; k ≥ 1.0 changes nothing at σ 0. Equal weights (1/1) give FP 48 at σ 0 (0.900 macro-F1) against 0 for 1/0.5 and 1/0.25: the primary/supporting weight distinction is what removes ties. Mean CPU time 0.73–0.75 ms per case for all settings (explain off).

### 8.5 Reasoning time (`results/timing.csv`, `timing.tex`)

Median of 50 runs per case, Apple-silicon laptop: C5 median 0.945 ms, max 1.350 ms, median 18 749 inferences; C7 (no explanation) 0.769 ms, 1.191 ms, 15 034 inferences. Explanation costs about 20 % of CPU time. CPU timings vary slightly between runs; all other numbers are deterministic and were reproduced exactly by a second `run_all` on 2026-12-04.

### 8.6 Development-set record

`results/dev/` holds the same metrics on the 108 dev cases (C5: exact match 0.889, macro-F1 0.945). Three design changes were made on the dev set before locking and are documented with their evidence: tolerance-scaled noise (8.17), borderline evidence cap (8.18), safety ranking on primary symptoms only (8.19). The noise change departs from SPEC 5.2. *Superseded (audit AUD-19):* this sentence originally said the change had not yet been confirmed; it was **approved on 2026-12-14** and is recorded as deviation D-01 in `docs/SPEC_DEVIATION_REGISTER.md`.

---

## 9. Software testing

`tests/run_tests.pl` loads 14 files *(updated)*: 261 top-level tests, 608 parameterised sub-tests; all pass at the end of the validation phase (2026-12-14):

| File | Tests | Covers |
|---|---|---|
| `test_thresholds.pl` | 15 | Row ordering, band edges, two-sided rows, trip-test rows, scaling, physical ranges, 13 classes |
| `test_indicators.pl` | 47 | Steam tables, design-point check, every indicator, missing inputs, coverage, reference check table |
| `test_symptoms.pl` | 30 | All 28 symptoms at the design point, edges, missing inputs, flags, not-evaluated rows, composite and order symptoms, coverage |
| `test_defaults.pl` | 32 | d1, d2, d3, d5, safety rule, unrecognised regime, trip test pass/late/failed |
| `test_rules.pl` | 18 | Clause/table agreement, positive and negative per RuleId, exclusions, unverified exclusions |
| `test_abduction.pl` | 15 | Minimality, cover, refutation, four crossing pairs, bounds, single-fault mode |
| `test_consistency.pl` | 10 | Ok model, conflicts, hitting sets, rejection reasons |
| `test_evidence.pl` | 11 | e_i, weights, set evidence, confidence, evidence never creates a candidate |
| `test_engine.pl` | 23 | Statuses, coverage gate, ties, safety ranking, modes, options, determinism, errors |
| `test_explain.pl` | 8 | Completeness on every handmade case, incomplete traces, printed text |
| `test_planner.pl` | 15 | Valid plan per class, priorities, 7 broken plans, expected actions |
| `test_end_to_end.pl` | 11 | Every handmade case (18 with `hm_11`–`hm_16`), a worked example for every class, multi-fault modes, generator consistency at σ 0, reproducibility, distribution |
| `test_cuts.pl` | 8 | Every `% CUT` against a cut-free copy; SLD tracer against direct execution |
| `test_metrics.pl` *(updated)* | 18 | Every evaluation metric on hand-calculated fixtures, including ambiguity-aware metrics and zero denominators |

Not covered by unit tests: `experiments/run_all.pl` (verified instead by reproducing the historical results field by field), `experiments/export_tex.pl`, `docs/gen_docs.pl`, `main.pl` printing. Recorded failures and fixes: `docs/TEST_LOG.md` (13 entries); post-lock changes: `docs/CHANGELOG.md` (1 change, explanation import only).

---

## 10. Reproducibility and execution

| Item | Value |
|---|---|
| Runtime | SWI-Prolog 10.1.5 (arm64-darwin); SPEC requires ≥ 9.0. Only libraries bundled with SWI-Prolog (`lists`, `apply`, `aggregate`, `pairs`, `option`, `plunit`, `random`, `csv`, `statistics`, `readutil`, `sha`, and `yall` lambdas in tests/experiments) |
| OS | macOS 15.1 (Darwin 24.1.0), Apple silicon. Not tested on other platforms |
| Installation | Install SWI-Prolog; no packages, no build step |

Commands (verified on 2026-12-14 unless stated):

| Purpose | Command | Verified result |
|---|---|---|
| Tests | `swipl -g run_tests -t halt tests/run_tests.pl` | All 241 (+548) passed |
| Interactive | `swipl src/main.pl`, then `?- run_case(hm_05).` | Rule `m_fl_pressure` fired; conclusion `[[fl_lubrication]]` |
| Regenerate docs | `swipl -g gen_docs -t halt docs/gen_docs.pl` | Output identical to committed `PREDICATES.md`, `RULES.md` |
| Dev set | `swipl -g "generate_set(dev)" -t halt data/generator.pl` | Byte-identical regeneration verified 2026-12-04 |
| Locked set | `generate_set(locked)` | Refused: "No permission to overwrite locked_set" (file is read-only) |
| Experiments *(updated)* | `swipl -g run_all -t halt experiments/run_all.pl` (≈ 1 min) | Now writes `results/v2/` and refuses the historical directories and non-empty directories; `reproduce_historical/1` and `compare_results/2` reproduce and compare the 2026-12-04 results (36 CSVs identical in every non-timing field) |
| Documentation check *(updated)* | `swipl -g check_doc_claims -t halt experiments/check_doc_claims.pl` | Every predicate, file and test named in the formal documents exists |

Dataset loading: `main.pl` `load_all_cases/0` clears the store and loads `cases_handmade.pl`, `cases_dev.pl`, `cases_locked.pl` if present; `case_db:load_cases/1` loads any case file and rejects unknown terms. Expected outputs: `README.md` table of `results/` files.

Known environment issues: macOS has no `timeout` command (irrelevant to the system); CPU times depend on the machine; `run_all` overwrites `results/`, so rerunning changes only `timing.csv`/`timing.tex` and the `mean_ms` columns.

---

## 11. Discrepancies, weaknesses and items needing engineering validation

Discrepancies between documentation and code found in this audit:

1. Dictionary §5.3 said eqs. 16–17 (V_rms, a_rms) are computed from synthetic samples by the generator; the generator draws them directly. *(updated: dictionary corrected, v0.4.1)*
2. `thresholds.pl` records status `s` for 2 rows (V_rms, N_r) and `a` for 26; the dictionary's "A, L" rows are not yet backed by literature and no row has status `l`.
3. Eq. 28 (`zscore/4`) and the generic eq. 51 helper (`evidence_norm/3`) are implemented and unit-tested but unused by the reasoning; `evidence.pl` implements eq. 51 per dictionary 8.7.
4. Eqs. 1, 4/6, 19, 20, 21, 26 are computed and shown in explanations but drive no symptom; the report must not present them as diagnostic.
5. `docs/TRACEABILITY.md` maps SPEC requirements, not the framework's objectives (this audit adds `RESEARCH_TRACEABILITY.md`).
6. `VERSION` lacked the editor/IDE that framework §5.1 asks for. *(updated: recorded)*
7. *(found in the validation phase)* Dictionary 8.12 says supporting effects are drawn in the borderline band, but the F_D supporting T_in effect (452–462 °C) is in the warn band of `inlet_out_of_range`; 11 of the 18 locked F_D-without-F_T cases show that symptom (`docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §5). Decision pending.

Methodological weaknesses:

- Synthetic data only; the fault-effect model, thresholds and maintenance actions are the author's assumptions and have not been validated by plant data or a turbine engineer.
- Labels, effect models and the knowledge base come from the same dictionary, so high scores show internal consistency of the design, not real-world accuracy.
- Expected actions are derived from the planner table; ER and PV are structural.
- Multi-fault cases: 0.60 exact match; subset-minimal abduction prefers a single fault whose supporting symptoms cover a pair.
- Noise model changed on the dev set (8.17) and not yet confirmed; σ = 5 % still produces 44–121 false positives in the sensitivity grid.
- Evidence weights are uncalibrated design parameters.
- Steam properties come from small interpolated tables; inputs outside 5–7 MPa or 5–50 kPa make thermodynamic symptoms unknown.
- Eq. 13 is a liquid-sizing proxy for a steam valve.
- Mechanism imbalance inside Test B; small per-mechanism samples (some n = 1–3).
- One machine, one OS for timing.
