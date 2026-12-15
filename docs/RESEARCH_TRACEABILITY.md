# Research traceability

Audit date 2026-12-14, commit `8cce2d3`. Maps the research questions (framework §1.7) and specific objectives (§1.8) of the *MSc KRR Mini-Project 15 Framework* to theory, implementation, experiment, metric, available result and outstanding work. Results are from `results/` on the locked 300-case **synthetic** set (C5 = full system) unless stated. Details and file evidence: `docs/IMPLEMENTATION_HANDOVER.md`; outstanding items: `docs/IMPLEMENTATION_GAP_ANALYSIS.md` (G-numbers).

**Framework check (2026-12-15).** The twelve RQs and 22 objectives in this file were compared with the original framework (`docs/reference/`, pp. 3–4) and match its wording. The verbatim text, statuses and report locations are in `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` §3–§4. Framework §4.6 also requires a **conclusion** column for every RQ; its evidence basis is `docs/REPORT_WRITING_HANDOVER.md` §15.3.

**Update at the end of Phase 1.1 (2026-12-15).** Five audit corrections; no reported result changed. Diagnostic metrics in `results/v3/` (Phase 1.1 code) are identical to `results/v2/` in every cell (`results/v3/strict_comparison_with_v2.csv`).
- RQ6 / objective 11: consistency-based diagnoses are recorded in the trace and count as explanation provenance (dictionary 8.26). The equivalence of abductive and consistency candidate generation under the default configuration, and their distinct roles, are written up in `docs/ACADEMIC_REPORT_EVIDENCE.md` §7.
- RQ9 / objective 14: explanation completeness is tested for every reasoning-mode combination (`tests/test_explain.pl`, `explain_provenance`).
- RQ10 / objective 15: tied hypotheses are planned as alternatives (common, discriminating and conditional actions, plus a safety hold; dictionary 8.24); the validator rejects malformed plans (8.25). Engineering review is still outstanding.
- RQ2 / objective 4: domain conditions of eqs. 1 and 45 (dictionary 8.22, 8.23).
- RQ12: Phase 1.1 preservation checks (`docs/validation/snapshot_phase1_1_*.txt`, component fingerprints `results/validation/components_*.csv`); test suite 307 + 1,210.
- Consolidated report evidence: `docs/ACADEMIC_REPORT_EVIDENCE.md`.

**Update at the end of the technical-validation phase (2026-12-14).** New evidence relevant to the RQs, without changing any result below:
- RQ1, RQ3, RQ5: strict ambiguity-aware exact match (C5 0.923; C1 0.793 instead of the union-credit 0.863) and the other ambiguity metrics (`docs/METRICS_AUDIT.md`, `results/v2/ambiguity_by_config.csv`). Use strict exact match when comparing configurations.
- RQ3, RQ5, RQ6: root causes of all multiple-fault failures (`docs/MULTI_FAULT_FAILURE_ANALYSIS.md`).
- RQ2: equation classification and unit checks (`docs/EQUATION_AUDIT.md`).
- RQ4: effect of the noise model on development-set plants (`docs/NOISE_MODEL_REVIEW.md`).
- RQ12: historical results reproduced field by field by the restructured runner (`results/repro_20261214/`); behaviour fingerprints before and after (`docs/validation/`).
- Objective 19: per-class accuracy now reported. Objective 20 is still partial (structural ER and PV only).

