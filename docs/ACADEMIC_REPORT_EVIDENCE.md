# Academic report evidence package

Technical source of truth for writing the MSc report. Prepared 2026-12-15 at the end of Phase 1.1 (branch `phase-1.1-audit-remediation`).

**How to read this document.**
- Every number has a source in brackets: a file, a result directory and the implementation revision that produced it.
- Markers: **[V]** verified result (produced by the code and checked) · **[A]** assumption (an engineering or design choice, not a measurement) · **[I]** proposed interpretation (for the report author to judge) · **[O]** outstanding research requirement.
- All data are **synthetic**. No result here measures industrial performance.

**Result revisions.**

| Directory | Revision | What changed |
|---|---|---|
| `results/` | `36ef594` (2026-12-04) | — |
| `results/v2/` | `55295eb` (Phase 1) | Adds per-class accuracy and the ambiguity-aware metrics |
| `results/v3/` | Phase 1.1 code at `b254c72` | Diagnostic metrics identical to v2 in every cell (`results/v3/strict_comparison_with_v2.csv`); plans and traces corrected; timing re-measured |

Cite diagnostic metrics from v2 or v3, and plans, traces and timing from v3.

**Controlling specification.** The original framework (`docs/reference/MSc_KRR_Mini_Project_15_Industrial_Steam_Turbine_Fault_Diagnosis_Framework.pdf`, 13 pp.) and the independent audit (`docs/reference/Turbine-Audit-Complete.docx`; a 61-page PDF edition was also supplied) were read in full on 2026-12-15. Requirement-by-requirement compliance is in `docs/ACADEMIC_REQUIREMENTS_MATRIX.md`, and the audit dispositions are in `docs/ESSENTIAL_AUDIT_REMEDIATION_REPORT.md` §6. The self-contained handover for the report-writing agent is `docs/REPORT_WRITING_HANDOVER.md`.

**Headline results (cite exactly; synthetic locked set, 300 cases; full system C5).**

| Measure | Value | Status |
|---|---|---|
| **Strict exact match (primary case-level metric, register D-13)** | **0.9233 (277/300)** | [V] Independently reproduced by the audit (§8) |
| Union-credit exact match (historical, secondary) | 0.9267 (278/300; the extra case is `lk_0200`) | [V] |
| **Strict exact match on simultaneous faults (Test C)** | **0.5667 (17/30)** | [V] 13 failures, all from subset-minimality (§17) |
| Macro-F1 / micro-F1 | 0.9588 / 0.9615 | [V] |
| Coverage; false alarms on 30 normal cases | 0.9867; 0 | [V] |
| ER (structural explanation completeness) / PV (structural plan validity) | 1.000 / 1.000 | [V] Structural only: **not** explanation quality and **not** engineering suitability |

**Phase 1 and Phase 1.1 results.**
- **Phase 1** (`55295eb`, `results/v2/`) produced every diagnostic result above.
- **Phase 1.1** (`b254c72` for the results code; this branch) corrected five software defects:
  - diagnostic metrics are identical in every cell;
  - plans for tied conclusions changed;
  - traces gained consistency-based provenance;
  - timing was re-measured.

  Phase 1.1 changed no rule, threshold, weight, ranking, data set or historical result.

---

## 1. Title, aim and objectives

Source: framework pp. 1 and 3–4 [V].

- **Title:** *Development of an Explainable Prolog-Based Expert System for Industrial Steam Turbine Fault Diagnosis and Corrective Maintenance Planning.*
- **Short title:** *Prolog-Based Intelligent Industrial Steam Turbine Fault Diagnosis and Maintenance Planning System.*
- **Aim (§1.6, verbatim):** *"To build and test an explainable Prolog expert system that uses logic-based knowledge and reasoning to diagnose industrial steam-turbine faults and recommend appropriate corrective maintenance actions."*
- **Objectives:** the 22 objectives of §1.8, quoted and mapped to evidence in `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` §4.
  - Met: 2–5, 7–15, 17–19.
  - Partly met: 6 (FOL formulas), 16 (development narrative), 20 (explanation quality and plan validity are structural only), 21 (expressiveness and maintainability).
  - Report tasks: 1 (turbine literature review) and 22 (limitations).

## 2. Research questions and implementation traceability

The twelve RQs (framework §1.7, pp. 3–4) are quoted verbatim with their evidence in `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` §3.

