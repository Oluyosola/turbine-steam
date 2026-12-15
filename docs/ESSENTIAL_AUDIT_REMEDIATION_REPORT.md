# Essential audit remediation report (Phase 1.1)

Project: *Development of an Explainable Prolog-Based Expert System for Industrial Steam Turbine Fault Diagnosis and Corrective Maintenance Planning.*
Date: 2026-12-15. Branch `phase-1.1-audit-remediation`, created from the Phase 1 reference commit `55295eb` (Phase 1 closure). Nothing has been pushed to a remote repository.

This phase corrected five software defects found by the independent Codex audit of commit `55295eb`. It also recorded the disposition of all twenty audit findings. It is a corrective phase only: no diagnostic rule, fault signature, threshold, evidence weight, ranking rule, subset-minimality criterion, data set or historical result was changed.

## 1. Inputs and their availability

| Required input | Available? | Note |
|---|---|---|
| Independent Codex audit (with appendices) | **No** | Not in the repository and not supplied in this session. The five defects were reproduced from the descriptions in the Phase 1.1 brief. The finding IDs and topics in §6 come from the brief, not from the audit text |
| Original MSc project framework (*MSc KRR Mini-Project 15 Framework*) | **No** (not in the repository) | Its content is known only through the section-level citations in `docs/IMPLEMENTATION_HANDOVER.md`, `docs/RESEARCH_TRACEABILITY.md` and `docs/IMPLEMENTATION_GAP_ANALYSIS.md` |
| `SPEC.md`, `ENGINEERING_DICTIONARY.md` | Yes | Dictionary now v0.4.3 |
| `docs/TECHNICAL_VALIDATION_REPORT.md`, `docs/SPEC_DEVIATION_REGISTER.md`, `docs/IMPLEMENTATION_GAP_ANALYSIS.md`, `docs/RESEARCH_TRACEABILITY.md` | Yes | Updated in this phase where relevant |
| Source, tests, results | Yes | — |

**Before the twenty-finding table (§6) can be considered final, the audit text must be supplied.** Nine findings (AUD-02, -03, -07, -11, -12, -13, -14, -17, -19) are known only as a group of documentation topics. Their individual mapping is marked *provisional*.

## 2. Preserved baseline

| Item | Value | Record |
|---|---|---|
| Reference commit | `55295eb` (branch `main`, untouched) | `git log` |
| Working tree at start | Clean | — |
| Locked data set SHA-256 | `fb352ef7639dd5b18fa539e9a88329c08a0ada13a9e340a86eda1c9eb7ae9082` | `docs/validation/snapshot_phase1_1_baseline.txt` |
| Historical results (`results/`, 2026-12-04) | 368 files, SHA-256 each | same file; identical to `snapshot_phase1_closure.txt` |
| v2 results (`results/v2/`) | 395 files, SHA-256 each | `docs/validation/v2_checksums_phase1_1_baseline.txt` |
| Behaviour fingerprints (420 original cases × C1–C7, whole result term) | identical to Phase 1 closure | `snapshot_phase1_1_baseline.txt`; per case `results/validation/behaviour_phase1_1_baseline.csv` |
| Component fingerprints (conclusion, ranking, trace, plan, separately) | 2,940 rows; two runs identical | `results/validation/components_phase1_1_baseline.csv`, `experiments/component_fingerprints.pl` |
| Tests | 261 tests + 608 sub-tests, all pass | — |

## 3. Reproduction of the five defects (before any change)

