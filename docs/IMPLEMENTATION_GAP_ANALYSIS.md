# Implementation gap analysis

Audit date 2026-12-14, commit `8cce2d3`; status updated at the end of the technical-validation phase (§0). Compares the repository with the *MSc KRR Mini-Project 15 Framework* ("the framework"). Evidence and status definitions are in `docs/IMPLEMENTATION_HANDOVER.md` §2. This file lists only what is missing or weak, and what to do about it.

Priority: **Critical** = the submission cannot pass without it · **High** = an assessed requirement is visibly weak · **Medium** = should be done for a strong submission · **Low** = polish.

No application code was changed during the original audit.

## 000. Implementation freeze and academic handover (2026-12-15)

The software implementation is frozen; see `docs/IMPLEMENTATION_FREEZE.md`. Against the original framework, the remaining gaps are **academic tasks**, not software defects. They are listed requirement by requirement in `docs/ACADEMIC_REQUIREMENTS_MATRIX.md`:
- the seven-section report and executive summary (G1);
- 47–67 further sources with the framework's area distribution, at least 60 % recent peer-reviewed where the topic permits, EndNote and APA 7 (G2);
- the research-gap table (G3);
- 10 figures in LaTeX/TikZ (G4);
- threshold sources and the per-proposition knowledge-acquisition table (G6, G7);
- explanation-quality and plan-validation assessments (G8, G9);
- engineering review (G10);
- FR/NFR and user roles (G16);
- FOL formulas (G17);
- the Prolog-feature write-up (G18);
- the development-procedure narrative (§5.2);
- the IAPWS-IF97 check (G28).

New gap found against the framework:

| ID | Gap | Status |
|---|---|---|
| G41 | Framework §2.4 recommends 35–45 meaningful equations; the strict count is 32 (minimum of 25 met) | Report task: number and count the formal KRR definitions actually used, with the convention stated; do not inflate (matrix §5, §12) |

## 00. Status update at the end of Phase 1.1 (2026-12-15)

Phase 1.1 corrected five defects found by the independent audit of `55295eb`. No rule, threshold, weight, ranking or data set changed; no diagnostic metric changed (`docs/ESSENTIAL_AUDIT_REMEDIATION_REPORT.md`).

| ID | Gap | Status after Phase 1.1 | Evidence |
|---|---|---|---|
| G32 (AUD-06) | Indicator domain error: P_ex = 0 ended the diagnosis | **Resolved** | Dictionary 8.22; `tests/test_numeric_domain.pl` |
| G33 (AUD-08) | Negative vapour quality accepted in eq. 45 | **Resolved** | Dictionary 8.23; `steam_props:exhaust_state/3` |
| G34 (AUD-04) | Plan validator accepted unknown priorities and malformed items | **Resolved (structural)**; engineering review still open (G9) | Dictionary 8.25 |
| G35 (AUD-09) | Consistency-only explanations incomplete | **Resolved** | Dictionary 8.26 |
| G36 (AUD-10) | Tied hypotheses planned as simultaneous faults | **Resolved** | Dictionary 8.24; `alternative_plan/5` |
| G37 (AUD-15) | Historical comparator tolerates appended rows | Open (future work); not relied on in Phase 1.1 | `experiments/strict_compare.pl` used instead |
| G38 (AUD-16) | Input schema validation (duplicates, types, partial imports) | Open (future work) | `case_db:load_cases/1` rejects unknown fact types only |
| G31 (AUD-18) | SLD text traces not byte-reproducible | Open (future work) | Term comparisons use `numbervars/3` |
| G39 | Audit text and framework document not in the repository | **Resolved (2026-12-15):** both are in `docs/reference/`; audit dispositions reconciled; framework compliance in `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` | — |
| G40 (AUD-06 residual) | A malformed, non-numeric reading (e.g. `p_ex = abc`) raises `type_error` and stops the diagnosis | Open (future work, with AUD-16); no data-set case is affected | Probe of 2026-12-15 |

Unchanged and still open: G1 (report), G2/G3 (literature, research-gap table), G4 (figures), G6/G7 (threshold sources, knowledge-acquisition table), G8–G10 (explanation quality, plan and engineering validation), G16–G18, G19 (calibration, documented as a limitation), G22, G28, G29, G30 (multi-fault limitation, preserved).

