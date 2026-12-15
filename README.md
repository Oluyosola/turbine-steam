# turbine_es: an explainable Prolog expert system for steam-turbine fault diagnosis

MSc KRR Mini-Project 15: *Development of an Explainable Prolog-Based Expert System for Industrial Steam Turbine Fault Diagnosis and Corrective Maintenance Planning.*

The system diagnoses faults of an industrial condensing steam turbine from process measurements, explains every conclusion, and proposes a corrective-maintenance plan. It is written entirely in SWI-Prolog. It covers 13 fault classes, including normal operation, and has 25 observation variables and 24 Horn-clause mechanism rules.

The engine combines:
- deductive rules;
- abductive (parsimonious-covering) diagnosis;
- consistency-based (Reiter) diagnosis;
- defaults with regime exceptions;
- a heuristic evidence score.

All data are **synthetic**, generated around an assumed reference machine. No value is a plant measurement.

## Quick start

Requires SWI-Prolog 9.0 or later (developed and evaluated with 10.1.5; see `VERSION`). No other software is needed.

```sh
# 1. Web test page: open http://localhost:8765 afterwards
PORT=8765 swipl web/server.pl

# 2. Command line
swipl src/main.pl
?- run_case(hm_05).          % diagnosis, explanation and maintenance plan

# 3. Test suite: 307 tests + 1,210 sub-tests, all pass
swipl -g run_tests -t halt tests/run_tests.pl
```

The **web test page** has three tabs:
- **Test scenarios:** 13 scenarios with their expected results, and a "Run all" button.
- **Case library:** any of the 426 stored cases under configurations C1–C7.
- **Enter observations:** a form for your own readings.

Each result shows the conclusion, the ranked candidates, the numbered explanation, the maintenance plan and the SLD trace. See `web/README.md`.

On the **command line**, `USER_GUIDE.md` lists the queries, with one worked case per fault class.

## Headline results

Full system (configuration C5) on the 300-case locked test set:

| Measure | Value |
|---|---|
| Strict exact match (primary metric) | **0.9233** (277/300) |
| Strict exact match, simultaneous faults (Test C) | **0.5667** (17/30) |
| Union-credit exact match (historical, secondary) | 0.9267 |
| Macro-F1 / micro-F1 | 0.9588 / 0.9615 |
| Coverage; false alarms on 30 normal cases | 0.9867; 0 |
| Explanation completeness (ER) / plan validity (PV), both structural | 1.000 / 1.000 |
| Median CPU time per case | 0.969 ms |

All configurations are in `results/v3/headline_metrics.csv`. The cases come from a generator that shares the system's engineering model, so these figures show internal consistency, not industrial accuracy.

## Reproduce the results

```sh
swipl -g "run_all('results/check', [])" -t halt experiments/run_all.pl          # about 1 minute
swipl -g "headline_table('results/check')" -t halt experiments/headline_table.pl
swipl -g "strict_compare('results/v3', 'results/check')" -t halt experiments/strict_compare.pl
```

The first command reruns every experiment into a new folder; the runner refuses to write into an existing results folder. The second builds the headline table from the new results. The third compares the new folder with the frozen results cell by cell, skipping timing. Every result file should be identical (or identical apart from timing); the only files it lists as missing are the earlier comparison reports kept in `results/v3/`. Delete the check folder afterwards.

Before it runs, the runner recomputes the SHA-256 of `data/cases_locked.pl` in Prolog. It stops if the checksum differs from `VERSION`.

## Deploy the web page

The repository contains a `Dockerfile`, pinned to SWI-Prolog 10.1.5, and a Render blueprint, `render.yaml`. Push the repository to GitHub, then in Render choose **New → Blueprint** and select the repository. Render builds the container and gives a public link. Details, and why Netlify cannot host the Prolog engine, are in `web/README.md`.

## Documentation

