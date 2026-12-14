# SPEC — Explainable Prolog Expert System for Industrial Steam-Turbine Fault Diagnosis and Corrective Maintenance Planning

Version 0.4 · 2026-12-04 · Build contract for the coding agent (Claude in Trae). Read this file **and** `ENGINEERING_DICTIONARY.md` before writing any code. The dictionary is the single source for fault classes, variables, thresholds, equations and fault signatures. If the code and the dictionary disagree, the dictionary wins. Change it first, then the code.

**Deviations and interpretations:** every point where the implementation departs from or interprets this specification is listed in `docs/SPEC_DEVIATION_REGISTER.md` (from Phase 1 closure, 2026-12-14). Approved deviations include the tolerance-scaled noise model (D-01) and strict exact match as the primary accuracy metric (D-13).

**Changes from 0.3** (build): the interpretations the implementation needed are fixed in dictionary §8 (extra statuses `transient` and `expected`, d5 versus the safety rule, the suspect channel, `default_exception/3`, result statuses, eq. 51, the consistency and single-fault semantics, planner priorities, and generator effect sizes and case designs). `signatures.pl` (the §6 tables) and `main.pl` load order are added to the layout.

**Changes from 0.2** (second pre-build review; details in dictionary v0.3): flags are three-valued, `flag(Case, Name, Value)`; comparators are strict, so a limit value belongs to the less severe band; `symptom/3` is not evaluated for regime-gated symptoms (dictionary §4.8); regime references, the valve table and the core variables are now specified (dictionary §4.5–4.7), so M1 needs no invented values; the generator recomputes coupled variables (dictionary §7); Test E includes cases with low coverage, so the κ gate is exercised.

**Changes from 0.1** (from the pre-build review): exclusions are judged across the whole fault set, and primary evidence is organised as mechanism groups (dictionary §6); a fourth symptom status, `borderline`; the trip test uses regime-specific thresholds and d4 is removed as an exception; the Test H counts are clarified; `library(format)` is removed; the checksum is computed in Prolog with `library(sha)`.

---

## 0. Rules for the coding agent

1. **Strictly Prolog.** The diagnostic engine, case generator, experiment runner, metric computation and CSV/LaTeX table export are all SWI-Prolog. No Python, MATLAB, Java, CLIPS, Drools or ML runtimes anywhere in the pipeline. Shell scripts may only call `swipl`.
2. **Never invent results.** Every number written to `results/` must come from running `experiments/run_all.pl`. Do not hand-edit result files.
3. **Locked test set.** Once `data/cases_locked.pl` is generated (Milestone M5), do not change rules, thresholds or weights to improve locked-set scores. Tune only on `data/cases_dev.pl`. Any change after locking goes into `docs/CHANGELOG.md` with a reason, and all experiments are rerun.
4. **Record failures.** When a test fails, add an entry to `docs/TEST_LOG.md` (date, test, failure, cause, fix). The report needs failed tests and the fixes that followed.
5. **Missing is not false.** An observation that is absent is `unknown`. Never derive "normal" or "not abnormal" from absence. See §4.2.
6. **Cuts.** Use a cut only where it is a green cut (it does not change the set of answers). Mark each one with `% CUT: green — reason`. `tests/test_cuts.pl` must show that the full solution set survives (`findall` with and without the cut give the same result).
7. **Declarative first.** Fault knowledge is facts and rules, not if-then-else chains. Procedural code is confined to `main.pl`, `experiments/` and output formatting.
8. **Document every predicate.** Each exported predicate has a PlDoc comment (`%! name(+In, -Out) is det.`) with its meaning, mode and an example. `docs/PREDICATES.md` is generated from these comments or kept in sync with them.

---

## 1. Environment

| Item | Value |
|---|---|
| Prolog | SWI-Prolog ≥ 9.0 (record the exact `swipl --version` in `VERSION`) |
| Libraries allowed | `lists`, `apply`, `aggregate`, `pairs`, `option`, `plunit`, `random`, `csv`, `statistics`, `readutil`, `sha` (all part of SWI-Prolog; `format/2,3` are built-in predicates, not a library) |
| SWI-specific features | Only those in the list above, plus `format/3` and `call_cleanup/2`. Each is justified in the report's environment section |
| OS | Developed and tested on the student's machine. Record the OS and version in `VERSION` |
| Entry points | `swipl src/main.pl` (interactive), `swipl -g run_tests -t halt tests/run_tests.pl`, `swipl -g run_all -t halt experiments/run_all.pl` |