| Finding | Reproduction | Observed |
|---|---|---|
| AUD-06 | Full-load design case with `p_ex = 0`, full system | `diagnose/3` raised `evaluation_error(zero_divisor)` and the diagnosis ended. With `explain(off)` it returned `[[fi_instrument]]`, which showed the fault was in the display-only pressure-ratio indicator computed for the trace. A fuzz pass (every variable × {0, 0.0, −1, −1000, 10⁹, 10⁻¹²} × full load, start-up, trip test × four configurations, with the explanation printed) found no other arithmetic exception |
| AUD-08 | `isentropic_exhaust_enthalpy(0.3, 8, H, X)` | Accepted: X = −0.0383, H = 81.78 kJ/kg. x > 1 was already rejected; x = 0 and x = 1 were accepted |
| AUD-04 | The hm_05 plan with its first priority replaced by `p9_whenever` | `plan_check/4` returned no violation (the priority lookup failed silently). A malformed item `foo(bar)` was reported only as `too_few_actions` |
| AUD-09 | `diagnose(hm_05, config([consistency], []), R)` | `diagnosed [[fl_lubrication]]`, but `explanation_complete/1` failed: the trace recorded conflicts and rejections, not the consistency-based diagnoses |
| AUD-10 | `hm_10` under C3 (no evidence ranking): conclusion `[[fb_bearing],[fl_lubrication]]` (tie) | One flat plan containing the inspect and corrective actions of both faults, as if both were present. Under C5 the locked case `lk_0200` (`[[fb_bearing, fo_overspeed],[fl_lubrication, fo_overspeed]]`) is affected the same way |

## 4. Corrections

| Finding | Root cause | Files | Correction | Risk | Expected behaviour change | Regression tests | Acceptance | Commit |
|---|---|---|---|---|---|---|---|---|
| AUD-06 | Eq. 1 divided by P_ex without a domain guard | `src/indicators.pl` | Indicator defined only for P_ex > 0; otherwise unavailable (fails), like the other guarded indicators. No substituted value. The invalid reading is still reported by `impossible_value` (F_I) | Hiding an invalid reading (mitigated: F_I still raised; test) | Trace only: the pressure-ratio step is absent when P_ex ≤ 0 | `tests/test_numeric_domain.pl`: 7 tests + 450 fuzz sub-tests | No exception for any edge value in any configuration; P_ex = 0 gives `[[fi_instrument]]` with a complete explanation; original cases unchanged | `02dc012` |
| AUD-08 | Only the upper bound x ≤ 1 was checked | `src/steam_props.pl` | `isentropic_exhaust_enthalpy/4` succeeds only for 0 ≤ x ≤ 1; new `exhaust_state/3` classifies `wet(H, X)`, `outside_model(compressed_liquid \| superheated_vapour \| pressure_outside_table)`, `invalid(non_numeric \| non_positive_pressure)`. No clamping; tables unchanged | Changing data generation (checked: the dev and locked sets regenerate byte-identically into a scratch directory) | None on original cases | 11 tests (`steam_domain`, `steam_domain_in_diagnosis`) | Negative, zero, unit, above-unit quality, unsupported pressure and invalid inputs behave as specified | `ca913db` |
| AUD-04 | Validator branches relied on lookups (`priority_rank/2`, pattern matching on `plan_item/6`) that fail silently | `src/planner.pl` | Explicit structural violations: `malformed_plan`, `malformed_item`, `duplicate_item_id`, `unknown_priority`, `invalid_prerequisites`, `unknown_prerequisite`, `malformed_verification` | Rejecting valid generated plans (checked: 0 invalid plans over 408 cases × C1–C7) | None on outputs; PV unchanged | 12 tests (`planner_structure`) | Each malformed variant rejected with the named violation; every generated plan valid | `05be572` |
| AUD-09 | The trace did not record the consistency-mode diagnoses, so no provenance was available | `src/engine.pl`, `src/explain.pl`, `tests/test_cuts.pl` (reference copy) | New step `step(consistency_diagnoses, candidates(Ds))` after the unchanged consistency step; `derived/2` accepts it; printer clause added | Marking explanations complete too easily (mitigated: per-fault derivation still required; tests with forged traces) | Every trace in C3–C6 gains one step | 5 tests + 98 sub-tests over every mode combination with multi-fault on and off | Consistency-only diagnoses complete; a conclusion without derivation incomplete | `ff4cd9b` |
| AUD-10 | The plan was built for the union of the tied hypotheses (`predicted_faults/2`) | `src/planner.pl`, `src/engine.pl`, `src/explain.pl`, `experiments/metrics.pl` | `make_plan_for_diagnoses/5`: plan items only for faults common to all hypotheses, plus one additive `alternative_plan(Hyps, Common, Conditional, Discriminating, Safety)` (dictionary 8.24). `plan_check_diagnoses/4` rejects a flattened plan; `plan_items/2` lists nested items | Consumers that only read top-level `plan_item/6` see fewer items for tied cases (documented; metrics and plan ids use `plan_items/2`) | Plans and traces change for tied conclusions only | 11 tests (`planner_ambiguity`), including the reproduced case and a case with a fault common to both hypotheses (the `lk_0200` pattern) | Alternatives never presented as simultaneous faults; unambiguous plans byte-identical | `c916916` |

