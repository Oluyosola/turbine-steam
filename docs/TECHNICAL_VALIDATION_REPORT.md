# Technical validation report

Technical-validation phase of the turbine_es project, 2026-12-14. This report summarises what was done, what was verified, what changed, and what needs a decision. Detailed findings are in the five companion documents:

| Document | Task |
|---|---|
| `docs/METRICS_AUDIT.md` | 1–2: evaluation metrics, unit tests, ambiguity-aware evaluation |
| `docs/NOISE_MODEL_REVIEW.md` | 3: SPEC noise model vs implemented tolerance model |
| `docs/EQUATION_AUDIT.md` | 4: classification and checks of every numbered equation |
| `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` | 5: root causes of the multiple-fault failures |
| `docs/IMPLEMENTATION_GAP_ANALYSIS.md` §0 | Updated gap analysis |

All data are synthetic. Nothing in this report is a measure of real industrial performance.

## 1. Verification versus validation

| | Meaning in this report | Status |
|---|---|---|
| **Software verification** | The code does what the documentation and specification say: tests pass, metrics are computed correctly, results are reproducible, documentation matches the code | Substantially done (§4) |
| **Engineering validation** | The knowledge, thresholds, fault-effect model and maintenance actions are correct for a real steam turbine | **Not done** (§5). No plant data, no expert review, no independent check of the steam tables |

## 2. Reproducibility record

| Item | Before the phase | After the phase |
|---|---|---|
| Repository commit | `8cce2d3` | Final commit of this phase (the one adding this report); task commits in §3 |
| Locked dataset SHA-256 | `fb352ef7639dd5b18fa539e9a88329c08a0ada13a9e340a86eda1c9eb7ae9082` | Identical |
| Historical results (`results/`, 368 files) | SHA-256 per file in `docs/validation/snapshot_before.txt` | **All 368 identical** (`docs/validation/snapshot_after.txt`) |
| Diagnostic behaviour, 420 original cases × C1–C7 | Fingerprints in `snapshot_before.txt` | **Identical for all seven configurations** |
| Runtime and OS | SWI-Prolog 10.1.5 (arm64-darwin), macOS 15.1 (Darwin 24.1.0, arm64) | Unchanged (`docs/validation/environment_*.txt`) |
| Tests | 241 tests + 548 sub-tests, all pass | **261 tests + 608 sub-tests, all pass** |
| Editor | — | Visual Studio Code with the Claude Code extension (`VERSION`) |

The behaviour fingerprint is the SHA-256 of the full result term (status, conclusions, ranking with scores, complete trace and plan) of every original case (12 handmade, 108 development, 300 locked) under each configuration (`experiments/validation.pl`). It was checked to be deterministic by computing it twice before any change. Identical fingerprints before and after mean that **no diagnostic output changed** for any original case under any configuration.

New output locations:

| Location | Content |
|---|---|
| `results/v2/` | Current results: every historical column, plus per-class accuracy and ambiguity-aware metrics |
| `results/v2/analysis/` | Multiple-fault failure analysis; steam-table interpolation hold-out check |
| `results/v2/noise_review/` | Noise-model comparison on development-set plants |
| `results/repro_20261214/` | Historical output set recomputed with the restructured runner |
| `results/validation/` | Per-case behaviour hashes (before and after) |
| `docs/validation/` | Snapshots and environment records |

Files modified in the phase (34 outside `results/`): see `docs/CHANGELOG.md` (technical-validation section). In `src/`, only comments changed (0 non-comment lines, checked with `git diff`). The locked dataset was not modified, and the historical results were not overwritten.

## 3. Commit history of the phase

| Commit | Content | Tests at commit |
|---|---|---|
| `d86cb48` | Baseline: audit documents, `experiments/validation.pl`, baseline snapshot | 241 + 548 pass |
| `4adc9cc` | Task 1–2 code: `tests/test_metrics.pl`, per-class accuracy, ambiguity-aware metrics | 259 + 548 pass |
| `1f625b4` | Protected experiment runner; `results/v2/`; `results/repro_20261214/`; `docs/METRICS_AUDIT.md` | 259 + 548 pass |
| `1417622` | Task 5: multiple-fault failure analysis | 259 + 548 pass |
| `3dba390` | Task 4: equation audit, dictionary v0.4.1, interpolation check | 259 + 548 pass |
| `727e822` | Task 3: noise-model review (generator gains an optional noise model) | 259 + 548 pass |
| `fa4ae0f` | Task 6: demonstration cases, user guide, README, PlDoc, documentation check | 261 + 608 pass |
| (final) | This report, after-snapshot, refreshed `results/v2/` | 261 + 608 pass |

Nothing was pushed to a remote repository.

## 4. Results of the verification tasks