---

## 2. Directory layout

```
turbine_es/
├── README.md               install, run, reproduce, expected outputs
├── USER_GUIDE.md           entering observations, queries, reading explanations and scores
├── VERSION                 swipl version, OS, dataset version, git commit
├── SPEC.md                 this file
├── ENGINEERING_DICTIONARY.md
├── src/
│   ├── main.pl             loads everything; CLI: diagnose/1, explain/1, plan/1, run_case/1
│   ├── ontology.pl         components, variables, fault classes, actions, regimes (types)
│   ├── thresholds.pl       threshold/6, reference/3, core_variable/1
│   ├── steam_props.pl      small IAPWS-IF97 table + interpolation (eq. 45, 46)
│   ├── indicators.pl       indicator/3: eqs 1–31, 44–51
│   ├── symptoms.pl         symptom/3: indicator → qualitative symptom (high/low/normal/unknown)
│   ├── defaults.pl         default rules + exceptions (regime-aware)
│   ├── rules_deductive.pl  fault_rule/4: Horn clauses for deductive diagnosis
│   ├── abduction.pl        causes/2, abduce/3, minimal covering sets
│   ├── consistency.pl      component model, conflicts, minimal hitting sets
│   ├── evidence.pl         weight/3, evidence/3, confidence/3 (heuristic)
│   ├── engine.pl           diagnose/3: modes, conflict resolution, result term
│   ├── explain.pl          trace building, human-readable printer, completeness check
│   ├── planner.pl          action/…, prerequisites, priority, safety, verification, validity
│   └── trace_sld.pl        small meta-interpreter producing SLD/unification traces
├── data/
│   ├── schema.md           field definitions (mirrors §5)
│   ├── generator.pl        reproducible case generator (fixed seeds)
│   ├── cases_dev.pl        development set (generated, then frozen)
│   ├── cases_locked.pl     locked test set (generated once, never edited)
│   └── cases_handmade.pl   worked-example cases used in the report traces
├── tests/
│   ├── run_tests.pl
│   ├── test_indicators.pl  test_symptoms.pl  test_rules.pl  test_abduction.pl
│   ├── test_consistency.pl test_defaults.pl  test_evidence.pl test_explain.pl
│   ├── test_planner.pl     test_cuts.pl      test_end_to_end.pl
├── experiments/
│   ├── run_all.pl          runs every configuration, writes results/
│   ├── configs.pl          ablation and sensitivity configurations
│   └── export_tex.pl       writes results/*.tex tables for the report
├── results/                (generated) metrics_*.csv, confusion_*.csv, timing.csv, ablation.csv, sensitivity.csv, traces/*.txt, *.tex
└── docs/
    ├── PREDICATES.md  RULES.md  KNOWLEDGE_ACQUISITION.md  TRACEABILITY.md
    ├── CHANGELOG.md   TEST_LOG.md
```

---

## 3. Knowledge representation

### 3.1 Universal knowledge (rules and facts, the same for every case)
```prolog
component(turbine_train). part_of(Sub, Whole).
% components: steam_supply, control_valve, governor, rotor, journal_bearing,
% thrust_bearing, lube_system, gland_seal, casing_drains, condenser,
% overspeed_protection, sensor(Var)
fault_class(fv_valve, 'Valve/governing-valve fault', control_valve).
fault_class(fn_normal, 'Normal operation', none).
measures(sensor(v_rms), v_rms).            % which sensor produces which variable
threshold(Var, Level, Cmp, Value, Status, SourceKey).   % Level ∈ {warn, severe}, Cmp ∈ {gt, lt, abs_gt} (strict: a limit value belongs to the less severe band, dictionary §4.0)
normal_edge(Var, Direction, Edge).         % dictionary §3 and §4.0; Direction ∈ {high, low, two_sided}
physical_range(Var, Lo, Hi).               % dictionary §4.3
valve_cv(Phi, CvRel).                      % dictionary §4.6
applicable(Symptom, Regime).               % dictionary §4.8
reference(Var, Regime, Value).
core_variable(Var).                        % variables counted in coverage κ (eq. 55)
causes(Fault, Symptom).  excludes(Fault, Symptom).  weight(Fault, Symptom, W).
action(Fault, ActionId, Description).
```