Smaller supporting changes:
- `experiments/component_fingerprints.pl` (`3833426`);
- `experiments/headline_table.pl` now takes a results directory, and its v2 output regenerates byte-identically;
- `experiments/validation.pl` excludes `results/v3/` from the historical set;
- `experiments/strict_compare.pl` (`b254c72`, `ba85975`).

No new cut was introduced in `src/`.

## 5. Verification after the corrections

### 5.1 Tests

| | Before | After |
|---|---|---|
| Tests | 261 (+608 sub-tests) | **307 (+1,210 sub-tests), all pass** |
| Documentation claims (`experiments/check_doc_claims.pl`) | 649 checked, 0 unresolved | Rechecked after the documentation commit (§9) |

### 5.2 Preservation

| Check | Result |
|---|---|
| Locked data set SHA-256 | Unchanged (`docs/validation/snapshot_phase1_1_after.txt`) |
| Historical results, 368 files | Byte-identical |
| `results/v2/`, 395 files | Byte-identical to the baseline checksums (the v2 headline table was regenerated and is byte-identical) |
| Data-set regeneration into a scratch directory | Development and locked sets byte-identical to the committed files |

### 5.3 Behaviour of the 420 original cases (12 original handmade, 108 development, 300 locked) under C1–C7

Each component was compared separately (`compare_components(phase1_1_baseline, aud10)`).

| Component | C1 | C2 | C3 | C4 | C5 | C6 | C7 | Attributed to |
|---|---|---|---|---|---|---|---|---|
| Conclusion (status and Diagnoses) | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Ranking (candidates and scores) | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Plan | 44 | 110 | 82 | 85 | 3 | 4 | 3 | AUD-10: exactly the cases whose conclusion is a tie (checked: 0 plan changes outside tied conclusions) |
| Trace | 44 | 110 | 420 | 420 | 420 | 420 | — (no trace) | AUD-09: one added step in every C3–C6 trace (removing it restores the baseline trace in 0 of 1,680 cases different). AUD-10: plan item ids in the tied cases |

The combined behaviour fingerprints of Phase 1 (`experiments/validation.pl`) change in every configuration, as expected, because they hash the whole result including trace and plan. The component comparison above locates every change. **No diagnostic conclusion or candidate ranking changed in any configuration**, so no unexpected change needed investigation.

The C5 tied cases are `dev_0028`, `dev_0078` and `lk_0200`; under C6 they are `dev_0028`, `dev_0066`, `dev_0078` and `lk_0190`.

### 5.4 Experimental results (`results/v3/`)

`run_all('results/v3', [])` reran every configuration. The new results are stored separately; `results/` and `results/v2/` were not modified.

| Comparison | Method | Result |
|---|---|---|
| v3 vs v2 | `experiments/strict_compare.pl`: same header, rows in the same order, every non-timing cell equal | 38 files identical; `timing.csv` case/configuration rows identical; 0 different (`results/v3/strict_comparison_with_v2.csv`) |
| v3 vs v2 | `run_all:compare_results/2` (field-wise) | 41 identical; `timing.csv` different (`results/v3/comparison_with_v2.csv`) |
| v3 vs historical (2026-12-04) | `compare_results/2` (field-wise, historical columns) | 35 of 36 identical; `timing.csv` different (`results/v3/comparison_with_historical.csv`) |