Answer status [V]:
- **Answerable:** RQ1, RQ3, RQ4, RQ5, RQ7, RQ8 (on synthetic data).
- **Partly answerable:** RQ2 (no comparative representation study), RQ6 (abductive and consistency candidate generation coincide by construction, AUD-02), RQ9 (structural completeness only), RQ10 (no engineering review), RQ11 (maintainability not measured), RQ12 (extensibility not demonstrated).

Framework §4.6 (p. 10) requires a table mapping every RQ to theoretical basis, implementation component, experiment, metric/result **and conclusion**. The conclusion column is a report task. The Phase 1.1 corrections strengthen RQ6, RQ9 and RQ10 without changing any result.

## 3. Architecture and module responsibilities

Layer → module mapping, data flow for one case and the main predicates: `docs/IMPLEMENTATION_HANDOVER.md` §3 [V].
- `src/`: 18 Prolog files, 17 modules plus `main.pl`.
- Result term: `result(Case, Status, Diagnoses, Ranked, Trace, Plan)` (`src/engine.pl`).
- Status values: `diagnosed`, `normal`, `insufficient_evidence`, `inconsistent_observations` (dictionary 8.6).
- Phase 1.1 additions: `steam_props:exhaust_state/3`; `planner:make_plan_for_diagnoses/5`, `plan_check_diagnoses/4`, `plan_items/2`; trace step `consistency_diagnoses`.
- Figure needed [O]: layered architecture diagram (gap G4).

## 4. Fault taxonomy and observation variables

- **Faults:** 13 classes, F_V … F_O plus F_N, each tied to a component (`src/ontology.pl` `fault_class/3`; dictionary §2) [V].
- **Variables:** 25 observation variables (`variable/5`), 23 of them core variables for observation coverage κ (`core_variable/1`, dictionary §4.7). Kinds are measured or calculated upstream; units are in dictionary §3 [V].
- **Flags:** three-valued; a missing flag is unknown, not false (dictionary §3) [V].
- **Reference machine:** 24 MW, 3000 rpm, 60 bar(a)/480 °C inlet, 8 kPa(a) exhaust, 24 kg/s (dictionary §1) [A].

## 5. Mathematical equation inventory

Source: `docs/EQUATION_AUDIT.md` (Phase 1) [V].

| Count | Value | Convention |
|---|---|---|
| Numbered equations | 55 | Framework 1–43, project additions 44–55 |
| Implemented equations | 43 | Evaluated by the code (diagnosis, ranking or evaluation) |
| Mathematically distinct formulations | 46 | Equations with the same formula counted once |
| Engineering and computationally meaningful applications | 32 | Diagnosis 11 + pre-processing 7 + evidence ranking 3 + evaluation 11; a general form used only through a numbered application (eq. 27) not counted again |

**Against the framework (§2.4, p. 5):** "at least 25 meaningful equations; 35–45 are recommended". 32 meets the minimum but is below the recommended range under this strict convention. Formal KRR definitions that are genuinely used could be numbered and counted transparently in the report: band classification, refutation, set exclusion, covering, hitting set, set-based E(H), borderline e_i and the ranking order. Equations must not be added only to raise the count. **Eq. 36 "Accuracy" is defined per class** (one-vs-rest, p. 7); the per-class values are in §16, beside the case-level strict exact match.

Notes for the report:
- Eqs. 19, 20 and 26 are ratios on interval scales (Celsius, gauge pressure) and are display-only (G29) [V].
- Eq. 28 is implemented but never called [V].
- Eqs. 32–33 (Bayesian) are report-only, by design [V].
- **Counting conventions (AUD-17).** The totals depend on convention. The independent audit counts 42 *separately classified* implemented entries: eqs. 4 and 6 express one relation, counted once through an equivalent implementation. The project reports 43. The audit verified the 46 and 32 under the stated conventions and notes that other equivalence conventions give different totals (audit §6, p. 6). The report should publish the conventions next to every count [V].
- **Phase 1.1 domain conditions:** eq. 1 is defined for P_ex > 0 (dictionary 8.22); eq. 45 is used only for 0 ≤ x_s ≤ 1 (dictionary 8.23). Steam-table values are unchanged and not independently validated against IAPWS-IF97 (G28) [O].

## 6. Knowledge representation