### 3.2 Case-specific facts (one set per case, loaded from `data/`)
```prolog
case(CaseId, Regime, Tags).                       % Tags ⊆ [normal,single,multi,ambiguous,incomplete,noisy,conflicting,instrument]
obs(CaseId, Var, Value).                          % measured value, SI-style units from the dictionary
flag(CaseId, Name, Value).                        % Value ∈ {true, false}, or a list for frozen_vars; no fact = unknown
label(CaseId, Faults).                            % ground-truth list, e.g. [fl_lubrication] or [fn_normal]
expected_actions(CaseId, ActionIds).
provenance(CaseId, synthetic(Seed, GeneratorVersion)).
```
A variable with no `obs/3` fact is **missing**. A variable is never stored with a sentinel value such as `-1` or `0`.

### 3.3 Qualitative layer (four-valued)
```prolog
%! symptom(+Case, ?Symptom, -Status) is nondet.
%  Status ∈ {present(Severity), borderline, absent, unknown}; Severity ∈ {warn, severe}.
```
- The bands are defined in dictionary §4.0. They must cover the whole real line without overlapping, and `test_symptoms.pl` checks this for every threshold row.
- `present` if the indicator crosses the warn threshold for the regime (after defaults and exceptions, §3.5).
- `borderline` if all inputs are observed and the value lies between the normal edge and the warn level. It never fires a rule and never refutes; it adds evidence only and is reported as a watch item.
- `absent` only if every input of the indicator was observed and the indicator is inside the normal range.
- `unknown` if any input is missing (including a missing flag), or the only sensor involved is suspected faulty (§4.4).
- **Not evaluated:** a symptom not applicable in the stated regime (dictionary §4.8) has no solution in `symptom/3`; the trace records `not_evaluated(Name, regime(R))`. It neither fires nor refutes.

### 3.4 Deductive rules (shape)
```prolog
%! fault_rule(?RuleId, ?Fault, +Case, -Support) is nondet.
%  One clause per mechanism group (dictionary §6.1); RuleId = mechanism id.
fault_rule(m_fl_cooling, fl_lubrication, C, Support) :-
    symptom(C, oil_temp_high, present(L)),
    exclusions_clear(fl_lubrication, C, Unverified),   % none present; collects unknown/borderline ones
    Support = [symptom(oil_temp_high, present(L)) | Unverified].

%! exclusions_clear(+Fault, +Case, -Unverified) is semidet.
%  Fails if any excludes(Fault, S) has status present(_). Otherwise returns
%  [unverified_exclusion(S) ...] for exclusions whose status is unknown or borderline.
%  It tests the status value positively and never applies \+ to a symptom whose status could be unknown.
```
Requirements: (a) each clause has a unique `RuleId` equal to its mechanism id; (b) it returns `Support`, so the explanation can show which symptoms and unverified exclusions were used; (c) exclusions follow dictionary §6.3 rule 1. In the single-fault rule an exclusion blocks the rule only when it is `present`. Multi-fault sets follow §6.3 rule 3, which `consistency.pl` implements, not the rules. List every rule in `docs/RULES.md` (RuleId, fault, conditions, exclusions, source key).

### 3.5 Defaults and exceptions (`defaults.pl`)
Pattern: `normally(RuleOrSymptom, Case)` holds unless `exception(RuleOrSymptom, Case, Reason)` is **positively** established.

| Id | Default | Exception (needs positive evidence) | Safety note |
|---|---|---|---|
| d1 | Low ṁ_s or low P_sh relative to the full-load reference is abnormal | `regime(part_load)`, `startup` or `shutdown`: use the scaled reference (eq. 44) | — |
| d2 | V_rms above the alarm limit indicates a mechanical symptom | `regime(startup)` or `regime(shutdown)` and N_r inside the critical-speed band 1700–2100 rpm (dictionary §4.10): report as `transient`, not as a fault | Never suppresses the **severe** level |
| d3 | High P_ex indicates F_C | `regime(startup)` and `flag(C, vacuum_established, false)`. A missing flag does not trigger the exception | — |
| d5 | A sensor reading is trusted | Var listed in `flag(C, frozen_vars, L)`, an impossible value or redundant disagreement: discount it and raise F_I | — |

