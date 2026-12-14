# Metrics audit

Technical-validation phase, 2026-12-14. Covers Task 1 (audit and unit tests of the evaluation predicates, per-class accuracy) and Task 2 (ambiguity-aware evaluation). Code: `experiments/metrics.pl`; tests: `tests/test_metrics.pl`; outputs: `results/v2/`. The historical results of 2026-12-04 in `results/` were not modified (checksums in `docs/validation/`).

This is **software verification** of the evaluation code. It says nothing about the engineering validity of the diagnoses themselves; all cases are synthetic.

## 1. Method

1. Read `experiments/metrics.pl` and its use in `experiments/run_all.pl` against the framework's definitions (§2.4.8, eqs. 36–43) and the dictionary (eqs. 52–55).
2. Wrote unit tests on two small outcome fixtures whose expected values were **calculated by hand** and written into the test comments before running the code (`tests/test_metrics.pl`, fixtures A and B).
3. Added new metrics as **separate predicates**. The original predicates (`summarise/2`, `per_class/2`, `confusion/2`) are unchanged.
4. Recomputed every result in a new directory and compared it field by field with the historical files (`compare_results/2`).

## 2. Audit of the existing metrics

| Metric | Definition in code | Denominator | Convention | Finding |
|---|---|---|---|---|
| TP, FP, FN, TN per class | One-vs-rest on label and predicted sets; TN = N − TP − FP − FN | — | An unanswered case predicts the empty set: every label class is a FN | Correct (tests `per_class_counts`, `unanswered_is_false_negative`) |
| Precision, recall, F1 per class | TP/(TP+FP), TP/(TP+FN), 2TP/(2TP+FP+FN) | As written | 0/0 → 0 | Correct; the 0/0 → 0 convention means a never-predicted class has precision 0, not "undefined" (test `zero_denominator_per_class`) |
| Macro-F1 | Mean F1 over classes with TP+FP+FN > 0 | Number of **occurring** classes | Classes absent from labels and predictions are excluded | Correct; stated in the README. Over the whole locked set all 13 classes occur, so the convention matters only for per-test rows |
| Micro-F1 | 2ΣTP/(2ΣTP+ΣFP+ΣFN) | Pooled counts | 0/0 → 0 | Correct |
| Exact match (eq. 54) | Predicted set == label (term equality) | All cases | Predicted set = **union of the tied top sets** ("union credit") | Correct as defined. Relies on labels and predictions being sorted: the predictions are sorted by `predicted_faults/2`; the labels are verified sorted by the new test `labels_sorted` (all 420 + 12 cases) |
| Label in candidates | Label equals one of the ranked sets | All cases | — | Correct |
| Coverage (eq. 40) | Cases with status `normal` or `diagnosed` / N | All cases | Both abstentions count as unanswered | Correct |
| Hamming loss (eq. 52) | Σ size of the symmetric difference / (N × 13) | N × 13 | — | Correct |
| ER (eq. 42) | Complete explanations / diagnosed cases with explanation on | Cases with status `diagnosed` | `na` when explanation is off or nothing is diagnosed | Correct; structural completeness only |
| PV (eq. 43) | Valid plans / non-empty plans | Non-empty plans | `na` if none | Correct; structural validity only |
| Action match | Plan actions == `expected_actions/2` | Non-empty plans | — | Correct, but `expected_actions/2` is generated from the same planner table: a consistency check, not validation |
| Mean ms (eq. 41) | Mean single-run CPU time | All cases | — | Correct; machine-dependent |
| Confusion | Single-abnormal-label cases; a multi-fault prediction counts once in each of its columns | — | Rows can sum to more than the cases | Correct as documented (test `confusion_cells`) |

**Result: no calculation defect was found.** All 18 tests pass. The one failure during development was in the test helper, not in `metrics.pl` (`docs/TEST_LOG.md`, 2026-12-14). Because there is no defect, no corrected historical results are needed.

Methodological points (not defects): exact match uses union credit (§3); ER, PV and action match are structural or self-consistency measures; 0/0 conventions must be stated wherever the numbers are reported.

## 3. Ambiguity-aware evaluation

### 3.1 Why union credit is not enough

When several fault sets tie, `predicted_faults/2` returns their union, and exact match compares that union with the label. Two different situations then look the same:

- the system concluded "F_B **or** F_L" (two alternative single-fault hypotheses), and
- the system concluded "F_B **and** F_L" (one hypothesis with two simultaneous faults).

Union credit scores both as `[fb_bearing, fl_lubrication]`, so a pair label is credited even though the system never proposed the pair. Locked case `lk_0200` is the one instance under C5: the label is {F_B, F_L, F_O}, and the system tied {F_B, F_O} with {F_L, F_O}. Union credit counts it as correct; the system never concluded the triple.

The original metric is **kept unchanged** and is called *union-credit exact match* in all new documentation, for historical comparison.

### 3.2 Outcome types

`metrics:outcome_type/2` classifies each conclusion, independently of the label. The system produces diagnostic conclusions, not physically confirmed faults.