- Universal knowledge is facts and rules:
  - `ontology.pl`, `thresholds.pl` (28 limit rows with four-band semantics, dictionary §4.0);
  - `signatures.pl`: 24 mechanism groups, 57 cause roles (primary or supporting), 6 exclusions; dictionary §6.
- Case knowledge is case facts (`case_db.pl`; `data/schema.md`).
- The qualitative layer has 28 symptoms with statuses `present(warn|severe)`, `borderline`, `absent`, `unknown`, `transient`, `expected`, or *not evaluated* (`symptoms.pl`; dictionary §4.8, 8.1). Counts verified by Prolog query, 2026-12-15 [V].
- Missing is not false: an absent `obs/3` is unknown, and negation as failure is used only over closed relations (SPEC 4.2) [V].
- First-order logic formulation for the report [O] (G17).

## 7. Deductive, abductive and consistency-based reasoning

- **Deductive:** 24 Horn clauses, one per mechanism group (`rules_deductive.pl`). A clause fires when every symptom of its group is present and no exclusion is present (dictionary 6.3 rule 1) [V].
- **Abductive:** subset-minimal fault sets H, with |H| ≤ 3, that cover every present symptom, contain no refuted fault and pass set-level exclusion (`abduction.pl`; dictionary §5.7, 6.3 rule 4) [V].
- **Consistency-based:** weak "ok" model. Each present symptom s gives the conflict {component(f) | causes(f, s)}. Diagnoses are the hitting sets of the minimal conflicts, filtered by refutation and set exclusion. Candidates from other modes that leave a symptom unexplained, contain a refuted fault or fail exclusion are rejected (`consistency.pl`; dictionary 8.8) [V].

**Relation between the abductive and consistency modes [I, for the report].** Each fault is one component (component-per-fault model), and the conflict of a present symptom is exactly the set of faults that cause it. A set H covers every present symptom if and only if it hits every conflict. Both modes then filter with the same fault model, refutation and set exclusion, and keep the subset-minimal sets. So under the default multi-fault configuration the two modes generate **the same candidate sets** (recorded in register D-11). They are not two independent sources of evidence. This is verified empirically: the candidate sets are identical in 300 of 300 locked cases with multi-fault on, and differ in 61 of 300 with multi-fault off. These are the independent audit's figures (AUD-02, audit §5 and App. C), reproduced read-only on the Phase 1.1 code on 2026-12-15.

Their operational roles differ:
- abduction *generates* explanations from the causal model;
- the consistency mode *rejects* candidates from any mode that contradict the observations. Measured effect C2 → C3, on strict exact match: 0.6433 → 0.7000; FN 30 → 24 (`results/v3/headline_metrics.csv`, `ablation.csv`) [V].
- With `multi_fault(off)` they differ by construction (dictionary 8.9, register D-12): abduction keeps unrefuted singletons that cause *some* present symptom, while the cover test of the consistency mode is switched off.

Phase 1.1 added the consistency diagnoses to the trace, so a consistency-only derivation is now explainable (dictionary 8.26). This does not create a difference that the reasoning does not have.

## 8. Defaults, exceptions and conflict resolution

- **Defaults:** d1 (scaled references; trace only), d2 (critical-speed band → `transient`), d3 (no vacuum at start-up → `expected`), d5 (sensor trust) (`defaults.pl`; SPEC 3.5; dictionary 8.1–8.5, 8.16) [V].
- **Safety rule:** an exception never lowers a severe symptom. A physically impossible reading is not a measurement (dictionary 8.2). Tested for every governed symptom (`tests/test_defaults.pl`) [V].
- **Conflict resolution:** inconsistent candidates are removed; then candidates are ordered by safety class (a primary severe symptom of F_O, F_D or F_L), then size, then relative confidence. Ties are kept and flagged `ambiguous` (`engine:rank/6`; SPEC 4.5; dictionary 8.19) [V].
- **Ablation C3 → C4 (defaults on):** strict exact match 0.7000 → 0.7267 (`results/v3/headline_metrics.csv`) [V].

## 9. Evidence weighting and ranking