### Task 1 — Metrics audit
- 18 hand-calculated unit tests cover TP/FP/FN/TN, per-class accuracy, precision, recall, F1, macro and micro averaging, exact match, Hamming loss, coverage, unanswered cases, ties, multi-fault labels, the confusion matrix and every zero-denominator path.
- **No calculation defect was found** in the existing metric predicates. No corrected historical results were needed.
- Per-class accuracy (eq. 36) is now output (`results/v2/metrics_c*.csv`). It is dominated by true negatives (≥ 0.98 for every class under C5; minimum 0.9867, F_N), so F1 remains the informative per-class measure.

### Task 2 — Ambiguity-aware evaluation
- Seven outcome types (normal, single, unambiguous_multi, alt_single, alt_multi, insufficient_evidence, inconsistent_observations), with new metrics whose denominators are stated explicitly.
- The historical union-credit exact match is retained unchanged.
- Key results: under C5 strict exact match is 0.923 against union-credit 0.927 (one case, `lk_0200`). Under C1 (deductive only) it is 0.793 against 0.863, so **union credit flattered the deductive baseline**. Configurations without evidence ranking leave 20–27 % of cases tied.

### Task 3 — Noise model
- Both models are defined and checked for units. On development-set plants only, C5 exact match at σ = 1/2/5 %: SPEC model 0.713/0.463/0.120; tolerance model 0.907/0.898/0.722.
- Under the SPEC model at σ = 1 %, the speed channel's noise is twice its normal half-band (62 % of normal readings leave the band), while several channels get almost no noise.
- **Recommendation: keep the tolerance model and declare it as a deviation from SPEC 5.2. This needs your approval.**
- The generator change (an optional noise model for the review) leaves both data sets byte-identical on regeneration.

### Task 4 — Equation audit
- 55 numbered equations: 43 implemented, 46 mathematically distinct formulations, **32 engineering and computationally meaningful applications**. This replaces the earlier figure of 33.
- Ratios on the Celsius and gauge-pressure scales (eqs. 19, 20, 26) have no scale-invariant physical meaning; they are display-only.
- The valve-flow proxy (eq. 13) ignores compressibility and choking.
- Steam-table interpolation: internal hold-out error ≤ 0.1 % in enthalpy in the operating range. This is **not** an independent IAPWS-IF97 validation.
- The V_rms/a_rms documentation was corrected (dictionary v0.4.1), as approved.

### Task 5 — Multiple-fault failure analysis
- All 12 union-credit failures in Test C and the one strict-only failure (`lk_0200`) were analysed. **Every one is caused by subset-minimality combined with supporting causation.**
- In every case the true fault set explains all present symptoms, contains no refuted fault, passes exclusion and has higher evidence than the conclusion, but a proper subset also explains the symptoms.
- None of the failures was due to missing observations or to a rule or exclusion error.
- Finding: the F_D supporting T_in effect in the generator is in the warn band, contrary to dictionary 8.12 (11 locked cases). It is documented and no data was changed.
- The counterfactual analysis was investigative only; the engine is unchanged.

### Task 6 — Documentation and reproducibility
- Six demonstration cases `hm_11`–`hm_16` give every class a worked example. They are separate from the evaluation sets and tested end to end.
- Other updates: the user guide, README, `VERSION`, PlDoc headers (188 documented predicates), the handover (scratchpad warnings removed, status rows corrected) and the gap analysis.
- New check `experiments/check_doc_claims.pl`: every predicate, file and test named in the formal documents exists (624 claims, 0 unresolved at the end of the phase). It found and fixed two stale references created during the phase.
- `run_all` can no longer overwrite the historical results: it refuses `results/`, `results/dev/` and `results/traces/`, and any non-empty directory without `overwrite(true)`. The protection was tested on all historical directories.
- The restructured runner reproduces the 36 historical CSV files identically in every non-timing field. SLD traces are identical up to Prolog's internal variable names.

### Problems met during the phase (all fixed before the commit concerned)
- **Test helper failures.** 7 of the new metric tests failed on their first run because the test helper `near` in `tests/test_metrics.pl` did not evaluate the expected fractions. This was a test defect, not a metrics defect (`docs/TEST_LOG.md`).
- **Implementation slips in new code, caught before use:** a malformed clause head in `diagnosed_type/2`; dict syntax applied to a plain term in `run_all.pl`; the comparator first treating appended v2 rows as differences; a stray shell command that hung (killed; no file had been changed).
- **The overwrite protection initially refused `results/v2/`**, because the validation artefacts were stored there. They were moved to `results/validation/` rather than weakening the protection.

## 5. What remains unvalidated (engineering)

- 26 of 28 threshold rows are engineering assumptions; none is yet backed by the literature review (gap G6).
- The fault-effect model, supporting and exclusion links, and maintenance actions are the author's assumptions (G9, G10).
- Steam-table values have not been checked against IAPWS-IF97 reference values (G28).
- Explanation quality and plan appropriateness have only structural measures (G8, G9).
- Neither noise model is a sensor-accuracy model.
- All results come from synthetic data generated from the same knowledge the system uses.