**Phase 1 closure decisions (approved 2026-12-14).** Deviations are listed in `docs/SPEC_DEVIATION_REGISTER.md`.
- RQ1, RQ11 and objective 19: strict exact match is the **primary** case-level accuracy and union-credit exact match the **secondary** (historical) one; both, with macro-F1, micro-F1, coverage, ambiguity, candidate-set hit and abstention rates and reasoning time, are given for every configuration in `results/v2/headline_metrics.csv` (D-13). Per-class accuracy is reported with its class-imbalance limitation (`docs/METRICS_AUDIT.md` §7).
- RQ3, RQ5, RQ6: the 13 strict Test C failures are logically sufficient, subset-minimal explanations that are not diagnostically complete (dictionary 8.21; `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §7). The engine is preserved; no optimisation on locked-set failures.
- RQ4: tolerance-scaled noise retained as deviation D-01; σ is a synthetic perturbation relative to operating tolerances, not a sensor-error percentage (dictionary 8.17).
- RQ2, RQ12: the F_D supporting-effect discrepancy is documented (D-02, dictionary 8.20); it does not change the correctness or ambiguity metrics of the 11 affected cases.

Answer status: **Answerable** = implementation and measured evidence exist; **Partly answerable** = evidence exists for part of the question; **Not yet answerable** = evidence missing. No RQ is marked answered on the strength of documentation alone. In every case the written answer still has to be produced in the report.

## 1. Research questions

| RQ | Theoretical foundation | Implementation | Experiment | Metric | Available result | Outstanding work | Status |
|---|---|---|---|---|---|---|---|
| RQ1 Diagnostic accuracy for predefined fault classes | Diagnostic metrics (framework §2.4.8); multi-label evaluation | `engine:diagnose/3` (C5); `experiments/metrics.pl` | Tests A–H on 300 locked cases | Strict exact match (primary), union-credit exact match (secondary), precision, recall, F1 (per class, macro, micro), Hamming, coverage, ambiguity and abstention rates, confusion | Strict exact match 0.923 (primary); union-credit 0.927 (historical); macro-F1 0.959; micro-F1 0.962; coverage 0.987; per-class F1 0.919 (F_V) – 1.000 (F_C); no false alarm on 30 normal cases | Per-class accuracy (eq. 36, G13); state that results are on synthetic data (G10) | Answerable (synthetic data) |
| RQ2 Representing thermodynamic, fluid, mechanical and control knowledge | First-order logic, ontologies, qualitative abstraction of quantities | `ontology.pl`, `indicators.pl` and `steam_props.pl` (42 equation numbers implemented, 33 used in diagnosis, ranking or evaluation), `thresholds.pl` (four-valued bands), `symptoms.pl`, `signatures.pl` (mechanism groups, supporting, exclusions), `defaults.pl` | Unit tests of every indicator and band (`test_indicators.pl`, `test_thresholds.pl`, `test_symptoms.pl`); design-point check | Test pass/fail; design-point agreement | All indicators within 1e-6 of hand values; design-point power residual 0 | Analytical discussion; KR model figure (G4); FOL formulation (G17); no comparison with an alternative representation | Partly answerable (design evidence, no comparative study) |
| RQ3 Horn clauses, unification and SLD for multi-symptom diagnosis | Horn clauses, SLD resolution | `rules_deductive.pl` (24 clauses, incl. two-symptom rules for F_E); `trace_sld.pl` | Deductive-only configuration C1; SLD traces of `hm_05`, `hm_07` | Ablation metrics; trace inspection | C1: exact match 0.863, macro-F1 0.921, FN 35; multi-symptom rules fire as expected (`test_rules.pl`); deductive mode cannot form multi-fault sets (`hm_07` gives separate singletons) | Discussion of the limit of single-conclusion Horn rules; trace figure | Answerable |
| RQ4 Behaviour with incomplete, noisy or conflicting observations | Missing-as-unknown, negation as failure over closed relations, analytical redundancy | Four-valued symptoms; coverage gate (`effective_coverage/5`); `suspect_sensor/4`; sensor-check symptoms | Tests E, F, G, H; sensitivity σ ∈ {0,1,2,5} | Exact match, coverage, FP, FN | E 0.833 (coverage 0.833; incomplete cases answered `insufficient_evidence` rather than normal); F 0.833; G 1.000; H 1.000 (24 cases); σ 5: macro-F1 0.796–0.895, FP 44–121 | Noise model approved (D-01): σ is a synthetic perturbation relative to operating tolerances, so noisy-case results express robustness to that perturbation, not field performance; discuss the 8.15 limit (a removed fault variable can lead to "normal") | Answerable (synthetic perturbation) |
| RQ5 Abductive generation of plausible hypotheses | Parsimonious covering (Peng & Reggia 1990); eq. 34 | `abduction:abduce/3` | C1 vs C2; Test D (ambiguous); four exclusion-crossing pairs (`test_abduction.pl`) | Label-in-candidates; exact match | Label-in-candidates 0.820 (C1) → 0.920 (C2); Test D 1.000 with both alternatives kept; exact match drops 0.863 → 0.713 without evidence ranking; Test C 0.600 even in C5 (parsimony bias) | Analysis of Test C failures (G20) | Answerable |
| RQ6 Consistency-based rejection of inconsistent diagnoses | Reiter (1987); de Kleer & Williams (1987); eq. 35 | `consistency:conflicts/2`, `minimal_hitting_sets/3`, `consistent_diagnoses/3`, `reject/4` | C2 vs C3; worked case `hm_07`; unit tests | FN, FP, exact match; rejection reasons in traces | C2→C3: FN 30 → 24, FP 80 → 89, exact match 0.713 → 0.703; `hm_07` singletons rejected as `unexplained(...)` | The number of rejections per case is in the traces but **not tabulated**; consistency and abductive diagnoses coincide under the current component model (handover §5.6), which must be discussed | Partly answerable |
| RQ7 Defaults and exceptions without unsafe conclusions | Default logic (Reiter 1980; Poole 1988) | `defaults.pl` (d1, d2, d3, d5), safety rule in `apply_exceptions/6` and `discounted/4` | `test_defaults.pl` (32 tests incl. `safety_rule` for every governed symptom); C3 vs C4; Test A start-up cases | Tests; ablation metrics | Severe never lowered (tested); unrecognised regime triggers no exception (tested); C3→C4: exact match 0.703 → 0.730, FN 24 → 19 | Discussion of the d5 decision (dictionary 8.2) | Answerable |
| RQ8 Weighted evidence complementing logic | Certainty-factor / evidence-scoring literature; eqs. 30–31 | `evidence.pl`; engine ranking | C4 vs C5; weight sensitivity; `test_evidence.pl:evidence_never_creates` | Exact match, FP; candidate sets with and without evidence | Exact match 0.730 → 0.927, FP 82 → 7; candidate sets identical with evidence on and off (tested); equal weights give FP 48 at σ 0 | No calibration (G19); state that scores are not probabilities | Answerable |
| RQ9 Auditable explanation per diagnosis | Explanation facilities (MYCIN line of work) | `engine:build_trace/2`, `explain.pl`, `trace_sld.pl` | ER over all cases; handmade explanations | ER (eq. 42) | ER = 1.000 (structural completeness); human-readable explanations for 12 handmade cases; machine-readable traces for all 312 cases | Quality assessment beyond structure (G8) | Partly answerable |
| RQ10 Turning diagnoses into corrective-maintenance recommendations | Maintenance planning; safety constraints | `planner.pl` (24 actions, prerequisites, 9 safety constraints, priorities, verification) | Test J; broken-plan tests (`test_planner.pl`) | PV (eq. 43); action match | PV = 1.000; action match 0.934 | Independent validation of action appropriateness (G9); action match is circular | Partly answerable |
| RQ11 Expressiveness vs coverage vs time vs maintainability | Tractability of logic programs; ablation | Configurations C1–C7; option switches | Ablation; timing (50 runs per case); sensitivity | Coverage, metrics, CPU ms, inferences | Coverage 0.970 (C1) – 0.987 (C2–C7); C5 median 0.945 ms vs C7 0.769 ms (explanation ≈ 20 % of time); 18 749 inferences per case | Maintainability not measured (could use size of KB per class, effort to add a class); expressiveness discussion | Partly answerable |
| RQ12 Reproducibility and extensibility of the Prolog application | Software engineering; reproducible research | Seeds, locked SHA-256 gate, `run_all.pl`, tests, README | Second `run_all` (2026-12-04); checksum mismatch test; byte-identical dev regeneration | Identical outputs; test suite | All non-timing results reproduced exactly; gate stops on mismatch (exit 1); 241 tests pass | Extensibility not demonstrated (e.g. adding a fault class end to end); only one platform tested | Partly answerable |

## 2. Specific objectives

| # | Objective | Implementation / evidence | Status | Outstanding |
|---|---|---|---|---|
| 1 | Review steam-turbine architecture and operation | Dictionary §1 (reference machine only) | Not yet addressed | Report §2.1 with literature (G2) |
| 2 | Classify credible faults | `ontology.pl` `fault_class/3`; dictionary §2 | Done | Justify taxonomy from literature |
| 3 | Measurable variables and symptoms per fault | `variable/5`; `symptoms.pl` (28 symptoms); dictionary §3, §6 | Done | — |
| 4 | Engineering relationships for indicators | `indicators.pl`, `steam_props.pl`, `evidence.pl`, `abduction.pl`, `consistency.pl`, `experiments/metrics.pl`; 42 equation numbers implemented, 33 used in diagnosis, ranking or evaluation | Done | Eqs. 16–17 dictionary claim (G11) |
| 5 | Ontology / predicate vocabulary | `ontology.pl`, `signatures.pl`, `planner.pl`, `docs/PREDICATES.md` | Done | KR figure (G4) |
| 6 | First-order and Horn-clause encoding | Horn: `rules_deductive.pl`; FOL: prose and set notation only | Partial | FOL formulas (G17) |
| 7 | Strictly Prolog implementation | All code `.pl`; SWI-Prolog 10.1.5 | Done | — |
| 8 | Unification and SLD traces | `trace_sld.pl`; `results/traces/sld_hm_05.txt`, `sld_hm_07.txt` | Done | Trace figure |
| 9 | Deductive diagnosis | `fault_rule/5`; `test_rules.pl` | Done | — |
| 10 | Abductive diagnosis | `abduce/3`; `test_abduction.pl` | Done | — |
| 11 | Consistency-based diagnosis | `consistency.pl`; `test_consistency.pl` | Done | Discuss overlap with abduction |
| 12 | Explicit defaults and exceptions | `defaults.pl`; `test_defaults.pl` | Done | — |
| 13 | Evidence weighting without replacing entailment | `evidence.pl`; `evidence_never_creates` test | Done | Calibration statement (G19) |
| 14 | Explanation facility exposing rules and observations | `explain.pl`; traces | Done | Quality assessment (G8) |
| 15 | Corrective-maintenance rules linked to faults | `planner.pl`; `test_planner.pl` | Done | Engineering review (G9) |
| 16 | Document architecture and development process | README, `docs/`, `TEST_LOG.md`, `CHANGELOG.md`, handover | Partial | Development narrative (G15); architecture figure |
| 17 | Reproducible labelled dataset | `data/generator.pl`, three case files, `schema.md`, SHA-256 | Done | — |
| 18 | Test normal, single, multiple, ambiguous, incomplete, conflicting cases | Tests A–H | Done | — |
| 19 | Quantify diagnostic and reasoning performance | `results/` metrics and timing | Done | Per-class accuracy (G13) |
| 20 | Assess explanation quality and plan validity | ER, PV (structural), action match (circular) | Partial | G8, G9 |
| 21 | Evaluate expressiveness, coverage, tractability, reproducibility | Coverage, timing, inferences, reproducibility measured | Partial | Expressiveness and maintainability discussion |
| 22 | Discuss limitations and future extensions | Material in handover §11, gap analysis §2–4 | Not yet written | Report §6–7 |

## 3. Assessment criteria cross-check (framework §6.4–6.6)

| Criterion | Where the evidence is |
|---|---|
| Correct formal representation, logical validity | `signatures.pl` ↔ rule-clause agreement test; dictionary §6.3 semantics; G17 for the written FOL |
| Inference completeness; cuts | `findall/3` collection in `engine.pl`; `test_cuts.pl` |
| Defaults/exceptions | `test_defaults.pl`, C3 vs C4 |
| Abductive and consistency reasoning | `test_abduction.pl`, `test_consistency.pl`, C1–C3 |
| Explainability | Traces, ER, G8 |
| Conflict handling | `engine:rank/6`; `test_engine.pl:tie_flagged`, `safety_first`, `single_fault_mode_tied_top` |
| Expressiveness and tractability | Timing, inference counts, ablation; discussion pending |
| Physical plausibility, dimensional consistency | Design-point check; units in dictionary §3; G10 |
| Operating regimes | `applicable/2`, regime references, d1–d3, trip-test row |
| Modularity, strict Prolog, readability, predicate design | 17 modules plus `main.pl` in `src/`; `docs/PREDICATES.md` |
| Testing, documentation, reproducibility, error handling, traceability | 241 tests; README/USER_GUIDE; checksum gate; `diagnose/3` domain and existence errors (`test_engine.pl`); this file |