| Measure | v2 (`55295eb`) | v3 (Phase 1.1) |
|---|---|---|
| Strict exact match C1–C7 | 0.7933, 0.6433, 0.7000, 0.7267, 0.9233, 0.8500, 0.9233 | identical |
| Union-credit exact match, macro-F1, micro-F1, coverage, ambiguity, abstention, per-class metrics, confusion, by-test, sensitivity (60 settings), ER, PV, action match | — | identical in every cell |
| Median CPU ms per case, C5 / C7 (`timing.csv`, median of 50 runs) | 0.944 / 0.770 | 0.969 / 0.788 |
| Median inferences per case, C5 / C7 | 18,749 / 15,034 | 18,855 (+0.57 %) / 15,074 (+0.27 %) |

**No diagnostic accuracy metric changed.** ER stays 1.000: every C1–C7 configuration includes the deductive or abductive mode, so the consistency-provenance correction does not change it. PV stays 1.000 and action match is unchanged: the alternative plan contains the same set of actions, now separated into immediate inspections and conditional corrective actions.

**Implementation revision for the report.**
- `results/` = commit `36ef594` (2026-12-04).
- `results/v2/` = Phase 1, `55295eb`.
- `results/v3/` = Phase 1.1, commit `b254c72` for the code that produced it; the later commits on this branch change documentation and verification scripts only.

Diagnostic metrics may be cited from either v2 or v3, since they are identical. Plans and traces should be cited from v3.

## 6. Disposition of the twenty audit findings

Status values follow the brief. "Provisional" marks findings whose individual description was not available (§1).