## 6. Decisions needed from you (as submitted; outcomes in §8)

| # | Decision | Recommendation | Consequence |
|---|---|---|---|
| 1 | Noise model (G5) | Keep the tolerance model; declare the deviation; report the SPEC-model development-set comparison as a stress result | Reverting requires regenerating both data sets and rerunning everything before reporting |
| 2 | F_D supporting T_in effect in the warn band (G26) | Correct dictionary 8.12 to describe the generator, and report it as a dataset property | The alternative (fix the range) requires regenerating both data sets |
| 3 | Headline metric for comparing configurations (G27) | Report strict ambiguity-aware exact match alongside the historical union-credit value | Changes the reading of the ablation: C1 is 0.793, not 0.863 |
| 4 | Multi-fault limitation (G30) | Report it as a design limitation; improvements are future work | Any change to minimality or ranking needs a new development study and a new locked set |
| 5 | Empty untracked docs/archive (since removed) folder (G25) | Delete if you did not create it on purpose | None |
| 6 | Pushing the repository to a remote | Your call | Nothing has been pushed |

## 7. Still open (unchanged by this phase)

The research report (G1), the literature review to 70–90 sources and the research-gap table (G2, G3), the figures (G4), threshold sourcing and the knowledge-acquisition table (G6, G7), explanation-quality and plan-validity assessments (G8, G9), engineering validation (G10), the requirements specification, FOL formulation and Prolog-feature write-up (G16–G18), and the expected status per test case (G22). See `docs/IMPLEMENTATION_GAP_ANALYSIS.md`.

## 8. Phase 1 closure (2026-12-14)

### 8.1 Decisions and how they were implemented

| # | Decision (approved) | Implementation | Where |
|---|---|---|---|
| 1 | Retain the tolerance-scaled noise model, documented as a deviation from SPEC 5.2; σ is a synthetic perturbation relative to operating tolerances, not a sensor-error percentage; no data regeneration | Formulation, units, rationale (not based on diagnostic accuracy), comparison with the SPEC model, development-set evidence, limitations and interpretation recorded | Dictionary 8.17; `docs/NOISE_MODEL_REVIEW.md` (decision paragraph); `docs/SPEC_DEVIATION_REGISTER.md` D-01 |
| 2 | Correct the dictionary for the F_D supporting effect, as a discrepancy found after generation; no change to generator, data or results | 8.12 corrected; 8.20 records the 11 affected cases, the 5 F_T alternatives, the effect on metrics (none on correctness or ambiguity metrics; lower confidence values in 5 cases), dataset validity and the correction for a future version | Dictionary 8.12, 8.20; register D-02 |
| 3 | Strict exact match primary, union-credit secondary, both for every configuration, with the other approved metrics; explain the limits of per-class accuracy | Headline table generated from `results/v2/ablation.csv` without rerunning; reporting conventions and class-imbalance note | `experiments/headline_table.pl`; `results/v2/headline_metrics.csv`, `.tex`; `docs/METRICS_AUDIT.md` §7; register D-13; README; `docs/executive_summary.md` |
| 4 | Preserve the engine; document the 13 strict multi-fault failures; distinguish logical sufficiency from diagnostic completeness; no optimisation on locked failures | Section on the 13 strict failures and on sufficiency vs completeness; dictionary entry | `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §7; dictionary 8.21 |
| 5 | Delete the archive folder only if empty, without hidden or tracked files | Checked: 0 entries including hidden ones, 0 tracked files, absent from git history, not ignored; removed with `rmdir` | — |
| 6 | Do not push | Nothing pushed | — |

### 8.2 Closure checks (repeated after all closure changes)

| Check | Result |
|---|---|
| Test suite | 261 tests + 608 sub-tests, all pass |
| Documentation claims (`experiments/check_doc_claims.pl`) | 649 claims, 0 unresolved |
| Locked dataset SHA-256 | `fb352ef7639dd5b18fa539e9a88329c08a0ada13a9e340a86eda1c9eb7ae9082`, unchanged |
| Historical results (368 files) | Byte-identical to the baseline |
| Diagnostic behaviour, 420 original cases × C1–C7 | Identical fingerprints to the baseline (`docs/validation/snapshot_phase1_closure.txt`) |
| Data-set regeneration (`generate_to/2` into a scratch directory) | Development and locked sets byte-identical to the committed files |
| Historical reproduction (`results/repro_20261214/` vs `results/`) | 36 CSVs identical in every non-timing field |
| Changes in `src/` during Phase 1 | Comments only |

Phase 1 is closed with these checks. Phase 2 and the academic report have not been started. The repository is ready for independent technical audit; nothing has been pushed.