- Eq. 51 is defined from the normal edge and the warn limit; E(H) is set-based; borderline evidence is capped at the supporting weight; default weights are 1.0 primary and 0.5 supporting (dictionary 8.7, 8.18) [A/V].
- **Relative confidence C(H) = E(H)/ΣE is a heuristic evidence score normalised over the candidates of one case. It is not a calibrated probability.** No calibration was done (G19) [V]. The explanation text says "not a probability".
- Evidence ranks candidates and never creates or removes one; this is tested (`tests/test_evidence.pl:evidence_never_creates`) [V].
- **Ranking precedence (AUD-13).** Candidates are ordered by safety class, then set size, then relative confidence. A lower-ranked candidate can therefore carry a *higher* confidence value. In four locked cases the lower-ranked F_T alternative scored higher than the concluded set: `lk_0189` 0.5772 vs 0.4228, `lk_0197` 0.5455 vs 0.4545, `lk_0204` 0.5301 vs 0.4699, `lk_0251` 0.5544 vs 0.4456. In `lk_0124` they were equal at 0.5000 (audit §7, p. 8). The report must not read the confidence value as the reason for the conclusion [V].
- **Ablation C4 → C5:**
  - strict exact match 0.7267 → 0.9233;
  - ambiguity rate 0.2067 → 0.0033;
  - FP 82 → 7 (`results/v3/headline_metrics.csv`, `ablation.csv`) [V].

## 10. Explanation generation

- A machine-readable trace of `step/2` terms is built in `engine:build_trace/2`; plain English is produced by `explain.pl` [V].
- Completeness check: every concluded fault must be derived by a fired rule, an abductive candidate or (since Phase 1.1) a consistency-based diagnosis, and there must be a conclusion step and a plan step (`explain:explanation_complete/1`). It is tested for every mode combination (`tests/test_explain.pl`, `explain_provenance`) [V].
- ER = 1.000 for C1–C6 (`results/v3/ablation.csv`) [V]. ER is **structural** completeness, not a quality assessment (G8) [O].
- **SLD tracer:** `trace_sld.pl` is a **restricted educational tracer**. It interprets clauses of five modules, records the selected goal, clause, unifier and resolvent, and calls other goals (including `findall/3`) directly. It is not a complete formal proof engine. As the independent audit notes (AUD-11, audit §5): the recorded unifier lists argument differences, so it can miss variable-sharing relationships in the most general unifier; the recorded resolvent is the local clause body, so it omits the outstanding goals of the full resolvent; and execution beyond the depth limit is delegated to native Prolog. Its solutions agree with direct execution on the tested goals (`tests/test_cuts.pl:solve_traced`) [V].
- The text traces `results/traces/sld_hm_05.txt` and `sld_hm_07.txt` contain memory-dependent Prolog variable names, so they are not byte-reproducible (AUD-18, G31) [V].

## 11. Corrective maintenance planning

- **Planner content:** 24 actions (an inspect and a correct action per fault class), prerequisites, 9 safety constraints, 4 priority levels, and verification readings (`planner.pl`; dictionary 8.11) [V].
- **Plan validity (PV):** structural validation (SPEC 7; since Phase 1.1 it also rejects malformed priorities, items, prerequisites and verifications, dictionary 8.25). PV = 1.000 for C1–C7 (`results/v3/ablation.csv`) [V].
- **Action match** (C5 0.9344) is circular, because expected actions come from the same table (`docs/METRICS_AUDIT.md` §2) [V].
- **Ambiguous conclusions (Phase 1.1, dictionary 8.24)** [V]:
  - plan items are given only for faults common to every hypothesis;
  - the other faults' inspections are listed as discriminating actions, with the measurements that would resolve the ambiguity;
  - their corrective actions are conditional on each hypothesis;
  - a safety hold applies until a hypothesis is confirmed.
  - Under C5 this concerns 3 of 420 original cases (`dev_0028`, `dev_0078`, `lk_0200`).
- All recommendations are **advisory decision support**, not authorised maintenance instructions. They have not been reviewed by a turbine engineer (G9, AUD-04 engineering part) [O].

## 12. Dataset construction and provenance

- **Files:** 18 handmade cases (12 original, plus 6 demonstration cases `hm_11`–`hm_16` that are not evaluation data), 108 development cases (seed 20261204) and 300 locked cases (seed 91517), all generator version `gen-1.0`. Locked SHA-256 `fb352ef7…9082` (`VERSION`; `data/schema.md`) [V].
- **Locked distribution:**
  - tests A 30, B 144, C 30, D 20, E 24, F 24, G 16, H 12;
  - regimes full load 100, part load 98, start-up 48, shutdown 41, trip test 13 (Prolog count, 2026-12-15);
  - detail in `docs/IMPLEMENTATION_HANDOVER.md` §7.2 [V].