| ID | Finding (as known from the brief) | Disposition | Evidence | Research phase | Verification |
|---|---|---|---|---|---|
| AUD-01 | Independent experimental assessment | Deferred to future work | — | Later phase | Not started |
| AUD-02 | Documentation group (provisional): relation between abductive and consistency-based reasoning (shared coverage semantics, distinct roles) | Addressed through documentation (provisional) | `docs/ACADEMIC_REPORT_EVIDENCE.md` §7; register D-11, D-12 | Phase 1.1 | Documented; mapping unverified |
| AUD-03 | Documentation group (provisional): multiple-fault limitation; 13 strict failures; Test C strict exact match 0.5667 | Accepted research limitation (provisional) | `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §7; dictionary 8.21; evidence §17 | Phase 1.1 | Engine unchanged (§5.3) |
| AUD-04 | Maintenance-plan validator: unknown priority passes; and independent engineering review of recommendations | **Corrected and verified** (structural validator). Engineering review: deferred to literature and engineering validation | §4; `tests/test_planner.pl` (`planner_structure`); dictionary 8.25 | Phase 1.1 / later | 12 tests; PV unchanged |
| AUD-05 | Engineering literature and threshold validation | Deferred to literature and engineering validation | 26 of 28 threshold rows are assumptions (`docs/TECHNICAL_VALIDATION_REPORT.md` §5) | Literature phase | Not started |
| AUD-06 | Numerical domain: zero exhaust pressure exception | **Corrected and verified** | §3–§4; `tests/test_numeric_domain.pl`; dictionary 8.22 | Phase 1.1 | 7 tests + 450 fuzz sub-tests |
| AUD-07 | Documentation group (provisional): synthetic data set, shared assumptions between generator and knowledge base, F_D inlet-temperature discrepancy | Accepted research limitation (provisional) | Dictionary 8.20; register D-02; evidence §12, §21. The audit's own F_D sensitivity probes are not available here and are not reproduced | Phase 1.1 | Documented |
| AUD-08 | Steam-property domain: negative quality | **Corrected and verified** | §3–§4; dictionary 8.23 | Phase 1.1 | 11 tests; data sets regenerate identically |
| AUD-09 | Consistency-only explanation incomplete | **Corrected and verified** | §3–§4; dictionary 8.26 | Phase 1.1 | 5 tests + 98 sub-tests |
| AUD-10 | Ambiguous plans flattened into simultaneous faults | **Corrected and verified** | §3–§4; dictionary 8.24 | Phase 1.1 | 11 tests; plan changes only for ties |
| AUD-11 | Documentation group (provisional): ranking, weights and signatures not tuned on the locked set | Addressed through documentation (provisional) | §5.3 (no conclusion or ranking change); CHANGELOG | Phase 1.1 | Verified by component fingerprints |
| AUD-12 | Documentation group (provisional): SLD tracer scope | Addressed through documentation (provisional) | Evidence §10 ("restricted educational tracer") | Phase 1.1 | Documented |
| AUD-13 | Documentation group (provisional): confidence values are relative heuristic evidence, not probabilities | Addressed through documentation (provisional) | Evidence §9; dictionary 8.7 | Phase 1.1 | Documented |
| AUD-14 | Documentation group (provisional): equation-counting conventions | Addressed through documentation (provisional) | `docs/EQUATION_AUDIT.md`; evidence §5 | Phase 1.1 | Documented |
| AUD-15 | Experimental comparison integrity (`compare_results/2` tolerates appended rows and columns) | Deferred to future work (known limitation) | The Phase 1.1 verification does not depend on it: the strict comparator (`experiments/strict_compare.pl`) and checksums were used (§5.4) | Future work | Strict check passed |
| AUD-16 | Input schema validation (duplicates, types, partial imports) | Deferred to future work (known limitation) | `load_cases/1` rejects unknown fact types only. Duplicate or ill-typed observations and partial imports are not handled; the data files used are generated and checksummed | Future work | Not corrected |
| AUD-17 | Documentation group (provisional): noise model and pre-lock exposure | Accepted research limitation (provisional) | Dictionary 8.17; register D-01; evidence §21 | Phase 1.1 | Documented |
| AUD-18 | Trace reproducibility (Prolog variable names in SLD text traces) | Deferred to future work (known limitation) | Gap G31. Phase 1.1 comparisons hash terms after `numbervars/3`, so they are not affected; the `sld_*.txt` files still contain memory-dependent variable names | Future work | Not corrected |
| AUD-19 | Documentation group (provisional): superseded versus current decisions | Addressed through documentation (provisional) | `docs/SPEC_DEVIATION_REGISTER.md` (approval column, D-19–D-24); evidence §22 | Phase 1.1 | Documented |
| AUD-20 | Compliance verification against the original academic framework | Deferred to future work | Framework document not available in this session; evidence §25 maps by section reference only | Later phase | Not started |

## 7. Unexpected behavioural changes

None. Every change in §5.3 was predicted before the change and attributed to a specific correction.

The only unplanned observations were in test and verification code, all recorded in `docs/TEST_LOG.md`:
- a plunit helper-scope error;
- one existing test whose premise the AUD-09 correction changed;
- the snapshot tool first counting the new `results/v3/` as historical;
- a lambda-scoping error in the strict comparator, caught before any result was written.

## 8. Outstanding academic requirements

From `docs/IMPLEMENTATION_GAP_ANALYSIS.md`:
- **The research report itself (G1).** It has not been started.
- **Literature (G2, G3).** The framework asks for 70–90 sources; 23 verified references exist. The research-gap table has not been written.
- **Figures (G4).** None yet.
- **Thresholds and knowledge acquisition (G6, G7).** Threshold sources and the per-proposition knowledge-acquisition table are still missing.
- **Assessments and validation (G8, G9, G10).** Explanation quality, independent plan validation and engineering validation are outstanding.
- **Report tasks (G16, G17, G18).** The requirements specification, first-order logic formulation and Prolog-feature write-up remain.
- **Steam tables (G28).** No check against IAPWS-IF97 verification values yet.
- **Audit inputs.** The audit text and the framework document are needed to finalise §6 and the framework mapping.

## 9. Readiness

The five essential corrections are implemented, tested and verified, and the reported diagnostic results are unchanged. The repository is ready for the literature research and report-preparation phase, with two conditions:
1. The audit text should be supplied so that the provisional dispositions in §6 can be confirmed.
2. The report should cite the implementation revision for each result as stated in §5.4.