## 0. Status update at the end of the technical-validation phase (2026-12-14)

The tables in §1–§5 are the baseline audit at commit `8cce2d3` and are kept as the record. This section shows what the validation phase resolved and what it found. Details: `docs/TECHNICAL_VALIDATION_REPORT.md`.

| ID | Gap | New status | Evidence |
|---|---|---|---|
| G1 | Research report | Open (outside this phase) | — |
| G2, G3 | Literature (70–90 sources), research-gap table | Open | — |
| G4 | Figures | Open | — |
| G5 | Noise model | **Resolved (approved 2026-12-14)** | Tolerance model retained and documented as deviation D-01 (`docs/SPEC_DEVIATION_REGISTER.md`, dictionary 8.17) |
| G6, G7 | Threshold sources; per-proposition knowledge-acquisition table | Open (depend on G2) | — |
| G8 | Explanation-quality assessment | Open | ER remains a structural measure |
| G9 | Independent plan validation | Open | The circularity of action match is documented (`docs/METRICS_AUDIT.md` §2) |
| G10 | Engineering validation of the fault-effect model | Open | — |
| G11 | Eqs. 16–17 documentation | **Resolved** | Dictionary v0.4.1 |
| G12 | Tests for the evaluation predicates | **Resolved** | `tests/test_metrics.pl` (18 tests); no metric defect found |
| G13 | Per-class accuracy | **Resolved** | `metrics:per_class_ext/2`; `results/v2/metrics_c5.csv` |
| G14 | Worked example for every class | **Resolved** | `hm_11`–`hm_16`; `USER_GUIDE.md` |
| G15 | Development narrative and traceability | Partly resolved | `docs/RESEARCH_TRACEABILITY.md`, `docs/CHANGELOG.md`; the narrative is still to be written for the report |
| G16, G17, G18 | Requirements specification, FOL formulas, write-up of the Prolog features | Open (report tasks) | — |
| G19 | Evidence calibration | Open; limitation documented | — |
| G20 | Multiple-fault failure analysis | **Analysis done**; the limitation remains | `docs/MULTI_FAULT_FAILURE_ANALYSIS.md`: all 13 failures come from subset-minimality with overlapping supporting causes |
| G21 | Predicate reference | Improved | `docs/PREDICATES.md`: 188 predicates |
| G22 | Expected status per test case | Open | — |
| G23 | Editor/IDE | **Resolved** | `VERSION` |
| G24 | Required tables | Partly resolved | Equation classification, metric definitions and ambiguity tables added |
| G25 | Empty docs/archive folder | **Resolved** | Confirmed empty, untracked and absent from history; removed (approved) |

New gaps found in the validation phase:

| ID | Gap | Evidence | Recommended action | Priority |
|---|---|---|---|---|
| G26 | Dictionary 8.12 vs generator: the F_D supporting T_in effect lies in the warn band | `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §5; 11 locked cases | **Resolved for this version (approved):** dictionary corrected (8.12, 8.20), deviation D-02; generator and data unchanged. Future data-set version: borderline-band effect (dictionary 8.20) | Low (residual) |
| G27 | Union-credit exact match overstated the deductive baseline (C1: 0.863 union credit vs 0.793 strict) | `docs/METRICS_AUDIT.md` §4, §7 | **Resolved (approved):** strict exact match is the primary metric, union credit the secondary, both for every configuration (`results/v2/headline_metrics.csv`), deviation D-13 | — |
| G28 | Steam tables not validated against IAPWS-IF97 reference values | `docs/EQUATION_AUDIT.md` §3.2 (internal hold-out only) | Compare the typed table values with the IAPWS-IF97 verification values or an independent implementation | Medium |
| G29 | Eqs. 19, 20, 26 are ratios on interval scales (Celsius, gauge pressure) | `docs/EQUATION_AUDIT.md` §3.1 | Present them as display indices or as differences in the report | Medium |
| G30 | Parsimony bias in multiple-fault diagnosis (design limitation) | `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §4, §7; dictionary 8.21 | Documented as logical sufficiency without diagnostic completeness (13 strict failures); engine preserved (approved). Discuss in the report; improvements are future work needing a new locked set | Medium |
| G31 | SLD trace files are not byte-reproducible (internal variable names) | `docs/METRICS_AUDIT.md` §5 | Print traces with numbered variables (`numbervars/3`) | Low |

