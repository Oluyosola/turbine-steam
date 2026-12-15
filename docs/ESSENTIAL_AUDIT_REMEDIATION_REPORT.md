# Essential audit remediation report (Phase 1.1)

Project: *Development of an Explainable Prolog-Based Expert System for Industrial Steam Turbine Fault Diagnosis and Corrective Maintenance Planning.*
Date: 2026-12-15. Branch `phase-1.1-audit-remediation`, created from the Phase 1 reference commit `55295eb` (Phase 1 closure). Nothing has been pushed to a remote repository.

This phase corrected five software defects found by the independent Codex audit of commit `55295eb`. It also recorded the disposition of all twenty audit findings. It is a corrective phase only: no diagnostic rule, fault signature, threshold, evidence weight, ranking rule, subset-minimality criterion, data set or historical result was changed.

## 1. Inputs and their availability

| Required input | Available? | Note |
|---|---|---|
| Independent Codex audit (with appendices) | **Yes, from 2026-12-15** (PDF attachment, 61 pp.; not yet in the repository) | The five defects were first reproduced from the brief's descriptions. They were then rechecked against the audit's own counterexamples (§6) |
| Original MSc project framework (*MSc KRR Mini-Project 15 Framework*) | **Yes, from 2026-12-15** (`docs/reference/`) | Its content is known only through the section-level citations in `docs/IMPLEMENTATION_HANDOVER.md`, `docs/RESEARCH_TRACEABILITY.md` and `docs/IMPLEMENTATION_GAP_ANALYSIS.md` |
| `SPEC.md`, `ENGINEERING_DICTIONARY.md` | Yes | Dictionary now v0.4.3 |
| `docs/TECHNICAL_VALIDATION_REPORT.md`, `docs/SPEC_DEVIATION_REGISTER.md`, `docs/IMPLEMENTATION_GAP_ANALYSIS.md`, `docs/RESEARCH_TRACEABILITY.md` | Yes | Updated in this phase where relevant |
| Source, tests, results | Yes | — |

**Update 2026-12-15:** the audit text and the framework were supplied and stored in `docs/reference/`. §6 has been reconciled with the audit finding by finding, and framework compliance is in `docs/ACADEMIC_REQUIREMENTS_MATRIX.md`.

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

## 6. Disposition of the twenty audit findings (final, reconciled with the audit text)

Source: *Independent technical and research audit*, revision `55295eb`, report dated 14 December 2026, expanded edition 15 December 2026, 61 pages. The findings register is §11 (pp. 13–15), the counterexamples §4 (p. 4) and the probes Appendix F (p. 29). The audit was supplied as a PDF attachment on 2026-12-15. It is not yet stored in the repository; storing it in a docs/reference folder is recommended.

Severity is the audit's own: 0 critical, 6 high, 10 medium, 3 low, 1 informational.

The five corrected findings were rechecked on 2026-12-15 against the audit's **own** counterexamples, read-only on the Phase 1.1 code:

| Audit counterexample | Phase 1 (audit) | Phase 1.1 |
|---|---|---|
| P_in = 60 bar, P_ex = 0 | `evaluation_error(zero_divisor)` | `diagnosed [[fi_instrument]]`; explanation prints |
| Entropy 0 at 8 kPa (eq. 45) | x = −0.077605, h = −12.643 kJ/kg accepted | `outside_model(compressed_liquid)`, no enthalpy |
| `lk_0040` plan, priority `bogus` | no violation | `[unknown_priority(pi_1, bogus)]` |
| `lk_0040`, consistency mode only | diagnosed F_D, explanation incomplete | diagnosed F_D, explanation complete |
| `lk_0200`, C5 | one plan for F_B, F_L and F_O | F_O unconditional; F_B and F_L inspections now; their corrective actions conditional |
| Abductive vs consistency candidate sets, 300 locked cases | 0 differ (multi-fault on); 61 differ (off) | Reproduced: 0 and 61 |