| Type | Meaning |
|---|---|
| `normal` | Status `normal` |
| `single` | One concluded set, one fault |
| `unambiguous_multi` | One concluded set, several faults (simultaneous-fault conclusion) |
| `alt_single` | Several tied sets, all single faults (alternative single-fault hypotheses) |
| `alt_multi` | Several tied sets, at least one with several faults (alternative multi-fault hypotheses) |
| `insufficient_evidence` | Abstention: too little evidence |
| `inconsistent_observations` | Abstention: no consistent explanation |

Unambiguous = `normal` ∪ `single` ∪ `unambiguous_multi`; ambiguous = `alt_single` ∪ `alt_multi`; abstained = the two abstentions. The seven types partition the cases (test `ambiguity_counts_sum_to_n`).

### 3.3 New metrics and their denominators

| Metric | Numerator | Denominator | Notes |
|---|---|---|---|
| Strict exact match (overall) | Unambiguous conclusions whose single set equals the label | **All cases** N | Ties and abstentions count as not correct |
| Unambiguous accuracy | Same numerator | **Unambiguous conclusions** only | Accuracy when the system commits to one answer |
| Ambiguous hit rate | Ambiguous conclusions whose tied sets include the label as one set | **Ambiguous conclusions** only | `na` when there are none |
| Ambiguity rate | Ambiguous conclusions | All cases | |
| Abstention rate | `insufficient_evidence` + `inconsistent_observations` | All cases | Also split into insufficient rate and inconsistent rate |
| Mean tie size | Sum of the number of tied sets | Ambiguous conclusions | `na` when there are none |
| Uniform-choice exact match | Correct unambiguous + Σ over ambiguous of [label among k tied sets]/k | All cases | A **hypothetical evaluation convention**: the expected exact match if one tied set were picked uniformly at random. It is **not** a calibrated probability that the diagnosis is correct |
| Counts `n_<type>` | Cases of each outcome type | — | Sum to N |

Every rate with an empty denominator is reported as `na`.

### 3.4 Per-class accuracy (eq. 36)

`per_class_ext/2` appends accuracy = (TP + TN)/N to each per-class row; `summarise_ext/2` adds `macro_accuracy` (mean over the occurring classes). **Caution:** with 13 classes and mostly single-fault labels, TN dominates. Under C5 every class has accuracy ≥ 0.987 and macro accuracy is 0.993, while macro-F1 is 0.959. Per-class accuracy is reported because the framework asks for it (eq. 36), but F1 is the informative per-class measure here.

## 4. Results (locked set, `results/v2/`)

All original columns in `results/v2/` equal the historical values in every non-timing field (§5). New columns:

| Config | Union-credit exact (historical) | Strict exact | Unambiguous accuracy | Ambiguity rate | Ambiguous hit rate | Mean tie size | Abstention rate | Uniform-choice |
|---|---|---|---|---|---|---|---|---|
| C1 deductive | 0.863 | 0.793 | 0.919 | 0.107 | 0.219 | 2.13 | 0.030 | 0.804 |
| C2 + abductive | 0.713 | 0.643 | 0.902 | 0.273 | 0.695 | 2.20 | 0.013 | 0.731 |
| C3 + consistency | 0.703 | 0.700 | 0.890 | 0.200 | 0.983 | 2.23 | 0.013 | 0.791 |
| C4 + defaults | 0.730 | 0.727 | 0.932 | 0.207 | 0.952 | 2.24 | 0.013 | 0.817 |
| C5 full | 0.927 | 0.923 | 0.939 | 0.003 | 0 (1 case) | 2.00 | 0.013 | 0.923 |
| C6 single-fault | 0.853 | 0.850 | 0.864 | 0.003 | 0 (1 case) | 2.00 | 0.013 | 0.850 |
| C7 explain off | 0.927 | 0.923 | 0.939 | 0.003 | 0 (1 case) | 2.00 | 0.013 | 0.923 |

Source: `results/v2/ambiguity_by_config.csv`. C5 outcome types (N = 300): normal 52, single 213, unambiguous_multi 30, alt_single 0, alt_multi 1 (`lk_0200`), insufficient_evidence 4, inconsistent_observations 0.

Reading:
- Under C5 the union-credit and strict measures differ by one case (0.927 vs 0.923). The historical headline is therefore not inflated by more than 1/300.
- The difference is larger without evidence ranking: C1 0.863 vs 0.793, C2 0.713 vs 0.643. Deductive-only (C1) leaves 32 cases as tied single-fault alternatives, and their union often coincides with multi-fault labels. Union credit therefore flattered the deductive baseline by 0.07, which changes the reading of the ablation: C1 is less strong than the historical table suggests.
- Abduction and consistency without evidence (C2–C4) produce ties in 20–27 % of cases, but the tied sets usually contain the label (hit rate 0.70–0.98). Evidence ranking (C5) removes almost all ties.
- By test (C5, `results/v2/ambiguity_by_test.csv`): only Test C changes (union-credit 0.600 → strict 0.567, one ambiguous case); Test E's 0.833 consists of 1.000 unambiguous accuracy and 0.167 abstention.