**Safety rule (hard constraint):** an exception may lower a `warn` to `transient` or `expected`. It may **never** suppress a `severe` symptom. There are no exceptions to this rule. The rule is enforced in `symptom/3` and tested in `test_defaults.pl`. An unknown regime never triggers an exception.

**Overspeed trip test** (was d4 in 0.1): this is not an exception. Regime `trip_test` has its own threshold rows (dictionary §4.1, §4.4). Speed up to 1.01 N_trip is expected; above that, or `trip_not_effective` in any regime, is `present(severe)`. The test outcome is recorded in the trace as `trip_test(pass|fail)`. `test_defaults.pl` covers pass, late trip and failed trip.

---

## 4. Inference engine

### 4.1 Top-level contract
```prolog
%! diagnose(+CaseId, +Config, -Result) is det.
%  Config = config(Modes, Options)
%    Modes   ⊆ [deductive, abductive, consistency]       (ablation switch)
%    Options : evidence(on|off), defaults(on|off), explain(on|off),
%              multi_fault(on|off), threshold_scale(K), coverage_min(Kappa)
%  Result = result(CaseId, Status, Diagnoses, Ranked, Trace, Plan)
%    Status    ∈ {diagnosed, normal, insufficient_evidence, inconsistent_observations}
%    Diagnoses : list of fault-set candidates, e.g. [[fl_lubrication], [fb_bearing, fl_lubrication]]
%    Ranked    : list of Score-FaultSet pairs, best first (heuristic C, eq. 31)
%    Trace     : list of step/2 terms (§6)
%    Plan      : list of plan_item/6 terms (§7), [] if normal
```
`diagnose/3` is deterministic at the top. Inside, all candidate diagnoses are collected with `findall/3` or `setof/3`. Nothing is pruned by a cut.

### 4.2 Negation and missing data
- Use `\+` (negation as failure) **only** over closed, fully known relations (e.g. `\+ member(...)`, `\+ fault_class(X, _, _)` for validation).
- Never use `\+ symptom(C, S, present(_))` to mean "S is not present". Retrieve the status and test its value (`absent`, `borderline`, `unknown`), as in `exclusions_clear/3`.
- Coverage κ (eq. 55) gates `normal`: if no fault is found **and** κ ≥ `coverage_min` → `normal`; otherwise → `insufficient_evidence`, and the trace lists the missing core variables.

### 4.3 The three modes
1. **Deductive**: `findall(F-R-Supp, fault_rule(R, F, C, Supp), Fired)`. Every fired rule is kept.
2. **Abductive** (eq. 34, dictionary §5.7): let Obs⁺ be the set of present symptoms. Search fault sets H in order of increasing size, up to `max_faults` (default 3), that satisfy dictionary §6.3 rule 4: (a) every present symptom is caused by some fault in H; (b) no fault in H is refuted (a fault is refuted when every one of its mechanism groups has at least one `absent` member); (c) H passes set-level exclusion (rule 3): an excluded present symptom is acceptable when another fault in H causes it, so {F_B, F_L}, {F_V, F_G}, {F_V, F_E} and {F_T, F_D} are all reachable; (d) H is subset-minimal. Symptoms that are `unknown` or `borderline` neither confirm nor refute. `test_abduction.pl` must contain each of these four pairs as a positive case.
3. **Consistency-based** (eq. 35): the component model gives `expected(Component, ok, Symptom, absent)`. A conflict is a minimal set of components whose `ok` assumptions together predict `absent` for some symptom that is `present`. Compute the minimal hitting sets of the conflicts (bounded, clear recursive implementation) and map each component to its fault class with `fault_class/3`. Candidates from the other modes that are inconsistent with the observations are rejected and recorded in the trace (`step(rejected, ...)`).

### 4.4 Instrumentation first
Before any mode runs, `suspect_sensor(C, Var, Reason)` evaluates `frozen`, physical impossibility (outside `physical_range/3`), redundant disagreement (eq. 50) and the power residual (eq. 47). Symptoms that depend **only** on a suspect sensor become `unknown` and add a `sensor_disagreement`-type symptom. F_I is then diagnosed by its own rules. The trace shows both the discount and the reason.

### 4.5 Conflict resolution when several faults fire
Order candidates by:
1. Consistency (inconsistent candidates are removed, not ranked).
2. Safety severity: any candidate with a `severe` symptom on F_O, F_D or F_L ranks first.
3. Parsimony (smaller sets first).
4. Evidence C (eq. 31).
5. Tie → keep **all** tied candidates and set `ambiguous` in the trace. Never pick one silently.