- **Generation:** the generator applies one mechanism per fault, supporting effects with probability 0.6, coupled recomputation, tolerance-scaled noise, deliberate sensor breaks and missingness (dictionary §7, 8.12–8.17; `data/generator.pl`) [V].
- **Data-set properties to state** [V]:
  - the F_D supporting T_in effect lies in the warn band (11 locked cases; dictionary 8.20, D-02);
  - mechanism balance within Test B is uneven (handover §7.2).

## 13. Experimental methodology

- **Configurations:** C1 deductive; C2 + abductive; C3 + consistency; C4 + defaults; C5 + evidence (full system); C6 = C5 single-fault; C7 = C5 without explanation (`experiments/configs.pl`) [V].
- **Metrics:** strict ambiguity-aware exact match (primary), union-credit exact match (secondary), per-class precision, recall, F1 and accuracy, macro- and micro-F1, Hamming loss, coverage, ambiguity and abstention rates, ER, PV, action match, CPU time (median of 50 runs) and inferences (`experiments/metrics.pl`; `docs/METRICS_AUDIT.md`; register D-13, D-14) [V].
- **Sensitivity:** noise σ ∈ {0, 1, 2, 5} × threshold scale k ∈ {0.8, …, 1.2} × weights {1/0.5, 1/1, 1/0.25}, on noise variants of the locked plants (`results/v3/sensitivity.csv`) [V].
- **Protocol:** tuning only on the development set; the locked set was generated once, is checksummed, and `run_all` refuses to run on a mismatch (SPEC 0) [V]. The exposure of the evaluation design before locking is discussed in §21.

## 14. Results across the seven configurations

Source: `results/v3/headline_metrics.csv`, identical to v2 [V].

| Config | Strict exact match | Union-credit exact match | Macro-F1 | Micro-F1 | Coverage | Ambiguity rate | Label in candidates |
|---|---|---|---|---|---|---|---|
| C1 | 0.7933 | 0.8633 | 0.9207 | 0.9210 | 0.9700 | 0.1067 | 0.8200 |
| C2 | 0.6433 | 0.7133 | 0.8447 | 0.8509 | 0.9867 | 0.2733 | 0.9200 |
| C3 | 0.7000 | 0.7033 | 0.8439 | 0.8499 | 0.9867 | 0.2000 | 0.8967 |
| C4 | 0.7267 | 0.7300 | 0.8585 | 0.8655 | 0.9867 | 0.2067 | 0.9233 |
| C5 | **0.9233** | 0.9267 | 0.9588 | 0.9615 | 0.9867 | 0.0033 | 0.9233 |
| C6 | 0.8500 | 0.8533 | 0.9152 | 0.9173 | 0.9867 | 0.0033 | 0.8533 |
| C7 | 0.9233 | 0.9267 | 0.9588 | 0.9615 | 0.9867 | 0.0033 | 0.9233 |

FP / FN (C1–C7): 18/35, 80/30, 89/24, 82/19, 7/19, 3/50, 7/19. ER 1 (C7: not applicable). PV 1 throughout (`results/v3/ablation.csv`).

Reasoning time (`results/v3/timing.csv`, median per case of 50 runs, Phase 1.1 code):
- C5: 0.969 ms and 18,855 inferences;
- C7: 0.788 ms and 15,074 inferences.

The v2 values were 0.944 ms / 18,749 and 0.770 ms / 15,034. Timing depends on the machine (macOS 15.1, Apple silicon) [V].

## 15. Strict and historical exact match

- **Strict exact match is primary [V]** (approved, register D-13): a tie counts as incorrect. Union credit, which counts the union of tied sets, is secondary and retained for continuity.
- **The difference matters most for C1** (0.7933 vs 0.8633): union credit flattered the deductive baseline (`docs/METRICS_AUDIT.md` §4, §7).
- **For C5 the difference is one case**, `lk_0200` [V].

## 16. Per-class and per-scenario performance

**Per class, C5** (`results/v3/metrics_c5.csv`) [V]:

| Class | Recall | F1 |
|---|---|---|
| F_V | 0.85 | 0.9189 |
| F_B | 0.9286 | 0.963 |
| F_L | 0.9643 | 0.9643 |
| F_S | 0.8889 | 0.9412 |
| F_G | 0.8636 | 0.9268 |
| F_R | 0.8571 | 0.9231 |
| F_C | 1.0 | 1.0 |
| F_E | 1.0 | 0.9836 |
| F_T | 0.92 | 0.9583 |
| F_D | 1.0 | 0.9756 |
| F_I | 1.0 | 0.9783 |
| F_O | 0.9412 | 0.9697 |
| F_N | 0.9615 | 0.9615 |

Per-class accuracy is ≥ 0.9867 for every class. It is dominated by true negatives, so F1 is the informative per-class measure (`docs/METRICS_AUDIT.md` §7).

**Per scenario, C5** (`results/v3/by_test.csv`, `ambiguity_by_test.csv`) [V]:

| Test | Scenario | n | Strict exact match | Coverage |
|---|---|---|---|---|
| A | Normal | 30 | 1.000 | 1.000 |
| B | Single | 144 | 0.9861 | 1.000 |
| C | Multiple | 30 | 0.5667 | 1.000 |
| D | Ambiguous | 20 | 1.000 (both alternatives kept) | 1.000 |
| E | Incomplete | 24 | 0.8333 | 0.8333 (4 `insufficient_evidence`, never "normal") |
| F | Noisy σ = 5 | 24 | 0.8333 | 1.000 |
| G | Conflicting | 16 | 1.000 | 1.000 |
| H | Instrument (24 incl. B's F_I) | 24 | 1.000 | 1.000 |

No false alarm occurred on the 30 normal cases (`results/v3/false_alarms.csv`).

## 17. Multiple-fault failure analysis

- **13 strict failures in Test C** (strict exact match **0.5667**, 17 of 30). Each one is a subset-minimal, logically sufficient explanation that omits a fault whose primary mechanism is fully present (`docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §3–§4, §7; dictionary 8.21) [V].
- **The cause is subset-minimality combined with supporting causation** [V]. None of the failures is caused by missing data, a rule error or an exclusion error.
- **The engine, signatures, weights and ranking were not changed** to improve these results (Phase 1 decision 4; Phase 1.1 brief). This is verified: no conclusion or ranking changed in Phase 1.1 (`docs/ESSENTIAL_AUDIT_REMEDIATION_REPORT.md` §5.3) [V].
- **Report framing [I]:** this is an important research finding about parsimonious covering. *Logical sufficiency is not diagnostic completeness.* Possible remedies such as primary-cover minimality, evidence-aware parsimony or cost-based abduction are future work, and would need a new development study and a new locked set (`MULTI_FAULT_FAILURE_ANALYSIS.md` §6).

## 18. Noise sensitivity and ablation

**Ablation:** see §14 and the per-step effects in §7–§9 [V].

**Sensitivity** (`results/v3/sensitivity.csv`; ranges over threshold scales and weight schemes) [V]:

| Noise σ | Macro-F1 | Strict exact match | FP |
|---|---|---|---|
| 0 | 0.894–0.972 | 0.773–0.943 | 0–53 |
| 1 | 0.889–0.969 | 0.770–0.940 | 1–53 |
| 2 | 0.892–0.965 | 0.777–0.933 | 2–52 |
| 5 | 0.796–0.895 | 0.600–0.787 | 44–121 |

Equal weights (1/1) produce ties and more false positives (gap analysis §2).

**Noise model [V/A]:** tolerance-scaled (register D-01, dictionary 8.17). σ is a synthetic perturbation relative to operating tolerances, not a sensor-error percentage. Under the SPEC's reference-value model, development-set C5 exact match is 0.713 / 0.463 / 0.120 at σ = 1 / 2 / 5 (`docs/NOISE_MODEL_REVIEW.md`).

## 19. Software verification and independent audit evidence

- **Tests:** 307 tests + 1,210 sub-tests, all passing at the end of Phase 1.1 (`tests/run_tests.pl`). Failures during development and their fixes are in `docs/TEST_LOG.md` [V].
- **Reproducibility:**
  - locked-set checksum gate;
  - byte-identical regeneration of the development and locked sets;
  - historical results reproduced field by field (`results/repro_20261214/`);
  - behaviour and component fingerprints (`docs/validation/`, `results/validation/`) [V].
- **Independent audit (Codex, of `55295eb`):** five defects reproduced and corrected (AUD-04, -06, -08, -09, -10). The disposition of all twenty findings is in `docs/ESSENTIAL_AUDIT_REMEDIATION_REPORT.md` §6 [V]. The audit text is in `docs/reference/`. Its verdict is "proceed to Phase 2 with specified conditions": 20 findings, 0 critical, 6 high, 10 medium, 3 low, 1 informational (audit §1, p. 1). Its Phase 2 conditions are honoured (audit §13, p. 16): strict 92.3 % as the primary headline result, 56.7 % multi-fault reported prominently, the equivalence of abductive and consistency candidates explained, validity claims qualified, and defects corrected in a separate revision.
- **Verification versus validation:** software verification is substantially done. Engineering validation is not (`docs/TECHNICAL_VALIDATION_REPORT.md` §1, §5) [V].

## 20. Research contributions supported by the evidence [I]

1. A strictly Prolog expert system that integrates deductive, abductive and consistency-based diagnosis with defaults and a non-probabilistic evidence ranking, evaluated by ablation (§7–§9, §14).
2. Four-valued qualitative abstraction with explicit missing-data semantics (missing ≠ false) and a coverage gate. Incomplete cases are answered "insufficient evidence" rather than "normal" (§6, §16 Test E).
3. Sensor-trust reasoning with analytical redundancy (power residual, redundant probes, physical ranges); Tests G and H reach 1.000 on synthetic data (§16).
4. Auditable explanations with provenance for every reasoning mode, and advisory plans that keep alternative hypotheses distinct (§10–§11).
5. An empirical characterisation of parsimonious covering in multiple-fault diagnosis: logical sufficiency versus diagnostic completeness (§17).
6. A reproducibility protocol for a synthetic evaluation: locked set, checksums, fingerprints, separate result revisions (§19).

## 21. Engineering and methodological limitations

- **Synthetic data only**; there is no independently measured plant data [V].
- **The generator and the knowledge base share assumptions** (dictionary §6–§8). High agreement is therefore expected and is not independent validation (gap analysis §3) [V].
- **Pre-lock exposure.** Dictionary 8.17–8.19 were changed after inspecting development-set results, before locking. The evaluation design and generator were known to the developer when the locked set was generated, so the locked set is a held-out *sample*, not an independent test of the design. The extent of this exposure cannot be quantified [I].
- **The F_D inlet-temperature discrepancy** (dictionary 8.20) [V]:
  - 11 locked cases carry an unintended present symptom;
  - correctness metrics are unaffected;
  - confidence values and candidate lists are affected in 5 cases.
  - **Sensitivity probes (audit §7 p. 8 and App. F p. 29) [V, audit]:** changing only T_in on isolated in-memory copies, `lk_0189` changes from F_D to F_R at 466, 467.5, 469.9, 469.99, 470, 471 and 480 °C (it stays F_D at 465 °C). `lk_0204` gains a tied {F_L, F_R} alternative at 470, 471 and 480 °C. The other 9 cases are unchanged. These are local effects with all other measurements held fixed; they do not simulate a regenerated plant. The original locked results stand. Causal claims about F_D should be qualified accordingly (AUD-07).
- **Noise model:** a synthetic perturbation, not a sensor-accuracy model (§18) [V].
- **Thresholds:** 26 of 28 limit rows are engineering assumptions; 2 come from standards (`docs/TECHNICAL_VALIDATION_REPORT.md` §5) [V].
- **Physical modelling:** the valve-flow model is a liquid-sizing proxy; the steam tables are small, interpolated and not validated against IAPWS-IF97 (G28) [V].
- **Structural measures only:** ER and PV are structural; action match is circular (§10–§11) [V].
- **Software limitations recorded in Phase 1.1** [V]:
  - input-schema validation is limited (AUD-16);
  - the historical comparator tolerates appended rows (AUD-15; a strict comparator was used for Phase 1.1 verification);
  - SLD text traces contain memory-dependent variable names (AUD-18).
- **Statistics:** no confidence intervals; some strata are small (gap analysis §3) [V].

## 22. Outstanding literature and engineering validation

**[O]:**
- 70–90 sources, at least 60 % recent (framework §1.9); 23 verified references so far (`docs/literature/`);
- the research-gap table (G3);
- threshold sources and a per-proposition knowledge-acquisition table (G6, G7);
- engineering review of fault effects, signatures and maintenance actions (G9, G10; AUD-04, AUD-05);
- an IAPWS-IF97 check (G28);
- an explanation-quality assessment (G8);
- framework compliance verification (AUD-20).

**Decision status:**
- Current approved decisions are those marked "Approved" or "Phase 1.1" in `docs/SPEC_DEVIATION_REGISTER.md`.
- Superseded decisions are recorded where they were replaced. Examples: the equation count 33 → 32 (`docs/EQUATION_AUDIT.md`); union-credit → strict exact match as primary (D-13); the noise model described as a "sensor-error percentage" → a synthetic perturbation (D-01).

## 23. Required figures, tables and appendices

These are the framework's own lists (§6.2, §6.3, appendices A–K, pp. 11–13). Status and sources for each are in `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` §9 and §11.
- **Figures (10, none produced yet) [O]:** steam-turbine functional architecture; fault taxonomy; observation-to-diagnosis workflow; knowledge-representation model; Prolog architecture; inference trace; explanation workflow; experimental protocol; confusion matrix or performance plot; final diagnosis-to-maintenance decision chain. "Use LaTeX/TikZ for conceptual diagrams where appropriate and ensure no figure is clipped" (p. 11).
- **Tables (16):**
  - Ready from repository evidence: fault taxonomy; variable dictionary; mathematical-model table; predicate catalogue; rule catalogue; dataset schema; case distribution; confusion matrix; performance metrics; ablation results.
  - To assemble: test matrix; RQ traceability (conclusion column); maintenance-plan validation (structural only).
  - Not yet possible: literature synthesis; knowledge-source traceability; explanation-quality assessment.
- **Generated LaTeX tables:** `results/v3/headline_metrics.tex`, `ablation.tex`, `by_test.tex`, `metrics_c5.tex`, `confusion_c5.tex`, `sensitivity.tex`, `timing.tex`.
- **Appendices A–K:** A predicate reference; B suggested queries; C variable and threshold dictionary; D extended mathematical formulation; E knowledge-base specification; F validation and test cases; G dataset documentation; H software traceability matrix; I supplementary results; J complete Prolog source code; K final submission checklist.

## 24. Reproducibility

Environment: SWI-Prolog 10.1.5 (arm64-darwin), macOS 15.1, Visual Studio Code with the Claude Code extension (`VERSION`; `docs/validation/environment_*.txt`) [V].

Commands (`README.md`):

```sh
swipl -g run_tests -t halt tests/run_tests.pl
swipl -g "run_all('results/v3x', [])" -t halt experiments/run_all.pl
swipl -g "strict_compare('results/v3', 'results/v3x')" -t halt experiments/strict_compare.pl
swipl -g "components(Tag)" -t halt experiments/component_fingerprints.pl
```

The second command writes to a new directory. Existing result directories are protected from overwriting.

Seeds: development 20261204, locked 91517; noise and structure seeds are per case (dictionary §7).

Phase 1.1 commits are listed in `docs/CHANGELOG.md`.

## 25. Mapping to the framework's seven sections

The report follows the framework's section structure exactly (pp. 3–11). The executive summary and contents come before Section 1 (pp. 2 and 12). The executive summary must be 200–300 words covering elements (i)–(ix) of p. 2, and must not claim unmeasured results.

| Report section (framework title) | Pages | Evidence in this package |
|---|---|---|
| 1 Introduction (1.1–1.9) | 3–4 | §1, §2, §20; literature brief |
| 2 Theoretical Foundation and Knowledge Representation (2.1–2.6) | 4–7 | §4–§10, §17 |
| 3 Design and Development of the Prolog Expert System (3.1–3.8) | 8–9 | §3, §6–§11 |
| 4 Dataset, Experimental Methodology and Evaluation (4.1–4.6) | 9–10 | §12–§18 |
| 5 Expert-System Software Development, Documentation and Reproducibility (5.1–5.5) | 10 | §19, §24 |
| 6 Assessment Framework and Research Deliverables (6.1–6.6) | 10–11 | §23; assessment against §6.4–6.6 [I]: `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` §1, §9.4 |
| 7 Conclusion and Final Project Specification | 11 | §2, §20–§22 |
| Appendices A–K | 11–13 | §23 |