Development set (`results/v2/dev/ambiguity_by_config.csv`): C5 strict 0.889 = union-credit 0.889; C1 0.778 vs 0.843.

## 5. Reproduction check of the refactored runner

`experiments/run_all.pl` was restructured (output directory parameter, overwrite protection, historical and v2 modes). To check that the restructuring changed no result:

| Check | Result |
|---|---|
| `reproduce_historical('results/repro_20261214')` vs `results/`, all 36 CSVs, field by field (CPU-time fields skipped) | 36 identical, 0 different, 0 missing |
| `run_all` (v2) vs `results/`, original columns only | 36 identical; v2 files append columns and summary rows |
| Traces (`*.pl`, `explain_*.txt`), 324 files | Byte-identical |
| SLD traces `sld_hm_05.txt`, `sld_hm_07.txt` | Identical after renaming Prolog's internal variable names (`_26934` vs `_942526`); these names depend on memory addresses |
| LaTeX tables | `by_test.tex`, `confusion_c5.tex`, `metrics_c5.tex`, `sensitivity.tex` byte-identical; `ablation.tex`, `timing.tex` differ only in CPU-time values |

Recommendation (not implemented): print SLD traces with numbered variables (`numbervars/3`) so that they are byte-reproducible.

## 6. Tests added (`tests/test_metrics.pl`, 18 tests)

Per-class counts and ratios; 0/0 in per-class and summary metrics; per-class accuracy; `per_class_ext/2` extends `per_class/2` unchanged; summary values (exact match, label in candidates, coverage, macro and micro F1, Hamming, TP/FP/FN, ER, PV, action match, mean ms); macro accuracy; `summarise_ext/2` preserves `summarise/2`; empty outcome list; unanswered → FN; partial multi-fault prediction; confusion cells including a multi-fault prediction; outcome-type partition; every ambiguity metric; counts sum to N; union credit vs strict; 0/0 in ambiguity metrics; labels sorted in all data files.

## 7. Approved reporting conventions (Phase 1 closure, 2026-12-14)

Approved by the student; register entry D-13 (`docs/SPEC_DEVIATION_REGISTER.md`).

1. **Primary case-level accuracy: strict exact match** (§3.3). A case counts as correct only when the system reaches one unambiguous conclusion equal to the label.
2. **Secondary: union-credit exact match** (the historical metric, SPEC 8), retained unchanged for reproducibility and comparison with the 2026-12-04 results.
3. Both are reported for **every configuration** (C1–C7), together with macro-F1, micro-F1, coverage, ambiguity rate, candidate-set hit rate (label in candidates over all cases, and ambiguous hit rate over ambiguous conclusions), abstention rate and reasoning time. The table is generated by `experiments/headline_table.pl` from `results/v2/ablation.csv` (no rerun) into `results/v2/headline_metrics.csv` and `.tex`.

| Config | Strict exact (primary) | Union-credit exact (historical) | Macro-F1 | Micro-F1 | Coverage | Ambiguity rate | Label in candidates | Ambiguous hit rate | Abstention rate | Mean ms |
|---|---|---|---|---|---|---|---|---|---|---|
| C1 | 0.793 | 0.863 | 0.921 | 0.921 | 0.970 | 0.107 | 0.820 | 0.219 | 0.030 | 0.46 |
| C2 | 0.643 | 0.713 | 0.845 | 0.851 | 0.987 | 0.273 | 0.920 | 0.695 | 0.013 | 0.48 |
| C3 | 0.700 | 0.703 | 0.844 | 0.850 | 0.987 | 0.200 | 0.897 | 0.983 | 0.013 | 0.53 |
| C4 | 0.727 | 0.730 | 0.859 | 0.866 | 0.987 | 0.207 | 0.923 | 0.952 | 0.013 | 0.85 |
| C5 | 0.923 | 0.927 | 0.959 | 0.962 | 0.987 | 0.003 | 0.923 | 0 (1 case) | 0.013 | 0.86 |
| C6 | 0.850 | 0.853 | 0.915 | 0.917 | 0.987 | 0.003 | 0.853 | 0 (1 case) | 0.013 | 0.85 |
| C7 | 0.923 | 0.927 | 0.959 | 0.962 | 0.987 | 0.003 | 0.923 | 0 (1 case) | 0.013 | 0.70 |

Mean ms is the mean single-run CPU time in the v2 run and varies between runs; medians of 50 runs per case are in `results/v2/timing.csv`.

### Limitations of per-class accuracy under class imbalance

Per-class accuracy (TP + TN)/N is reported because the framework defines it (eq. 36), but it should not be used to compare classes or configurations. Each class occurs in a minority of the 300 locked cases (from 17 cases for F_O to 52 for F_N), so TN dominates the numerator. A trivial rule that **never** predicts a class already reaches accuracy 1 − prevalence for it: 0.943 for F_O (17 cases), 0.933 for F_V (20), 0.850 for F_I (45), 0.827 for F_N (52). Under C5 every class has accuracy ≥ 0.98, and macro accuracy is 0.993 while macro-F1 is 0.959. Precision, recall and F1 do not count true negatives and are the informative per-class measures; accuracy is meaningful only next to the class prevalence.