## 1. Gaps against framework requirements

| ID | Requirement (framework §) | Current status | Evidence | What is missing | Recommended action | Priority |
|---|---|---|---|---|---|---|
| G1 | Seven-section research report (§6.1 item 1, §7) | Not implemented | Only `docs/executive_summary.md` (299 words) | Sections 1–7, appendices A–K | Write from `IMPLEMENTATION_HANDOVER.md` and `results/`; reuse `results/*.tex` | Critical |
| G2 | 70–90 scholarly sources, ≥60 % recent peer-reviewed, EndNote, APA 7 (§1.9, §6.1 item 10) | Partial | `docs/literature/shortlist.ris`: 23 records, mostly standards and pre-2010 classics | ~50–65 more sources, most from recent years; APA-formatted reference list | Literature search per the framework's distribution (introduction 8–12, turbine engineering 10–15, KRR 10–15, fault diagnosis 15–20, Prolog/expert systems 8–12, maintenance 8–12, evaluation/XAI 8–12); manage in EndNote | Critical |
| G3 | Literature-derived research-gap table (§1.5) | Not implemented | — | Table with prior approach, system, method, representation, uncertainty, explanation, maintenance, limitation, gap | Build after G2; do not invent gaps | Critical |
| G4 | Ten required figures (§6.3) | Not implemented | No figure files | Functional architecture, fault taxonomy, observation-to-diagnosis workflow, KR model, Prolog architecture, inference trace, explanation workflow, protocol, confusion/performance plot, decision chain | TikZ for diagrams; confusion plot from `results/confusion_c5.csv` | High |
| G5 | Noise model (SPEC 5.2 vs dictionary 8.17) | Implemented, deviation unconfirmed | Dictionary 8.17; `data/generator.pl` `add_noise/5`, `half_band/3` | Student's decision to keep tolerance-scaled noise or revert | Decide. If kept: justify in §4 of the report with the dev evidence. If reverted: a new locked set and full rerun are needed **before** reporting results | High |
| G6 | Threshold sources; "no A value presented as a plant measurement" (dictionary; §3.3) | Partial | `thresholds.pl`: 2 rows `s`, 26 `a`, 0 `l` | Literature support for the rows marked "A, L"; T_b 105/115 °C has no source | Read the shortlist; update the dictionary status, then `thresholds.pl` status codes, and log in `CHANGELOG.md` (status codes do not change scores) | High |
| G7 | Knowledge-acquisition table: source → proposition → predicate → rule → validation status → location (§3.3, §6.2) | Partial | `docs/KNOWLEDGE_ACQUISITION.md` is organised by source type | One row per proposition (≈ 28 thresholds + 24 mechanisms + 6 exclusions + 4 defaults + 24 actions) | Generate the skeleton from `limit/8`, `mechanism/3`, `excludes/2`, `default_rule/2`, `action/4`, then fill sources after G2/G6 | High |
| G8 | Explanation-quality assessment (§4.4, §6.2 "explanation-quality assessment", objective 20) | Partial | ER = 1.000 is structural (`explain:explanation_complete/1`) | A quality judgement (correctness, completeness, readability, traceability) | Rubric-based assessment of a stratified sample of `results/traces/explain_*` and locked-case explanations; report inter-item results honestly | High |
| G9 | Maintenance-plan validation (§3.7, §4.4, objective 20) | Partial | PV = 1.000 structural; action match 0.934 compares with `expected_actions/2`, which the generator derives from the planner table | Independent validation of action appropriateness and priorities | Check actions and priorities against literature/OEM-style guidance or an engineer's review; at minimum state the circularity as a limitation | High |
| G10 | Engineering validation of the fault-effect model (§6.5) | Not implemented | Synthetic generator; assumptions in dictionary §8.12 | Any comparison with published fault signatures or plant data | Compare effect ranges with literature values found in G2; state clearly in limitations | High |
| G11 | Dictionary eq. 16–17 claim (Appendix D) | Discrepancy | Dictionary §5.3 says V_rms, a_rms are computed from synthetic samples; `generator.pl` draws them directly | Agreement between documentation and code | Correct the dictionary text (no code change), or mark eqs. 16–17 report-only | Medium |
| G12 | Unit tests for evaluation predicates (§5.3) | Implemented but untested | `experiments/metrics.pl` has no tests | Tests of `summarise/2`, `per_class/2`, `confusion/2` on hand-computed outcomes | Add `tests/test_metrics.pl` (no change to application logic) | Medium |
| G13 | Accuracy (eq. 36) per class (§2.4.8) | Partial | TN is in `metrics_c*.csv`; accuracy not output; "accuracy" reported as exact match | Per-class (TP+TN)/N | Compute from the CSV in the report table or add a column to `metrics.pl` | Medium |
| G14 | Queries for **each** fault class (Appendix B) | Partial | `USER_GUIDE.md`, `data/cases_handmade.pl` cover F_N, F_B, F_L, F_C, F_D, F_I, F_O | Worked queries for F_V, F_S, F_G, F_R, F_E, F_T | Use locked/dev cases of those classes (e.g. from `results/traces/`) as documented examples | Medium |
| G15 | Software development procedure narrative and requirements→predicates→tests matrix (§5.2) | Partial | `docs/TRACEABILITY.md` maps SPEC requirements; `TEST_LOG.md`, `CHANGELOG.md` | Narrative of the actual sequence; matrix against framework objectives | Use `RESEARCH_TRACEABILITY.md` (objectives) and the SPEC milestones M1–M7 | Medium |
| G16 | System requirements specification: FR, NFR, user roles, constraints (§3.1) | Partial | `SPEC.md` (build contract) | FR/NFR list, user roles, safety and planning constraints stated as requirements | Write in report §3 from SPEC §4–7 | Medium |
| G17 | First-order formalisation (objective 6, §2.5) | Partial | Horn clauses in code; set notation in dictionary §5.7, §6.3 | FOL formulas for representative rules, defaults and diagnosis definitions | Write in report §2 | Medium |
| G18 | Explanation of recursion, backtracking, unification, cuts, NAF, meta-predicates actually used (§3.4) | Partial | Code comments; cut tests | Written account with examples | Report §3: `subsets_of_size/3`, `hit/4`, `interp_pairs/3` (recursion); `findall/3`, `forall/2`, `maplist`, `once/1` (meta-predicates); `\+` uses; cut catalogue from `test_cuts.pl` | Medium |
| G19 | Evidence calibration (§3.6) | Not implemented (by design) | Weights are design parameters; sensitivity grid only | Calibration, or an explicit statement that none is possible without labelled plant data | State in the report; use the weight sensitivity (1/1 → FP 48) as the evidence | Medium |
| G20 | Multi-fault performance (RQ3, RQ5; Test C 0.60) | Implemented; weak result | `results/by_test.csv` row C | Analysis of which pairs fail and why | Report discussion (parsimony with supporting causes); future work. Do not change rules on the locked set (SPEC rule 3) | Medium |
| G21 | Predicate reference for every predicate (Appendix A) | Partial | `docs/PREDICATES.md`: 135 documented predicates; internal helpers undocumented | Semantics of internal helpers used in the report | Add PlDoc comments to helpers cited in the report; rerun `docs/gen_docs.pl` | Low |
| G22 | Expected outputs per test case (Appendix F) | Partial | Labels and expected actions stored; expected *status* not stored | Expected status per locked case | Derive in the appendix from labels and `meta/3` (missingness); do not edit the locked file | Low |
| G23 | Development environment: editor/IDE (§5.1) | Partial | `VERSION` | Editor/IDE | Add a line to `VERSION` (VS Code with Claude Code) | Low |
| G24 | Required tables (§6.2) | Partial | Exist: fault taxonomy, variable dictionary, mathematical model (dictionary); predicate and rule catalogues (`docs/`); dataset schema; case distribution (handover §7.2); confusion, metrics, ablation (`results/*.tex`) | Literature synthesis, knowledge-source traceability (G7), test matrix, explanation-quality (G8), plan validation (G9), RQ traceability (draft in `RESEARCH_TRACEABILITY.md`) | Build in the report | Medium |
| G25 | Repository hygiene | — | Empty untracked docs/archive (since removed) | — | Delete or ignore | Low |