In single-fault mode (`multi_fault(off)`) the top candidate is the answer, but the ranked alternatives stay in `Ranked` and in the explanation.

### 4.6 Evidence (`evidence.pl`)
- e_i (eq. 51) in [0, 1] from the symptom's normalised deviation. Severity `severe` → e_i = 1. `borderline` symptoms contribute their (< 1) e_i, so they can reorder candidates but cannot create one.
- w = 1.0 for primary symptoms and 0.5 for supporting ones (`M` and `s` in dictionary §6.2). The weights are a design parameter, varied in the sensitivity study.
- E(H) for a set H is the sum over the union of symptoms covered. C is normalised over the candidates of that case only.
- Wording in code comments, output and the report: "evidence score" and "relative confidence". Never "probability".
- Evidence **ranks** logically valid candidates. It never creates a diagnosis that no logic mode derived (with `evidence(off)` the ranking falls back to parsimony and then alphabetical order, with the tie flagged).

### 4.7 SLD and unification traces (`trace_sld.pl`)
A meta-interpreter `solve_traced(Goal, Depth, Trace)` over the clauses of `rules_deductive.pl`, `symptoms.pl` and `indicators.pl` that records each resolution step: goal selected, clause head used, most general unifier (bindings), new resolvent. Builtins are called directly and recorded as `builtin(G)`. Used for the report's two worked inference traces and for `explain/1` in verbose mode. The output is written to `results/traces/sld_<case>.txt`.

---

## 5. Dataset (`data/generator.pl`)

### 5.1 Schema (one record = these facts)
| Field | Prolog fact | Notes |
|---|---|---|
| Case id | `case(Id, Regime, Tags)` | `Id` = `dev_0001`, `lk_0001`, `hm_01` |
| Observed variables | `obs(Id, Var, Value)` | omitted when missing |
| Flags | `flag(Id, Name, Value)` | three-valued; every generated case records `trip_cmd`, `drain_alarm` and `frozen_vars` explicitly unless the case is meant to lack them |
| Ground truth | `label(Id, Faults)` | sorted list |
| Expected actions | `expected_actions(Id, Actions)` | from the planner's fault → action table |
| Missingness and noise | `meta(Id, missing(Vars), noise(SigmaPct))` | |
| Provenance | `provenance(Id, synthetic(Seed, 'gen-1.0'))` | every generated case is labelled synthetic |

### 5.2 Generation
1. Start from the regime reference values (dictionary §1, §4, eq. 44).
2. Inject each labelled fault through a **fault-effect model**: `effect(Fault, Var, Mode, Range)`, e.g. `effect(fl_lubrication, p_o, scale, 0.45-0.70)`. For each injected fault the generator picks **one mechanism group** at random (dictionary §6.1), applies all of its effects, and applies each supporting effect with probability 0.6. The chosen mechanism is recorded in `meta/3` so results can be broken down by mechanism. Test C must include the four exclusion-crossing pairs {F_B, F_L}, {F_V, F_G}, {F_V, F_E} and {F_T, F_D}.
3. Add Gaussian noise: σ = {0, 1, 2, 5} % of the reference value, using the Box–Muller method in Prolog (document it).
2a. **Coupled variables:** after the fault effects, recompute the dependent variables exactly as dictionary §7 says (P_sh, P_1, T_ex, T_l,out, ΔP_v, e_g, V_rms,2). Only steps 5 and 6 below may break these relations on purpose.
4. Missingness: for 18 of the 24 `incomplete` cases, remove k ∈ {1, 2, 3} core variables at random. These test `unknown` handling while κ stays ≥ 0.80. For the other 6, remove k ∈ {5, …, 8}, so κ < 0.80 and the `insufficient_evidence` gate is exercised; their expected status is `insufficient_evidence` unless a complete mechanism group is still present.
5. Conflicting cases: set a redundant sensor or a physically coupled pair inconsistent (e.g. high T_b with a cold oil drain and a normal P_o, or V_rms ≠ V_rms,2).
6. Ambiguous cases: inject only symptoms shared by two classes (e.g. `bearing_temp_high` alone).
7. Seeds: dev = 20261204, locked = 91517. Use `set_random(seed(S))`. Record the seeds in `VERSION` and in the report.