| ID | Sev. | Finding (audit wording, abridged) | Disposition | Evidence | Remaining work and phase |
|---|---|---|---|---|---|
| AUD-01 | High | Shared generator and diagnostic model; industrial accuracy cannot be inferred | **Accepted research limitation** | Evidence package §21; audit §7 | Independently constructed cases: future work |
| AUD-02 | High | Overlapping reasoning procedures: default candidate sets coincide in all 300 cases | **Addressed through documentation** | Reproduced 0/300 and 61/300 (above); evidence §7 (formal equivalence, generation versus rejection, single-fault path) | Full formal proof in the report (mathematical formalisation) |
| AUD-03 | High | Incomplete multi-fault recovery: 13 injected sets scored above the selected subsets | **Accepted research limitation** | `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §7; dictionary 8.21; audit §9 and App. I; engine unchanged (§5.3) | Alternative semantics on a new evaluation population: future work |
| AUD-04 | High | Maintenance validation lacks independence; a bogus priority passed | **Corrected and verified** (validator defect). **Deferred to literature and engineering validation** (independence: shared catalogue, circular action match, no professional review) | §4; `lk_0040` probe above; dictionary 8.25 | Independent review of actions: engineering validation |
| AUD-05 | High | Engineering provenance: 26 assumption-marked thresholds; 8 kPa table row has internal residual 0.734 kJ/kg | **Deferred to literature and engineering validation** | `src/thresholds.pl`; audit §6, App. E | Threshold sources and IAPWS-IF97 check (literature brief) |
| AUD-06 | High | Invalid measurements interrupt diagnosis | **Corrected and verified** for zero, negative and out-of-domain *numerical* values. **Not corrected** for *malformed* (non-numeric) values: `p_ex = abc` still raises `type_error(evaluable, abc/0)` (probe 2026-12-15). That residual is deferred to future work with AUD-16 | §3–§4; `tests/test_numeric_domain.pl` (450 fuzz sub-tests) | Input-type validation: future work. No case in the data sets has a non-numeric reading |
| AUD-07 | Med. | Temperature sensitivity: changing T_in alone changed `lk_0189` (F_D → F_R from about 466–471 °C) and gave `lk_0204` a tied alternative (470–480 °C) | **Accepted research limitation** | Audit §7 p. 8, App. F p. 29; dictionary 8.20; register D-02. Locked data retained | Qualify causal claims about F_D in the report |
| AUD-08 | Med. | Vapour-quality domain | **Corrected and verified** | Entropy-0 probe above; dictionary 8.23 | — |
| AUD-09 | Med. | Explanation completeness for consistency-only diagnosis | **Corrected and verified** | `lk_0040` probe above; dictionary 8.26 | — |
| AUD-10 | Med. | Plans for ambiguous diagnoses | **Corrected and verified** | `lk_0200` probe above; dictionary 8.24 | — |
| AUD-11 | Med. | SLD trace semantics: can omit outstanding goals and variable sharing | **Addressed through documentation** | Evidence §10: "restricted educational tracer", with the two omissions named | A complete worked SLD proof by hand in the report (formalisation) |
| AUD-12 | Med. | Evaluation exposure: tests use locked-seed variants; pre-lock sequence unavailable | **Accepted research limitation** | Evidence §21 (pre-lock exposure; `tests/test_end_to_end.pl` generator tests use locked-seed σ = 0 variants) | Prospective freeze evidence: future work |
| AUD-13 | Med. | Ranking interpretation: four lower-ranked F_T alternatives had higher scores | **Addressed through documentation** | Evidence §9: ordering is safety, then size, then evidence, so a lower-ranked candidate can carry a higher relative confidence (`lk_0189`, `lk_0197`, `lk_0204`, `lk_0251`; `lk_0124` equal) | — |
| AUD-14 | Med. | Noise interpretation: assumed tolerances, clipping, independent perturbations | **Addressed through documentation** | Register D-01; dictionary 8.17; evidence §18, §21 | — |
| AUD-15 | Med. | Comparison coverage: a missing column can evade the name-based comparison | **Deferred to future work** (`compare_results/2` unchanged). Phase 1.1 verification instead used `experiments/strict_compare.pl`, which requires identical headers and rows | §5.4 | Harden `compare_results/2`: future work |
| AUD-16 | Med. | Input schema: groundness, uniqueness, types, partial imports | **Deferred to future work** | `src/case_db.pl` unchanged; malformed-value probe (AUD-06 row) | Whole-case validation: future work |
| AUD-17 | Low | Equation counting conventions | **Addressed through documentation** | `docs/EQUATION_AUDIT.md` §1; evidence §5 now gives the audit's alternative count (42 separately classified implemented entries) beside the project's 43 | — |
| AUD-18 | Low | Trace reproduction: SLD files differ in variable representation | **Deferred to future work** | Gap G31; Phase 1.1 term comparisons use `numbervars/3` | Canonical variable names in exports: future work |
| AUD-19 | Low | Superseded decisions: the handover described approved decisions as pending | **Addressed through documentation** | `docs/IMPLEMENTATION_HANDOVER.md` §8.6 corrected (2026-12-15) with a "superseded" note pointing to D-01; register approval column | — |
| AUD-20 | Info. | Original framework unavailable | **Addressed through documentation (resolved)**: the framework is stored in `docs/reference/` and compliance has been verified requirement by requirement | `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` (§12 records the resolution and the differences from the earlier secondary description) | Remaining items are report tasks listed in the matrix |

**Summary.**
- 4 corrected and verified: AUD-08, -09, -10, and AUD-06 for numerical values.
- AUD-04 is corrected for the validator defect; its independence part is deferred.
- 6 addressed through documentation: AUD-02, -11, -13, -14, -17, -19.
- 4 accepted research limitations: AUD-01, -03, -07, -12.
- 1 deferred to literature and engineering validation: AUD-05 (plus the engineering part of AUD-04).
- 3 deferred to future work: AUD-15, -16, -18 (plus the malformed-value part of AUD-06).
- AUD-20 resolved through documentation (framework compliance matrix, 2026-12-15).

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