## 2. Technical weaknesses

| Weakness | Evidence | Effect | Recommended handling | Priority |
|---|---|---|---|---|
| Parsimony bias in multi-fault cases | Test C exact match 0.60; `abduction:abduce/3` subset-minimality with supporting causes | Pairs collapse to one fault when that fault's supporting symptoms cover the other's | Discuss; future work (e.g. requiring primary cover, or cost-based minimality). Not on the locked set | Medium |
| Noise sensitivity at σ = 5 % | Sensitivity FP 44–121, macro-F1 0.796–0.895 | False positives from borderline-to-warn crossings | Discuss with the tolerance-scaled noise definition | Medium |
| Equal-weight evidence produces ties | σ 0, weights 1/1: FP 48 | Ranking depends on the primary/supporting distinction | Report as a sensitivity finding | Low |
| Display-only indicators | Eqs. 1, 4/6, 19, 20, 21, 26 | No diagnostic effect | Present them as explanatory context only | Low |
| Unused implemented helpers | `zscore/4` (eq. 28), `evidence_norm/3` | None at run time | Say they are available but unused | Low |
| Limited steam tables | `steam_props.pl` ranges | Out-of-range inputs make thermodynamic symptoms unknown | State range of validity | Low |
| Valve-flow proxy | Eq. 13, dictionary 4.6 | Not compressible-flow sizing | State as modelling limitation | Low |
| SLD tracer abstraction | `trace_sld.pl` calls helpers and `findall/3` as builtins below depth 12 | Symptom computation shown in summary only | State in the trace section | Low |
| Evaluation code untested | No tests for `metrics.pl` | Metric errors would go undetected | G12 | Medium |
| Single platform | macOS 15.1 only | Portability unverified | Optional run on Linux/Windows SWI-Prolog | Low |