### 5.3 Case distribution (locked set; the dev set uses the same proportions at about 40 %)
| Test | Tag | Locked cases |
|---|---|---|
| A | normal (all regimes) | 30 |
| B | single fault, 12 classes × 12 | 144 |
| C | multiple simultaneous faults (pairs, plus 6 triples) | 30 |
| D | ambiguous | 20 |
| E | incomplete (1–3 missing) | 24 |
| F | noisy (5 % σ) | 24 |
| G | conflicting observations | 16 |
| H | instrumentation faults: **12 new** cases (frozen, impossible value, redundant disagreement, power residual, 3 each). Test H is *evaluated* on these 12 plus the 12 F_I cases already in B, i.e. 24 evaluated, 12 added to the total | 12 |
| **Total** | | **300** |

Tests I (explanations) and J (maintenance validity) run over **all** cases. `cases_handmade.pl` holds about 10 small cases used in the report's worked examples.

---

## 6. Explanation facility (`explain.pl`)

Trace steps (machine-readable, in order):
```prolog
step(observations, [Var=Value, ...])
step(missing, [Var, ...])
step(sensor_check, suspect(Var, Reason) | none)
step(indicator, indicator(Name, Value, eq(N)))
step(symptom, symptom(Name, Status, threshold(Var, Level, Value, SourceKey)))
step(default, applied(Id) | exception(Id, Reason))
step(rule_fired, rule(RuleId, Fault, Support))
step(abduction, candidates(MinimalSets))
step(consistency, conflicts(Sets), rejected(FaultSet, Reason))
step(evidence, scores([FaultSet-C, ...]), note(heuristic))
step(conclusion, Status, FaultSets, ambiguous(Bool))
step(plan, [PlanItemIds])
```
- `explain(CaseId)` prints a numbered, plain-English explanation built from the trace: observations → indicators (with their equation numbers) → symptoms (with thresholds and sources) → rules → abductive and consistency reasoning → score interpretation → recommended action.
- `explanation_complete(Trace)` holds iff the trace contains at least one `symptom` or `missing` step, every diagnosed fault has a `rule_fired` or an `abduction` step, there is a `conclusion` step, and (unless the result is `normal`) a `plan` step. This check drives ER (eq. 42).
- Every trace is also written as a Prolog term to `results/traces/<case>.pl`.

---

## 7. Corrective-maintenance planner (`planner.pl`)

```prolog
%! plan_item(Id, Fault, Action, Priority, Prerequisites, Verification).
%  Priority ∈ {p1_immediate, p2_urgent_24h, p3_planned, p4_next_outage}
%  Prerequisites: list, e.g. [permit_to_work, loto(steam_isolation), unit_tripped]
%  Verification: list of verify(Var, Condition), e.g. verify(p_o, ge(1.3))
safety_constraint(Action, Constraint).   % e.g. no_hot_work_near(lube_system)
```
- Priority comes from the most severe symptom of the fault plus a per-class minimum (F_O and F_D at `severe` → `p1_immediate`; F_E → at least `p3`).
- At least two actions per fault class (inspect/confirm, then correct), each traced to a `RuleId` or an abductive candidate.
- `plan_valid(CaseId, Plan)` holds iff every action belongs to a diagnosed fault, the priority is at least the required level, the prerequisites are non-empty, each verification refers to at least one variable that was abnormal, and no `safety_constraint` is violated. This check drives PV (eq. 43). Test J also compares against `expected_actions/2`.
- Every printed plan ends with: "Decision support only. Execute under the site's authorised procedures, permits and OEM instructions."

---

## 8. Evaluation (`experiments/`)

| Output file | Content |
|---|---|
| `metrics_<config>.csv` | per class: TP, FP, FN, TN, precision, recall, F1. Plus macro-F1, micro-F1, exact-match accuracy, Hamming loss, coverage, ER, PV |
| `confusion_<config>.csv` | single-fault cases: 13 × 13 (+ `insufficient_evidence` column) |
| `by_test.csv` | metrics per test category A–J |
| `false_alarms.csv` | normal cases diagnosed as faulty (Test A) |
| `timing.csv` | per case: CPU ms (median of 50 runs), inferences (`statistics(inferences)`) |
| `ablation.csv` | config × metrics |
| `sensitivity.csv` | threshold_scale k ∈ {0.8, 0.9, 1.0, 1.1, 1.2} × weight scheme ∈ {1/0.5, 1/1, 1/0.25} × noise σ ∈ {0, 1, 2, 5 %} → coverage, FP, FN, macro-F1, mean time |
| `*.tex` | LaTeX tables generated from the CSVs (booktabs), read by the report |

