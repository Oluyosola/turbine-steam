# turbine_es: an explainable Prolog expert system for steam-turbine fault diagnosis

A rule-based expert system, written entirely in SWI-Prolog. It diagnoses faults of an industrial condensing steam turbine (13 classes, including normal operation) from process measurements, explains every conclusion, and proposes a corrective-maintenance plan. The engine combines deductive rules, abductive (parsimonious-covering) diagnosis, consistency-based (Reiter) diagnosis, defaults with regime exceptions, and a heuristic evidence score.

The build contract is `SPEC.md`. The engineering knowledge (variables, thresholds, equations, fault signatures, and the build decisions in §8) is `ENGINEERING_DICTIONARY.md`.

All data are **synthetic**, generated around a reference machine. No value is a plant measurement.

## Requirements

- SWI-Prolog ≥ 9.0 (developed with 10.1.5 on macOS 15.1, Apple silicon; see `VERSION`)
- Only libraries that ship with SWI-Prolog: `lists`, `apply`, `aggregate`, `pairs`, `option`, `plunit`, `random`, `csv`, `statistics`, `readutil`, `sha`, plus `yall` lambdas in the test and experiment code

No other runtime is used anywhere in the pipeline.

## Run

```sh
swipl src/main.pl                                   # interactive; see USER_GUIDE.md
?- run_case(hm_05).
```

## Test

```sh
swipl -g run_tests -t halt tests/run_tests.pl
```

The suite has 241 plunit tests plus 548 parameterised sub-tests: indicators and the design-point check, threshold edges, symptoms, defaults and the safety rule, one positive and one negative test per rule, abduction (including the four exclusion-crossing pairs), consistency, evidence, explanations, planner validity and broken plans, end-to-end runs of every handmade case, the generator, and the green-cut checks.

## Reproduce the results

```sh
swipl -g run_all -t halt experiments/run_all.pl      # about 1 minute
```

`run_all` first recomputes the SHA-256 of `data/cases_locked.pl` in Prolog and stops if it does not match `VERSION`. It then writes every file in `results/`:

| File | Content |
|---|---|
| `metrics_c1.csv` … `metrics_c7.csv` | Per class: TP, FP, FN, TN, precision, recall, F1. Then the summary: exact match, label in candidate set, coverage, macro-F1, micro-F1, Hamming loss, ER, PV, action match, mean CPU ms |
| `confusion_c*.csv` | Single-fault cases: true class × predicted class, plus `insufficient_evidence` and `inconsistent_observations`. A prediction with several faults counts in each column |
| `ablation.csv` | Configurations C1–C7 (see `experiments/configs.pl`) |
| `by_test.csv` | Full system (C5) by test category A–J. H includes the 12 F_I cases of B |
| `false_alarms.csv` | Normal cases diagnosed as faulty (C5) |
| `timing.csv` | CPU ms per case (median of 50 runs) and inferences, for C5 and C7 |
| `sensitivity.csv` | Noise σ ∈ {0,1,2,5} × threshold scale k ∈ {0.8…1.2} × weight scheme ∈ {1/0.5, 1/1, 1/0.25}; noise variants of the locked plants |
| `*.tex` | Booktabs tables generated from the CSVs |
| `traces/<case>.pl` | The full result term, trace included, for every locked and handmade case |
| `traces/explain_hm_*.txt`, `traces/sld_hm_05.txt`, `traces/sld_hm_07.txt` | Worked explanations and SLD resolution traces for the report |
| `dev/` | The same metrics on the development set (the tuning record) |

Expected headline (C5 on the locked set, from `results/ablation.csv`): exact match 0.927, macro-F1 0.959, coverage 0.987, no false alarm on the 30 normal cases, ER = PV = 1. Rerunning gives the same numbers, because the cases are fixed and the system is deterministic. Only CPU times vary.

Conventions: an undefined per-class ratio (0/0) is written as 0, and an undefined summary rate as `na`. Macro-F1 averages over the classes that occur in the labels or predictions of the subset. `insufficient_evidence` and `inconsistent_observations` count as unanswered.

## Regenerate the data (not needed to reproduce)

```sh
swipl -g "generate_set(dev)" -t halt data/generator.pl
```

The locked set is never regenerated: the generator refuses to overwrite it, and the file is read-only.

## Layout

```
src/          main, ontology, thresholds, steam_props, numeric, case_db, indicators,
              symptoms, defaults, signatures, rules_deductive, abduction, consistency,
              evidence, engine, explain, planner, trace_sld
data/         generator.pl, cases_handmade.pl, cases_dev.pl, cases_locked.pl, schema.md
tests/        run_tests.pl and test_*.pl (+ case_builder.pl helper)
experiments/  run_all.pl, configs.pl, metrics.pl, export_tex.pl
results/      generated
docs/         PREDICATES, RULES, TRACEABILITY, KNOWLEDGE_ACQUISITION, CHANGELOG, TEST_LOG,
              gen_docs.pl, literature/
```

`docs/PREDICATES.md` and `docs/RULES.md` are generated: `swipl -g gen_docs -t halt docs/gen_docs.pl`.