## 3. Methodological limitations

- **Synthetic data only.** Every case comes from `data/generator.pl` or is handmade. Results show the behaviour of the reasoning on the designed fault model, not field accuracy.
- **Shared source for data and knowledge.** The generator's effects, the thresholds and the rules all derive from the same dictionary. High agreement is expected and is not independent validation.
- **Dev-set changes.** Three design changes were made after inspecting dev results (dictionary 8.17–8.19). They were made before locking and are documented, but they shaped the data-generating process itself (8.17).
- **Small strata.** Some mechanisms have 1–3 single-fault cases in the locked set; per-mechanism conclusions are not statistically meaningful.
- **Structural explanation and plan metrics.** ER and PV measure completeness and rule compliance, not usefulness to an engineer.
- **No uncertainty quantification on metrics.** No confidence intervals or repeated-generation variance were computed. The sensitivity noise variants could be used to estimate variability.

## 4. Areas needing engineering validation

1. Alarm and trip limits marked A (26 rows), especially T_b, P_o, T_l,in, ΔT_l, P_ex, T_ex, ΔT_case and w_oil.
2. Fault-effect ranges in the generator (`primary/3`, `supp/2`) against published fault signatures.
3. Mechanism groups, supporting symptoms and exclusions (dictionary §6.2) against turbine diagnostic literature.
4. Maintenance actions, prerequisites, safety constraints and priorities (`planner.pl`) against maintenance practice; ideally a review by a turbine engineer.
5. The reference machine (dictionary §1) and its design-point consistency (passes the internal check; not compared with a real unit).

## 5. Suggested order of work

1. Decide G5 (noise model) — it is the only item that could invalidate reported results.
2. G2 → G6 → G7 → G3 (literature first; everything else cites it).
3. G11, G12, G13, G23, G25 (quick fixes that do not touch reasoning).
4. G8, G9 (assessments the report needs).
5. G4 figures, G1 report.