Configurations (`configs.pl`):
- C1 deductive only
- C2 deductive + abductive
- C3 deductive + abductive + consistency
- C4 = C3 + defaults
- C5 = C4 + evidence (**full system**)
- C6 = C5 with `multi_fault(off)`
- C7 = C5 with `explain(off)` (timing cost of explanation)

Multi-label scoring: a prediction counts as the top-ranked fault set (or, for ambiguous results, the union of tied sets; also report "correct label in the candidate set" separately). `fn_normal` is a class. `insufficient_evidence` counts as unanswered (coverage) and is not a TP.

---

## 9. Tests (`tests/`, plunit)

At least these, all deterministic:
- **Indicators:** each computed equation against a hand-calculated value (tolerance 1e-6), including the design-point check in dictionary §5.10.
- **Symptoms:** threshold edges (just below, at and just above each value), regime scaling against the dictionary §4.5 check table, the four-valued status with missing inputs, missing flags giving `unknown`, and `not_evaluated` symptoms for every row of dictionary §4.8.
- **Rules:** one positive and one negative test per RuleId.
- **Abduction:** minimality (no superset is returned when a subset explains), multi-fault cover, unknown does not refute.
- **Consistency:** conflict detection, minimal hitting sets on a 3-conflict example, rejection of an inconsistent candidate.
- **Defaults:** each exception fires only with positive evidence; a `severe` symptom is never suppressed; an unknown regime gives no exception.
- **Missing data:** a case with every variable missing returns `insufficient_evidence`, never `normal`.
- **Cuts:** for every predicate with a `% CUT`, the solution sets with and without the cut are equal.
- **Explanations:** `explanation_complete/1` holds for every diagnosed handmade case. Each required step is present.
- **Planner:** `plan_valid/2` true for each fault class and false for deliberately broken plans.
- **End to end:** every handmade case gives its expected status, diagnosis and plan.

---

## 10. Milestones and acceptance criteria

| M | Deliverable | Done when |
|---|---|---|
| M1 | `ontology.pl`, `thresholds.pl`, `steam_props.pl`, `indicators.pl` + tests | Design-point check passes; all indicator tests are green |
| M2 | `symptoms.pl`, `defaults.pl`, sensor checks + tests | Three-valued status and the default/exception tests are green |
| M3 | `rules_deductive.pl` for all 13 classes + `engine.pl` (deductive mode) + `explain.pl` + `planner.pl` | All handmade single-fault cases diagnosed, explained and planned end to end |
| M4 | `abduction.pl`, `consistency.pl`, `evidence.pl`, `trace_sld.pl` | Multi-fault, ambiguous and conflicting handmade cases behave as specified; SLD traces written |
| M5 | `generator.pl` → `cases_dev.pl`; tuning on dev; then generate and **freeze** `cases_locked.pl` | Dev results recorded; locked file committed; SHA-256 of the file computed in Prolog (`library(sha)`: read the file, `sha_hash(Codes, H, [algorithm(sha256)])`, `hash_atom(H, Hex)`) and stored in `VERSION`. `run_all` checks it before running and stops if it does not match |
| M6 | `experiments/` → `results/` | `run_all` reproduces every CSV and TeX file from a clean checkout |
| M7 | README, USER_GUIDE (≥ 5 example queries), PREDICATES, RULES, TRACEABILITY, TEST_LOG | Another person can reproduce M6 using only the README |

---

## 11. Example queries (for USER_GUIDE and report Appendix B)

```prolog
?- run_case(hm_01).                                      % normal operation
?- diagnose(hm_03, config([deductive,abductive,consistency],[]), R).
?- explain(hm_05).                                       % bearing vs lubrication
?- plan(hm_05).
?- diagnose(hm_07, config([deductive],[]), R).           % multi-fault: deductive only
?- diagnose(hm_07, config([deductive,abductive],[]), R). % same case with abduction
?- run_case(hm_08).                                      % incomplete → insufficient_evidence
?- run_case(hm_09).                                      % conflicting sensors → F_I
?- solve_traced(fault_rule(R, F, hm_05, S), 20, T), print_trace(T).
```