| Topic | File |
|---|---|
| Using the system | `USER_GUIDE.md` |
| Build specification | `SPEC.md` |
| Engineering knowledge: variables, thresholds, equations, fault signatures, design decisions | `ENGINEERING_DICTIONARY.md` |
| Rules and predicates (generated) | `docs/RULES.md`, `docs/PREDICATES.md` |
| Dataset format | `data/schema.md` |
| Original MSc framework and independent audit | `docs/reference/` |
| Framework requirements and compliance | `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` |
| Audit findings and the five Phase 1.1 corrections | `docs/ESSENTIAL_AUDIT_REMEDIATION_REPORT.md` |
| Implementation freeze and final verification | `docs/IMPLEMENTATION_FREEZE.md` |
| Evidence for the report | `docs/ACADEMIC_REPORT_EVIDENCE.md`, `docs/REPORT_WRITING_HANDOVER.md` |
| Literature plan | `docs/LITERATURE_RESEARCH_BRIEF.md`, `docs/literature/` |
| Equations, metrics, noise model, multi-fault failures | `docs/EQUATION_AUDIT.md`, `docs/METRICS_AUDIT.md`, `docs/NOISE_MODEL_REVIEW.md`, `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` |
| Deviations from the specification | `docs/SPEC_DEVIATION_REGISTER.md` |
| Development record | `docs/CHANGELOG.md`, `docs/TEST_LOG.md` |

## Results directories

| Directory | Content |
|---|---|
| `results/` (files directly in it, `dev/`, `traces/`) | Historical results of 2026-12-04, never rewritten |
| `results/v2/` | Phase 1 results: historical columns plus per-class accuracy and ambiguity-aware metrics; analyses in `analysis/` and `noise_review/` |
| `results/v3/` | **Current results** (Phase 1.1): diagnostic metrics identical to `results/v2/` in every cell; corrected plans for tied conclusions; traces with consistency provenance; re-measured timing |
| `results/repro_20261214/` | The historical output set recomputed on 2026-12-14 (identical in every non-timing field) |

Files in each results directory:

| File | Content |
|---|---|
| `metrics_c1.csv` … `metrics_c7.csv` | Per class: TP, FP, FN, TN, precision, recall, F1; then the summary metrics |
| `confusion_c*.csv` | Single-fault cases: true class × predicted class, plus `insufficient_evidence` and `inconsistent_observations` |
| `ablation.csv` | Configurations C1–C7 (see `experiments/configs.pl`) |
| `by_test.csv` | Full system (C5) by test category A–J |
| `false_alarms.csv` | Normal cases diagnosed as faulty (C5) |
| `timing.csv` | CPU ms per case (median of 50 runs) and inferences, for C5 and C7 |
| `sensitivity.csv` | Noise σ ∈ {0,1,2,5} × threshold scale k ∈ {0.8…1.2} × weight scheme ∈ {1/0.5, 1/1, 1/0.25} |
| `*.tex` | LaTeX tables generated from the CSVs |
| `traces/` | The full result term of every case; worked explanations and SLD traces |
| `dev/` | The same metrics on the development set (the tuning record) |

Conventions:
- An undefined per-class ratio (0/0) is written as 0, and an undefined summary rate as `na`.
- Macro-F1 averages over the classes that occur in the subset.
- `insufficient_evidence` and `inconsistent_observations` count as unanswered.

## Regenerate the data (not needed to reproduce)

```sh
swipl -g "generate_set(dev)" -t halt data/generator.pl
```

The locked set is never regenerated: the generator refuses to overwrite it, and the file is read-only.

## Layout

```
src/          the expert system: main, ontology, thresholds, steam_props, numeric, case_db,
              indicators, symptoms, defaults, signatures, rules_deductive, abduction,
              consistency, evidence, engine, explain, planner, trace_sld
web/          web test page: server.pl (SWI-Prolog HTTP server), index.html, README.md
data/         generator.pl, cases_handmade.pl, cases_dev.pl, cases_locked.pl, schema.md,
              handmade_builder.pl
tests/        run_tests.pl and 15 test_*.pl files (+ case_builder.pl helper)
experiments/  run_all.pl, configs.pl, metrics.pl, export_tex.pl, validation.pl,
              strict_compare.pl, multi_fault_analysis.pl, noise_review.pl, and others
results/      generated results (see above)
docs/         documentation (see above); reference/ holds the framework and the audit
Dockerfile, render.yaml   deployment of the web page
```

`docs/PREDICATES.md` and `docs/RULES.md` are generated with `swipl -g gen_docs -t halt docs/gen_docs.pl`.
