# Report-writing handover

**For:** the research and report-writing agent preparing the MSc report. That agent has no access to the repository, so this document is meant to be self-contained. Every number is copied from a generated result file and cites that file and the implementation revision that produced it. Where the writer needs a file's full content, §18 lists it for the student to supply.

**Project:** *Development of an Explainable Prolog-Based Expert System for Industrial Steam Turbine Fault Diagnosis and Corrective Maintenance Planning* (MSc KRR Mini-Project 15).
**Prepared:** 2026-12-15, at the implementation freeze. Repository `turbine_es`, branch `phase-1.1-audit-remediation`; final commit in `docs/IMPLEMENTATION_FREEZE.md`.
**Controlling specification:** the original framework (13 pp.), quoted in §1. Page numbers refer to it.

### Rules for the writer

1. **Synthetic data only.** All results come from synthetic cases generated from the same engineering model the system uses. Never present them as plant measurements or as industrial validation (framework §4.1, p. 9; audit AUD-01).
2. **Primary metric.** Strict exact match is the primary case-level result: C5 **92.33 % (277/300)**. Report union-credit exact match (92.67 %) only as a secondary, historical figure.
3. **Report the weak result prominently.** Multi-fault (Test C) strict exact match is **56.67 % (17/30)**.
4. **Confidence is not probability.** Confidence values are *relative heuristic evidence*, normalised over each case's candidates. They are not probabilities and not calibrated.
5. **ER and PV are structural.** They measure structural explanation completeness and structural plan validity, not explanation quality and not engineering suitability of the actions.
6. **Abduction and consistency coincide.** With the default multi-fault configuration they generate identical candidate sets (300/300 locked cases); do not claim independent contributions (AUD-02).
7. **The SLD tracer is restricted.** It is an educational tracer, not a complete proof engine (AUD-11).
8. **Do not invent references, thresholds or validation outcomes.** 26 of 28 threshold rows are engineering assumptions.
9. **State the revision.** Every result you cite should name the revision that produced it (§10.0).
10. **No word limit.** The framework sets none, so do not state one.

---

## 1. Exact academic requirements (framework, verbatim where quoted)

**Title (p. 1):** Development of an Explainable Prolog-Based Expert System for Industrial Steam Turbine Fault Diagnosis and Corrective Maintenance Planning. **Short title:** Prolog-Based Intelligent Industrial Steam Turbine Fault Diagnosis and Maintenance Planning System.

**Executive summary (p. 2):** "Write a 200–300 word executive summary … Do not write a generic textbook abstract." It must state:
1. the industrial steam-turbine context and operational consequence of undetected faults;
2. the specific diagnostic and maintenance-planning problem;
3. the KRR concepts used;
4. the engineering variables and formal knowledge representation adopted;
5. the strictly Prolog implementation;
6. the dataset/test-case construction;
7. the experimental validation protocol;
8. the principal quantitative results obtained;
9. the contribution and limitations.

"The final version must not claim results that were not actually measured." It goes before Section 1, with the contents list (checklist, p. 12).

**Aim (§1.6, p. 3):** "To build and test an explainable Prolog expert system that uses logic-based knowledge and reasoning to diagnose industrial steam-turbine faults and recommend appropriate corrective maintenance actions."

**Research questions (§1.7, pp. 3–4): "Answer the following questions experimentally and analytically:"**
- RQ1. How accurately can the expert system diagnose predefined steam-turbine fault classes from engineering observations?
- RQ2. How should thermodynamic, fluid, mechanical and control knowledge be represented for symbolic reasoning?
- RQ3. How effectively do Horn clauses, unification and SLD resolution support multi-symptom diagnosis?
- RQ4. How does the system behave when observations are incomplete, noisy or conflicting?
- RQ5. How can abductive reasoning generate plausible fault hypotheses from observed symptoms?
- RQ6. How can consistency-based reasoning reject diagnoses inconsistent with observations?
- RQ7. How should default rules and exceptions be represented without producing unsafe conclusions?
- RQ8. How can weighted or probabilistic evidence complement, without replacing, logical reasoning?
- RQ9. How can the system generate an auditable explanation for each diagnosis?
- RQ10. How can diagnostic conclusions be transformed into corrective-maintenance recommendations?
- RQ11. What trade-offs exist among knowledge-base expressiveness, inference coverage, reasoning time and maintainability?
- RQ12. How reproducible and extensible is the resulting strictly-Prolog software application?

**Specific objectives (§1.8, p. 4): "The completed project should:"**
1. review industrial steam-turbine architecture and operating principles;
2. classify credible turbine, valve, bearing, lubrication, seal, condenser/interface and instrumentation faults;
3. identify measurable variables and diagnostic symptoms for each fault class;
4. formulate engineering relationships used to derive diagnostic indicators;
5. construct an ontology/predicate vocabulary for turbine components, observations, faults and actions;
6. encode selected knowledge in first-order and Horn-clause form;
7. implement the knowledge base strictly in Prolog;
8. demonstrate unification and SLD-resolution traces;
9. implement deductive diagnosis;
10. implement abductive diagnosis;
11. implement consistency-based diagnosis;
12. represent defaults and exceptions explicitly;
13. implement evidence weighting or confidence without replacing logical entailment;
14. implement an explanation facility that exposes rules and observations used;
15. construct corrective-maintenance rules linked to diagnosed faults;
16. document the software architecture and development process;
17. create a reproducible labelled test dataset or benchmark case set;
18. test normal, single-fault, multiple-fault, ambiguous, incomplete and conflicting cases;
19. quantify diagnostic performance and reasoning performance;
20. assess explanation quality and maintenance-plan validity;
21. evaluate expressiveness, coverage, tractability and reproducibility;
22. critically discuss limitations and future extensions.

**Literature (§1.9, p. 4):**
- "Target 70–90 unique scholarly sources."
- "Recommended distribution: Introduction 8–12; steam-turbine engineering 10–15; KRR and logic 10–15; fault diagnosis 15–20; Prolog/expert systems 8–12; maintenance planning 8–12; evaluation/explainable AI 8–12."
- "At least 60% should be recent peer-reviewed literature where the topic permits."
- "Manage references with EndNote and format the final reference list in APA 7th edition."
- Research-gap table (§1.5, p. 3) with columns: prior approach, engineering system, reasoning method, representation, uncertainty treatment, explanation capability, maintenance planning, limitation, and gap addressed by this project. "Do not invent gaps; derive them from the reviewed literature."

**Equations (§2.4, p. 5):** "The project must contain at least 25 meaningful equations; 35–45 are recommended. Equations must support engineering interpretation or KRR reasoning rather than being inserted only to increase count." The framework supplies eqs. (1)–(43) (pp. 5–7). For eqs. (27)–(31): "The student must specify whether these quantities are heuristic scores, probabilities, or both; they must not be presented as probabilities without justification." For eqs. (32)–(33): "Use Bayesian expressions only if probabilities are estimated or explicitly treated as assumptions." §2.4.7 requires "the formalization of a diagnosis as a hypothesis set H such that KB ∪ H ⊨ Obs, with minimality criteria stated explicitly". For consistency-based diagnosis, "Diag" must "restore consistency between knowledge, observations and fault assumptions". "Define all logical symbols used."

**Reasoning (§2.6, p. 7):** "Demonstrate unification, SLD resolution, deductive inference, abductive hypothesis generation, consistency checking, default reasoning and conflict handling. Students must include at least two worked inference traces showing how an observation becomes a diagnosis."

**Seven-section report structure (framework headings, pp. 3–11; deliverable 1 "a seven-section research report", p. 10):**

| § | Title (verbatim) | Sub-sections |
|---|---|---|
| 1 | Introduction | 1.1 Engineering Context · 1.2 Fault-Diagnosis Context · 1.3 KRR Context · 1.4 Problem Statement Framework · 1.5 Research Gap Framework · 1.6 Aim · 1.7 Research Questions · 1.8 Specific Objectives · 1.9 Literature Requirement |
| 2 | Theoretical Foundation and Knowledge Representation | 2.1 Industrial Steam-Turbine Engineering Foundation · 2.2 Fault Universe · 2.3 Observation Vector · 2.4 Required Mathematical Formulation (2.4.1 Steam-Turbine Thermodynamics · 2.4.2 Flow and Fluid Indicators · 2.4.3 Rotor, Bearing and Vibration Indicators · 2.4.4 Lubrication and Thermal Indicators · 2.4.5 Diagnostic Normalization and Evidence · 2.4.6 Bayesian and Logical Diagnosis · 2.4.7 Abductive and Consistency-Based Diagnosis · 2.4.8 Diagnostic Performance) · 2.5 Knowledge Representation Requirements · 2.6 KRR Reasoning Requirements |
| 3 | Design and Development of the Prolog Expert System | 3.1 System Requirements · 3.2 System Architecture · 3.3 Knowledge Acquisition and Validation · 3.4 Strict Prolog Implementation · 3.5 Inference Engine · 3.6 Evidence and Uncertainty · 3.7 Corrective Maintenance Planner · 3.8 Explanation Facility |
| 4 | Dataset, Experimental Methodology and Evaluation | 4.1 Dataset Framework · 4.2 Experimental Cases (Tests A–J) · 4.3 Experimental Protocol · 4.4 Evaluation · 4.5 Ablation and Sensitivity Analysis · 4.6 Research-Question Traceability |
| 5 | Expert-System Software Development, Documentation and Reproducibility | 5.1 Development Environment · 5.2 Development Procedure · 5.3 Software Testing · 5.4 Reproducibility · 5.5 User Documentation |
| 6 | Assessment Framework and Research Deliverables | 6.1 Required Technical Deliverables · 6.2 Required Tables · 6.3 Required Figures · 6.4 KRR Assessment Criteria · 6.5 Engineering Assessment Criteria · 6.6 Software Assessment Criteria |
| 7 | Conclusion and Final Project Specification | Demonstrate the chain "Steam-Turbine Observations → Knowledge Representation → Logical Reasoning → Fault Diagnosis → Explanation → Corrective [maintenance]". "Critically state what the expert system can diagnose, what evidence supports each conclusion, where the reasoning is uncertain, which cases remain outside the knowledge base, and what engineering or software limitations remain. The conclusion must answer all research questions without introducing unsupported claims." |

**Interpretation for Section 6 [I, confirm with the supervisor].** The framework's §6 specifies deliverables, tables, figures and assessment criteria rather than results. The results belong in §4.4–4.6. Report Section 6 is therefore best written as a *critical self-assessment of the delivered system against the KRR (§6.4), engineering (§6.5) and software (§6.6) criteria*, with an inventory of the deliverables, tables and figures.

**Required tables (§6.2, p. 11):** literature synthesis; fault taxonomy; variable dictionary; mathematical-model table; predicate catalogue; rule catalogue; knowledge-source traceability; dataset schema; case distribution; test matrix; confusion matrix; performance metrics; ablation results; explanation-quality assessment; maintenance-plan validation; RQ traceability.

**Required figures (§6.3, p. 11):** steam-turbine functional architecture; fault taxonomy; observation-to-diagnosis workflow; knowledge-representation model; Prolog architecture; inference trace; explanation workflow; experimental protocol; confusion matrix or performance plot; final diagnosis-to-maintenance decision chain. "Use LaTeX/TikZ for conceptual diagrams where appropriate and ensure no figure is clipped."

**Appendices (pp. 11–13):** A Predicate Reference Framework; B Suggested Prolog Queries; C Engineering Variable and Threshold Dictionary ("No undefined symbol is permitted"); D Extended Mathematical Formulation; E Knowledge-Base Specification; F Validation and Test Cases; G Dataset Documentation; H Software Traceability Matrix; I Supplementary Results; J Complete Prolog Source Code; K Final Submission Checklist.

**Assessment criteria (§6.4–6.6, p. 11):**
- **KRR:** correctness of formal representation, logical validity, inference completeness, treatment of defaults/exceptions, abductive and consistency-based reasoning, explainability, conflict handling, expressiveness and tractability.
- **Engineering:** physical plausibility, dimensional consistency, correct interpretation of turbine variables, fault coverage, maintenance-action appropriateness, treatment of operating regimes and engineering limitations.
- **Software:** modularity, strict Prolog compliance, readability, predicate design, testing, documentation, reproducibility, error handling and traceability.

The full requirement-by-requirement matrix, with status and outstanding work, is `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` (supply it to the writer).

---

## 2. Recommended detailed report outline

Evidence pointers refer to sections of this handover.

- **Front matter.** Title page (full and short title). Executive summary, 200–300 words, elements 1–9 above. Use: 13 fault classes; 25 variables; 24 Horn rules; three reasoning modes; 300 locked synthetic cases; strict exact match 92.33 %; Test C 56.67 %; ER and PV structural; no industrial validation. Then the contents list.
- **1 Introduction.**
  - 1.1 Turbine context, from the literature.
  - 1.2 Diagnosis framing. Define symptom, abnormal condition, fault hypothesis, root cause and maintenance action, and map each to §5 of this handover.
  - 1.3 Critical KRR discussion. Link each concept to a feature (§3, §5), with the audit's qualifications.
  - 1.4 Problem statement.
  - 1.5 Gap table, from the literature.
  - 1.6 The aim, verbatim.
  - 1.7 The RQs, verbatim.
  - 1.8 The objectives, verbatim.
  - 1.9 Literature method: EndNote and APA 7.
- **2 Theory and KR.**
  - 2.1 Turbine foundation and the regimes (§4.6).
  - 2.2 Fault universe (§4.1): exactly the framework's 13 classes, no refinement.
  - 2.3 Observation vector (§4.2): measured, calculated, reference and inferred quantities.
  - 2.4 Mathematical formulation (§4.4): eqs. 1–55 with classes and conventions, plus the formal definitions of §5.
  - 2.5 Concept → predicate mapping (§5.1).
  - 2.6 Reasoning, with the two worked traces (§7).
- **3 Design.**
  - 3.1 FR/NFR, inputs and outputs, user roles. *Not yet written; derive from §3 and the SPEC.*
  - 3.2 Architecture (§3.1).
  - 3.3 Knowledge acquisition table (§17.3).
  - 3.4 Predicate catalogue and the Prolog features used: recursion, backtracking, unification, cuts, NAF, meta-predicates (§6).
  - 3.5 Inference engine, conflict resolution and cut justification (§5.6, §6).
  - 3.6 Evidence and uncertainty: origin, normalisation, no calibration (§5.7).
  - 3.7 Planner (§13).
  - 3.8 Explanation facility (§7).
- **4 Dataset and evaluation.**
  - 4.1 Dataset (§8).
  - 4.2 Tests A–J (§9).
  - 4.3 Protocol, seeds and distribution (§8.3, §9).
  - 4.4 Results (§10).
  - 4.5 Ablation and sensitivity (§11), plus the multi-fault analysis (§12).
  - 4.6 RQ traceability table with conclusions (§15.3).
- **5 Software.**
  - 5.1 Environment (§18).
  - 5.2 Actual development sequence, including Phase 1, the independent audit and Phase 1.1 (§14, §18).
  - 5.3 Testing, including failed tests and fixes (§14).
  - 5.4 Reproducibility (§18).
  - 5.5 User documentation (§18.1, `USER_GUIDE.md`).
- **6 Assessment against the framework criteria [I].**
  - Deliverables inventory.
  - KRR criteria: strengths, plus the AUD-02, -03, -11 qualifications.
  - Engineering criteria: AUD-05, eq. 13 proxy, interval-scale ratios, assumptions.
  - Software criteria: tests, checksum gate, Phase 1.1 corrections, G40 and AUD-16 limits.
- **7 Conclusion.**
  - The complete chain, shown on one example (hm_05 or `lk_0200`).
  - Each RQ answered from §15.3.
  - What the system can diagnose; what lies outside the knowledge base (§15.2).
  - Limitations and future work.
- **Appendices A–K** (§16).

---

## 3. Technical description of the implemented system

### 3.1 Architecture

Everything is strictly SWI-Prolog 10.1.5: 18 source files, 17 modules plus `main.pl`. The framework's layers map onto the modules as follows:

| Framework layer (§3.2) | Modules | Responsibility |
|---|---|---|
| Sensor/Case Observations | `case_db.pl`, files in `data/` | Case store: `case/3`, `obs/3`, `flag/3`, `label/2`, `expected_actions/2`, `meta/3`, `provenance/2`. A variable without `obs/3` is *missing*; a flag without `flag/3` is *unknown* |
| Pre-processing and Diagnostic Indicators | `steam_props.pl`, `numeric.pl`, `indicators.pl` | Steam-table interpolation; `indicator/3` evaluates the implemented equations when every input is observed and in domain |
| Engineering + KRR Knowledge Base | `ontology.pl`, `thresholds.pl`, `signatures.pl`, `symptoms.pl`, `defaults.pl`, `rules_deductive.pl`, `planner.pl` (action facts) | Taxonomy, variables, regimes; limit bands; mechanism, cause and exclusion tables; symptoms; defaults; Horn rules; actions |
| Prolog Inference Engine (SLD / Abduction / Consistency) | `rules_deductive.pl`, `abduction.pl`, `consistency.pl`, `evidence.pl`, `engine.pl` | Three modes, rejection, ranking, conclusion |
| Explanation Facility | `explain.pl`, `trace_sld.pl` | Plain-English explanation; completeness check; restricted SLD tracer |
| Corrective Maintenance Planner | `planner.pl` | Plan items, priorities, prerequisites, safety constraints, verification; alternative plans for ambiguous conclusions |
| Diagnosis, Confidence, Trace and Recommendation | `engine.pl` `diagnose/3`; `main.pl` CLI | `result(Case, Status, Diagnoses, Ranked, Trace, Plan)` |

### 3.2 Data flow for one case (`engine:diagnose/3`)

1. **Observations** are loaded as facts. Missing means unknown, never false.
2. **Sensor checks first.** `defaults:suspect_sensor/4` flags:
   - frozen channels;
   - physically impossible values;
   - an oil drain colder than the supply (by more than 2 K);
   - redundant vibration-probe disagreement (eq. 50, at or above warn);
   - the shaft-power residual (eq. 47, steady regimes).
3. **Indicators** (eqs. 1–55, §4.4) are computed only when every input is observed and in domain. Otherwise the indicator is unavailable.
4. **Symptoms.** There are 28 symptoms. Each is classified into four bands: `absent`, `borderline`, `present(warn)` or `present(severe)`, plus `unknown`, with a strict comparison at each limit (a limit value belongs to the less severe band).
   - Regime applicability: seven steady-only symptoms are *not evaluated* outside part and full load.
   - Suspect inputs are discounted (default d5): the symptom becomes `unknown`, except that a severe reading is kept unless the value is physically impossible.
   - Regime exceptions: d2 lowers warn to `transient`; d3 lowers warn to `expected`. **Severe is never lowered.**
5. **Candidates** from the selected modes:
   - deductive rules (single faults);
   - abductive subset-minimal covering sets (size ≤ 3);
   - consistency-based minimal hitting sets filtered by the fault model.
6. **Rejection** (consistency mode on): a candidate is removed if it leaves a present symptom unexplained, contains a refuted fault, or fails set exclusion.
7. **Ranking:**
   1. safety class first (a **primary** severe symptom of F_O, F_D or F_L);
   2. then smaller set size;
   3. then higher relative confidence (eq. 31).

   Ties are kept and flagged ambiguous.
8. **Status:**
   - `diagnosed` if any candidate survives;
   - `inconsistent_observations` if symptoms are present, the consistency mode is on, and nothing survives;
   - `insufficient_evidence` if symptoms are present and no mode produced a candidate, or nothing is present but observation coverage κ < 0.80;
   - `normal` if nothing is present and κ ≥ 0.80.
9. **Plan** for the conclusion: alternatives for tied hypotheses since Phase 1.1 (§13).
10. **Trace:** `step/2` terms covering observations, missing data, sensor checks, indicators, symptoms, not-evaluated symptoms, defaults, the trip test, fired rules, abduction candidates, the consistency step, consistency diagnoses (Phase 1.1), evidence, unexplained symptoms, coverage, watch items, conclusion, plan and plan basis. It is printed as numbered English.

### 3.3 Configurations (ablation, `experiments/configs.pl`)

| Config | Modes | Defaults | Evidence | Other |
|---|---|---|---|---|
| C1 | deductive | off | off | — |
| C2 | deductive + abductive | off | off | — |
| C3 | + consistency | off | off | — |
| C4 | all three | **on** | off | — |
| C5 (full system) | all three | on | **on** | — |
| C6 | all three | on | on | `multi_fault(off)` (single-fault mode) |
| C7 | all three | on | on | `explain(off)` |

---

## 4. Mathematical formulation and variable definitions

### 4.1 Fault classes (framework §2.2, unchanged)

| Atom | Name | Component |
|---|---|---|
| `fv_valve` | Valve / governing-valve fault | control_valve |
| `fb_bearing` | Bearing fault | journal_bearing |
| `fl_lubrication` | Lubrication fault | lube_system |
| `fs_seal` | Seal / gland fault | gland_seal |
| `fg_governor` | Governor / control fault | governor |
| `fr_rotor` | Rotor / shaft fault | rotor |
| `fc_condenser` | Condenser / exhaust-side abnormality | condenser |
| `fe_fouling` | Erosion / deposition / fouling | steam_path |
| `ft_steam_condition` | Thermal / steam-condition abnormality | steam_supply |
| `fd_water_induction` | Drainage / water-induction abnormality | casing_drains |
| `fi_instrument` | Instrumentation fault | instrumentation |
| `fo_overspeed` | Overspeed / trip-protection abnormality | overspeed_protection |
| `fn_normal` | Normal operation | none |

### 4.2 Observation variables (`src/ontology.pl`, `src/thresholds.pl`)

Kind `m` means measured; `c` means calculated upstream and supplied as an input (η_t from a performance module, f_v from a spectrum analyser, σ_N from speed-window statistics). Core variables (23) count towards observation coverage κ (eq. 55). Values outside the physical range mark the sensor suspect (`impossible_value`).

| Atom | Symbol | Name | Unit | Kind | Core (kappa) | Physical range |
|---|---|---|---|---|---|---|
| `p_in` | P_in | Inlet (throttle) steam pressure | bar(a) | m | yes | 0 to 120 |
| `t_in` | T_in | Inlet steam temperature | degC | m | yes | 0 to 600 |
| `p_1` | P_1 | First-stage (wheel-chamber) pressure | bar(a) | m | yes | 0 to 80 |
| `p_ex` | P_ex | Exhaust (condenser) pressure | kPa(a) | m | yes | 1 to 110 |
| `t_ex` | T_ex | Exhaust temperature | degC | m | yes | 0 to 150 |
| `m_s` | m_s | Steam mass flow | kg/s | m | yes | 0 to 40 |
| `n_r` | N_r | Rotational speed | rpm | m | yes | 0 to 4000 |
| `p_sh` | P_sh | Measured shaft power | MW | m | yes | -1 to 35 |
| `p_o` | P_o | Lube-oil header pressure | bar(g) | m | yes | 0 to 5 |
| `t_b` | T_b | Bearing metal temperature (hottest pad) | degC | m | yes | 0 to 200 |
| `t_l_in` | T_l,in | Oil supply temperature | degC | m | yes | 0 to 120 |
| `t_l_out` | T_l,out | Oil drain temperature | degC | m | yes | 0 to 150 |
| `dp_v` | dP_v | Control-valve pressure drop | bar | m | yes | 0 to 70 |
| `x_v` | x_v | Valve command / opening | % | m | yes | 0 to 100 |
| `e_g` | e_g | Governor speed-error signal | % | m | no | -100 to 100 |
| `sigma_n` | sigma_N | Standard deviation of speed over a window | rpm | c | yes | 0 to 500 |
| `v_rms` | V_rms | Bearing-housing vibration velocity (RMS) | mm/s | m | yes | 0 to 50 |
| `v_rms_2` | V_rms,2 | Redundant vibration probe | mm/s | m | no | 0 to 50 |
| `a_rms` | a_rms | High-frequency acceleration (RMS) | m/s^2 | m | yes | 0 to 500 |
| `f_v` | f_v | Dominant vibration order | order | c | yes | 0 to 20 |
| `eta_t` | eta_t | Isentropic efficiency | - | c | yes | 0.3 to 0.95 |
| `dt_case` | dT_case | Top-bottom casing temperature difference | K | m | yes | -20 to 150 |
| `z_ax` | z_ax | Rotor axial (thrust) position | mm | m | yes | -3 to 3 |
| `w_oil` | w_oil | Water content of lube oil | ppm | m | yes | 0 to 20000 |
| `p_gl` | P_gl | Gland-steam header pressure | kPa(g) | m | yes | -50 to 200 |

Flags (three-valued; a missing flag is unknown, not false): `trip_cmd`, `drain_alarm`, `vacuum_established` (true/false), `frozen_vars` (list).

### 4.3 Reference values

| Name | Value |
|---|---|
| `n_ref` | 3000 |
| `n_trip` | 3300 |
| `t_b_ref` | 85 |
| `p_o_ref` | 1.5 |
| `t_l_in_ref` | 45 |
| `dt_l_ref` | 15 |
| `v_ref` | 2.3 |
| `eta_clean` | 0.84 |
| `eta_m` | 0.97 |
| `m_s_rated` | 24 |
| `p1_per_flow_clean` | 1.75 |
| `p_sh_rated` | 24.28 |
| `dp_v_design` | 2.5 |
| `dp_v_min` | 1.5 |
| `dp_v_slope` | 55 |
| `x_v_trip_closed` | 2.0 |
| `coverage_min` | 0.8 |
| `epsilon` | 1.0e-09 |

Load-scaled references (eq. 44, λ = ṁ_s/24):
- ṁ_s,ref = 24λ kg/s;
- P_1,ref = 1.75 ṁ_s bar(a);
- P_sh,ref = 24.28λ MW;
- ΔP_v,ref = max(1.5, 2.5 + 55(1 − λ)) bar;
- x_v,ref from the inverse valve characteristic: C_v,rel(φ) = 0, 0.16, 0.38, 0.66, 1.00, 1.45 at φ = 0, 0.2, 0.4, 0.6, 0.8, 1.0.

**Reference machine (assumption):** 24 MW, 3000 rpm, 60 bar(a) / 480 °C inlet, 8 kPa(a) exhaust, 24 kg/s rated flow, η_t = 0.84, η_m = 0.97.

**Design-point check:**
- h_in = 3375.02 kJ/kg;
- x_s = 0.8155;
- Δh_s = 1241.5 kJ/kg;
- Δh_a = 1042.9 kJ/kg;
- Ẇ_t = 25.03 MW;
- power residual 0;
- torque ≈ 77.3 kN·m at ω = 314.16 rad/s (`tests/test_indicators.pl`).

### 4.4 Equation inventory (55 numbered; framework eqs. 1–43 plus project additions 44–55)

Classes: **1** directly used in diagnosis · **2** pre-processing feeding diagnosis · **3** evidence ranking · **4** evaluation · **5** generation only · **6** display only · **7** implemented but unused · **8** not implemented (report-only) · **9** equivalent to another equation. Source: `docs/EQUATION_AUDIT.md`, Phase 1.

| # | Equation | Class | Implementation | Units and checks | Notes |
|---|---|---|---|---|---|
| 1 | Π_s = P_in/P_ex | 6 | `indicators:indicator(C, pressure_ratio, V)` | P_ex converted kPa → bar (÷100); dimensionless. Test `design_point:pressure_ratio` (750) | No symptom uses it |
| 2 | Ẇ_t = ṁ_s (h_in − h_ex) | 2 | `internal_power` | kg/s × kJ/kg = kW, ÷1000 → MW. Test `internal_power` (25.03 MW) | Feeds eq. 47 |
| 3 | η_t = (h_in − h_ex,a)/(h_in − h_ex,s) | 2 | Used inversely: Δh_a = η_t (h_in − h_ex,s) in `enthalpy_drop` | Dimensionless | η_t is an observed input from upstream performance software (dictionary §3); the system does not compute η_t |
| 4 | Ẇ_sh = τω | 9 (≡ 6) | — | — | Same relation as eq. 6 |
| 5 | ω = 2πN_r/60 | 6 | `omega` | rpm → rad/s. Test `omega` (100π) | Used only by the display-only torque |
| 6 | P_sh = τω (τ = P_sh/ω) | 6 | `torque` | MW × 10⁶ / (rad/s) = N m. Test `torque` (≈ 77 kN m) | Fails at ω = 0 (torque then unknown) |
| 7 | Δh_t = h_in − h_ex | 2 | `isentropic_drop`, `enthalpy_drop` | kJ/kg. Tests `isentropic_drop`, `actual_drop` | Feeds eq. 2 |
| 8 | Q̇ = ṁ c_p ΔT | 8 | — | — | Report-only |
| 9 | ṁ = ρAv | 8 | — | — | Report-only |
| 10 | Re = ρvD_h/μ | 8 | — | — | Report-only |
| 11 | Ma = v/a | 8 | — | — | Report-only |
| 12 | ΔP_v = P_u − P_d | 8 | — | — | ΔP_v is a measured input (`dp_v`) |
| 13 | Q_v = C_v √(ΔP_v/SG) | 2 | `expected_valve_flow`, `cv_rel/2`, `valve_cv/2` | Normalised: C_v,rel(φ) √(ΔP_v/2.5 bar); dimensionless. Tests `expected_flow`, `check_table`, `zero_residual_at_reference` | **Applicability:** the liquid-sizing form. Steam is compressible, and the valve is choked when ΔP_v/P_in exceeds roughly 0.45–0.5; ΔP_v,ref is 35.5 bar at λ = 0.4 with P_in = 60 bar (ratio 0.59), so in part load the real valve would be choked and flow would not follow √ΔP. Because x_v,ref is derived from the same characteristic, r_Q = 0 at every reference point, but the sensitivity of r_Q to a valve fault is not physical. Dictionary §4.6, §5.2 state this as a proxy |
| 14 | φ_v = x_v/100 | 2 | `valve_fraction` | % → fraction. Test `valve_fraction` | |
| 15 | r_Q = (Q_v − Q_ref)/Q_ref | 1 (instance of 27) | `valve_flow_residual` → symptom `valve_flow_residual_high` | Dimensionless; Q_ref = λ. Test `valve_residual` | F_V primary |
| 16 | V_rms = √(Σv_i²/n) | 8 | — | — | Pre-processing outside the system; V_rms is an observed input. **Documentation corrected** (§4) |
| 17 | a_rms = √(Σa_i²/n) | 8 | — | — | As eq. 16 |
| 18 | e_N = (N_r − N_ref)/N_ref | 1 (instance of 27) | `speed_error` → symptom `speed_offset` | rpm/rpm. Test `speed_error` | F_G primary |
| 19 | e_b = (T_b − T_b,ref)/T_b,ref | 6 (instance of 27) | `bearing_temp_dev` | **Ratio on the Celsius scale** (§3.1) | Display-only; the symptom uses the T_b band |
| 20 | e_o = (P_o − P_o,ref)/P_o,ref | 6 (instance of 27) | `oil_pressure_dev` | **Ratio on gauge pressure** (§3.1) | Display-only |
| 21 | K_v = V_rms/V_ref | 6 | `vibration_ratio` | mm/s ÷ mm/s. Test `vibration_ratio` | Display-only; the symptom uses the V_rms band |
| 22 | ΔT_l = T_l,out − T_l,in | 1 | `oil_temp_rise` → `oil_temp_rise_high` | K (difference: scale-independent). Test `oil_rise` | F_L primary |
| 23 | Q̇_l = ṁ_l c_p,l ΔT_l | 8 | — | — | Report-only |
| 24 | η_HX | 8 | — | — | Report-only |
| 25 | R_th | 8 | — | — | Report-only |
| 26 | P_l,dev = abs(P_l − P_l,ref)/P_l,ref | 6 (instance of 29) | `oil_pressure_abs_dev` | Gauge-pressure ratio (§3.1) | Display-only |
| 27 | r_x = (x − x_ref)/x_ref | 2 (general form) | `rel_dev/3` | Test `rel_dev` | General form of eqs. 15, 18–20, 47, 48; its use is counted through them |
| 28 | z_x = (x − μ)/σ | 7 | `zscore/4` | Tests `zscore`, `zscore_bad_sigma` | Never called by the reasoning; no μ, σ are estimated |
| 29 | d_x = abs(x − x_ref)/max(abs(x_ref), ε) | 6 (general form) | `abs_dev/3` | Tests `abs_dev`, `abs_dev_zero_ref` | Used only by the display-only eq. 26; eq. 50 has the same form but is implemented directly |
| 30 | E(F) = Σ w_i e_i | 3 | `evidence:evidence/4,5` | Dimensionless | Implemented per fault **set**: Σ over symptoms of the largest w·e among the set's faults (dictionary 8.7, 8.18). Tests in `test_evidence.pl` |
| 31 | C(F) = E(F)/(Σ E + ε) | 3 | `evidence:confidence/4,5` | Dimensionless; relative to the case's candidates | Heuristic, not a probability. Test `confidence_relative` |
| 32 | Bayes' rule | 8 | — | — | Not implemented by design: no calibrated probabilities |
| 33 | Chain rule | 8 | — | — | As eq. 32 |
| 34 | KB ∪ H ⊨ Obs⁺ | 1 | `abduction:abduce/3` | — | `test_abduction.pl` |
| 35 | KB ∪ Obs ∪ Diag ⊭ ⊥ | 1 | `consistency:consistent_diagnoses/3`, `reject/4` | — | `test_consistency.pl` |
| 36 | Accuracy = (TP + TN)/N | 4 | `metrics:per_class_ext/2` (added in this phase) | — | `test_metrics:per_class_accuracy` |
| 37 | Precision | 4 | `metrics:per_class/2` | 0/0 → 0 | `test_metrics` |
| 38 | Recall | 4 | `metrics:per_class/2` | 0/0 → 0 | `test_metrics` |
| 39 | F1 | 4 | `metrics:per_class/2` | 0/0 → 0 | `test_metrics` |
| 40 | Coverage | 4 | `metrics:summarise/2` | — | `test_metrics` |
| 41 | T_mean | 4 | `summarise/2` (`mean_ms`); medians in `run_all.pl:time_case/4` | ms, machine-dependent | `test_metrics` |
| 42 | ER | 4 | `summarise/2` + `explain:explanation_complete/1` | Structural completeness | `test_metrics`, `test_explain` |
| 43 | PV | 4 | `summarise/2` + `planner:plan_check/4` | Structural validity | `test_metrics`, `test_planner` |
| 44 | λ = ṁ_s/ṁ_s,rated | 2 (also 5) | `load_fraction`; `reference_at/3` | kg/s ÷ kg/s. Tests `load_fraction`, `check_table` | Scales references; generator uses it for the operating point |
| 45 | h_ex,s = h_f + x_s h_fg | 2 | `steam_props:isentropic_exhaust_enthalpy/4`, indicator `h_ex_s` | kJ/kg; fails if x_s > 1 (superheated exhaust). Tests `wet_check`, `superheated_exhaust_fails`, `quality` | Interpolation in saturation tables (§3.2) |
| 46 | ΔT_sh = T_in − T_sat(P_in) | 1 | `superheat` → `low_superheat` | K (difference). Bar → MPa (÷10). Test `superheat` | F_T primary |
| 47 | r_Pw = (P_sh − η_m Ẇ_t)/(η_m Ẇ_t) | 1 (instance of 27) | `power_residual` → `power_residual_high`; `suspect_sensor/4` | Dimensionless. Test `shaft_power_consistent` (≈ 0 at design point) | F_I primary; steady regimes only |
| 48 | r_P1 = (P_1/ṁ_s)/(P_1/ṁ_s)_clean − 1 | 1 (instance of 27) | `stage_pressure_residual` | bar(a)·s/kg ratio; absolute pressure (required for P ∝ ṁ). Test `stage_residual` | F_E primary |
| 49 | Δη_t = η_clean − η_t | 1 | `efficiency_drop` | Dimensionless. Test `eff_drop` | F_E primary |
| 50 | δ_V = abs(V_rms − V_rms,2)/max(V_rms, ε) | 1 (instance of 29) | `vib_disagreement` → `sensor_disagreement`; `suspect_sensor/4` | Dimensionless. Test `vib_disagreement` | F_I primary |
| 51 | e_i = min(1, d_x/d_x,alarm) | 3 | `evidence.pl` `e_i/6`, `borderline_fraction/7` (dictionary 8.7) | Dimensionless | The generic helper `indicators:evidence_norm/3` implements the literal formula but is unused (class 7 for that helper) |
| 52 | Hamming loss | 4 | `summarise/2` | — | `test_metrics` |
| 53 | Macro-/micro-F1 | 4 | `summarise/2` | Macro over occurring classes | `test_metrics` |
| 54 | Exact-match accuracy | 4 | `summarise/2` | Union credit (`docs/METRICS_AUDIT.md`) | `test_metrics` |
| 55 | κ = observed core variables / 23 | 1 | `symptoms:effective_coverage/5` | Dimensionless; suspect sensors excluded | Gate for concluding normal operation |

Class totals (each equation once, by primary class): 1 = 11 (15, 18, 22, 34, 35, 46, 47, 48, 49, 50, 55); 2 = 8 (2, 3, 7, 13, 14, 27, 44, 45); 3 = 3 (30, 31, 51); 4 = 11 (36–43, 52–54); 5 = 0 numbered (see below); 6 = 8 (1, 5, 6, 19, 20, 21, 26, 29); 7 = 1 (28); 8 = 12 (8–12, 16, 17, 23–25, 32, 33); 9 = 1 (4). Total 55. Meaningful applications = class 1 (11) + class 2 without the general form eq. 27 (7) + class 3 (3) + class 4 (11) = 32.

**Counting conventions (audit AUD-17).**
- 55 numbered.
- 43 implemented (the audit counts 42 *separately classified* entries, because eqs. 4 and 6 are one relation).
- 46 mathematically distinct.
- **32 engineering and computationally meaningful applications.**

Framework §2.4: "at least 25 meaningful equations; 35–45 are recommended". 32 meets the minimum but not the recommended range under this strict convention. The project's formal KRR definitions (§5: band classification, refutation, set exclusion, covering, conflicts and hitting sets, set evidence, borderline evidence, ranking order) are genuinely used. They may be numbered and counted *with the convention stated*. Do not inflate the count.

**Phase 1.1 domain conditions.** Eq. 1 is defined only for P_ex > 0. Eq. 45 is used only for 0 ≤ x_s ≤ 1. Outside these, the indicator is unavailable; no value is clamped. Invalid inputs (non-numeric, P ≤ 0) are distinguished from physical states outside the model (compressed liquid, superheated exhaust, pressure outside the 5–50 kPa table).

**Engineering cautions (audit §6, App. E).**
- **Eqs. 19, 20 and 26** are ratios on interval scales (°C, gauge pressure). 85 → 105 °C gives +23.53 % in °C but +5.58 % in K. They are display-only; present them as indices or differences.
- **Eq. 13** is a liquid-sizing proxy. It ignores compressibility and choking: ΔP_v/P_in reaches 0.59 at λ = 0.4.
- **Steam tables** are small IAPWS-IF97 extracts with linear interpolation (saturation 5–50 kPa; T_sat 4–8 MPa; superheated 5–7 MPa at 300–600 °C). They are not independently validated. At 8 kPa the internal check h_fg − T_K·s_fg = 0.734 kJ/kg; other rows are < 0.074. This merits a reference check (AUD-05).

### 4.5 Evidence formulas (eqs. 30, 31, 51 as implemented; dictionary 8.7, 8.18)

- **e_s:** 1 for a present symptom. For a borderline value, e_s = min(1, d/d_alarm), with d the distance beyond the normal edge and d_alarm the distance from the normal edge to the warn limit. 0 for absent, unknown, transient or expected.
- **E(H) = Σ_s e_s · max_{f∈H, f causes s} w(f,s).** Weights are 1.0 (primary) and 0.5 (supporting). A borderline symptom counts at most at the supporting weight. This is a set-based variant of the framework's per-fault sum (eq. 30).
- **C(H) = E(H) / (Σ_j E(H_j) + ε),** taken over the surviving candidates of this case only. It is a **heuristic relative score, not a probability, and not calibrated.** A sole incomplete survivor can approach 1 (audit App. C).

### 4.6 Operating regimes

| Regime | λ range | N_r in generated cases |
|---|---|---|
| full_load | 0.80–1.05 (nominal 1.00) | 3000 ± 10 rpm |
| part_load | 0.40–0.80 (nominal 0.60) | 3000 ± 10 rpm |
| startup | 0.03–0.15 | 300–3000 rpm |
| shutdown | 0.03–0.15 | 300–3000 rpm |
| trip_test | 0.03–0.08 | 3240–3330 rpm (pass cases) |

The regime is always stated, never inferred. Speed, valve, efficiency, stage-pressure and power-residual symptoms are evaluated only in part and full load.

---

## 5. Knowledge representation and reasoning formulations

### 5.1 Concept → predicate mapping (framework §2.5)

| Concept | Representation | Universal or case-specific |
|---|---|---|
| Component | `fault_class(Fault, Name, Component)`, `part_of/2` | Universal |
| Operating state | `case(Id, Regime, Tags)`; `regime/1`; `steady_regime/1` | Case (regime); universal (vocabulary) |
| Measurement | `obs(Case, Var, Value)`; `flag(Case, Name, Value)` | Case |
| Indicator | `indicator(Case, Name, Value)` (rule) | Universal rule over case facts |
| Abnormality (symptom) | `symptom(Case, Symptom, Status)`; bands `limit/8` | Universal rules; case-specific statuses |
| Fault class | `fault/1`, `fault_class/3` | Universal |
| Causal knowledge | `mechanism(Mech, Fault, Symptoms)`, `role(Fault, Symptom, primary\|supporting)`, `causes/2`, `excludes(Fault, Symptom)` | Universal |
| Diagnosis | `fault_rule/5` (deductive), `abduce/3`, `consistent_diagnoses/3`; result term | Derived per case |
| Evidence | `weight/4`, `symptom_evidence/4`, `confidence/5` | Universal rules |
| Negated / exceptional conditions | `excludes/2` (tested positively on status values); `default_exception/3`; NAF only over closed relations | Universal |
| Maintenance action | `action/4`, `prerequisites/2`, `safety_constraint/2`, `plan_item/6`, `alternative_plan/5` | Universal catalogue; plans per case |
| Explanation | `step/2` trace terms; `explanation_complete/1` | Per case |

### 5.2 Symptoms and bands

There are 28 symptoms (`src/symptoms.pl`):

valve_flow_residual_high, speed_hunting, speed_offset, bearing_temp_high, oil_pressure_low, oil_temp_high, oil_temp_rise_high, hf_accel_high, water_in_oil_high, gland_pressure_abnormal, exhaust_pressure_high, exhaust_temp_high, efficiency_drop, stage_pressure_residual_high, stage_pressure_residual_low, axial_shift, low_superheat, casing_dt_high, overspeed, sensor_disagreement, power_residual_high, inlet_out_of_range, vibration_high_1x_2x, subsync_whirl, drain_alarm, frozen, trip_not_effective, impossible_value

Band semantics, for a "high" direction with normal edge N, warn W and severe S:
- absent if x ≤ N;
- borderline if N < x ≤ W;
- present(warn) if W < x ≤ S;
- present(severe) if x > S.

"Low" mirrors this. "abs_high" applies the high rule to |x|. Two-sided symptoms take the worse side. Composite `inlet_out_of_range` is the OR of P_in and T_in. Order-gated vibration symptoms use windows 1X ∈ [0.90, 1.10], 2X ∈ [1.90, 2.10] and whirl ∈ [0.42, 0.48].

**Thresholds (28 limit rows; 2 standards-marked, 26 assumptions; no literature-backed row yet):**

| Key | Regimes | Direction | Normal edge | Warn | Severe | Status | Source key |
|---|---|---|---|---|---|---|---|
| `v_rms` | all | high | 2.3 | 4.5 | 7.1 | S (standard) | iso_20816_3 |
| `n_r` | except([trip_test]) | high | 3015 | 3150 | 3300 | S (standard) | api_612 |
| `n_r` | only([trip_test]) | high | 3333 | 3333 | 3333 | A (assumption) | trip_setpoint |
| `p_in` | all | high | 63 | 65 | 66 | A (assumption) | assumption |
| `p_in` | all | low | 57 | 55 | 50 | A (assumption) | assumption |
| `t_in` | all | high | 490 | 495 | 505 | A (assumption) | assumption |
| `t_in` | all | low | 470 | 465 | 450 | A (assumption) | assumption |
| `p_gl` | all | high | 30 | 40 | 60 | A (assumption) | assumption |
| `p_gl` | all | low | 10 | 5 | 2 | A (assumption) | assumption |
| `t_b` | all | high | 95 | 105 | 115 | A (assumption) | assumption |
| `p_o` | all | low | 1.3 | 1.0 | 0.7 | A (assumption) | assumption |
| `t_l_in` | all | high | 50 | 52 | 60 | A (assumption) | assumption |
| `oil_temp_rise` | all | high | 20 | 25 | 30 | A (assumption) | assumption |
| `p_ex` | all | high | 10 | 15 | 25 | A (assumption) | assumption |
| `t_ex` | all | high | 46 | 55 | 70 | A (assumption) | assumption |
| `superheat` | all | low | 180 | 150 | 100 | A (assumption) | assumption |
| `dt_case` | all | high | 25 | 30 | 45 | A (assumption) | assumption |
| `valve_flow_residual` | all | abs_high | 0.05 | 0.1 | 0.2 | A (assumption) | assumption |
| `speed_error` | all | abs_high | 0.005 | 0.01 | 0.02 | A (assumption) | assumption |
| `sigma_n` | all | high | 3 | 5 | 15 | A (assumption) | assumption |
| `efficiency_drop` | all | high | 0.01 | 0.02 | 0.04 | A (assumption) | assumption |
| `stage_pressure_residual` | all | high | 0.02 | 0.05 | 0.1 | A (assumption) | assumption |
| `stage_pressure_residual` | all | low | -0.02 | -0.05 | -0.1 | A (assumption) | assumption |
| `power_residual` | all | abs_high | 0.04 | 0.08 | 0.15 | A (assumption) | assumption |
| `vib_disagreement` | all | high | 0.15 | 0.3 | 0.5 | A (assumption) | assumption |
| `w_oil` | all | high | 100 | 100 | 200 | A (assumption) | assumption |
| `z_ax` | all | abs_high | 0.25 | 0.25 | 0.4 | A (assumption) | assumption |
| `a_rms` | all | high | 10 | 10 | 20 | A (assumption) | assumption |

### 5.3 Mechanism groups (the 24 Horn rules) and the causal table

| Rule / mechanism | Fault | Required present symptoms |
|---|---|---|
| `m_fv_response` | `fv_valve` | valve_flow_residual_high |
| `m_fb_thermal` | `fb_bearing` | bearing_temp_high |
| `m_fb_damage` | `fb_bearing` | hf_accel_high |
| `m_fl_pressure` | `fl_lubrication` | oil_pressure_low |
| `m_fl_cooling` | `fl_lubrication` | oil_temp_high |
| `m_fl_flow` | `fl_lubrication` | oil_temp_rise_high |
| `m_fs_water` | `fs_seal` | water_in_oil_high |
| `m_fs_gland` | `fs_seal` | gland_pressure_abnormal |
| `m_fg_hunting` | `fg_governor` | speed_hunting |
| `m_fg_offset` | `fg_governor` | speed_offset |
| `m_fr_sync` | `fr_rotor` | vibration_high_1x_2x |
| `m_fc_vacuum` | `fc_condenser` | exhaust_pressure_high |
| `m_fe_deposit` | `fe_fouling` | efficiency_drop, stage_pressure_residual_high |
| `m_fe_erosion` | `fe_fouling` | efficiency_drop, stage_pressure_residual_low |
| `m_ft_superheat` | `ft_steam_condition` | low_superheat |
| `m_ft_inlet` | `ft_steam_condition` | inlet_out_of_range |
| `m_fd_casing` | `fd_water_induction` | casing_dt_high |
| `m_fd_drain` | `fd_water_induction` | drain_alarm |
| `m_fi_disagree` | `fi_instrument` | sensor_disagreement |
| `m_fi_power` | `fi_instrument` | power_residual_high |
| `m_fi_range` | `fi_instrument` | impossible_value |
| `m_fi_frozen` | `fi_instrument` | frozen |
| `m_fo_speed` | `fo_overspeed` | overspeed |
| `m_fo_trip` | `fo_overspeed` | trip_not_effective |

| Fault | Primary symptoms | Supporting symptoms | Exclusions |
|---|---|---|---|
| `fv_valve` | valve_flow_residual_high | speed_hunting, speed_offset, efficiency_drop | stage_pressure_residual_high |
| `fb_bearing` | bearing_temp_high, hf_accel_high | oil_temp_rise_high, subsync_whirl, vibration_high_1x_2x, axial_shift | oil_pressure_low, oil_temp_high |
| `fl_lubrication` | oil_pressure_low, oil_temp_high, oil_temp_rise_high | bearing_temp_high, subsync_whirl, hf_accel_high, water_in_oil_high, gland_pressure_abnormal | — |
| `fs_seal` | water_in_oil_high, gland_pressure_abnormal | vibration_high_1x_2x, efficiency_drop | — |
| `fg_governor` | speed_hunting, speed_offset | overspeed, trip_not_effective | valve_flow_residual_high |
| `fr_rotor` | vibration_high_1x_2x | bearing_temp_high, hf_accel_high, axial_shift, casing_dt_high, drain_alarm | — |
| `fc_condenser` | exhaust_pressure_high | exhaust_temp_high, efficiency_drop | — |
| `fe_fouling` | efficiency_drop, stage_pressure_residual_high, stage_pressure_residual_low | valve_flow_residual_high, axial_shift | — |
| `ft_steam_condition` | low_superheat, inlet_out_of_range | efficiency_drop | casing_dt_high, drain_alarm |
| `fd_water_induction` | casing_dt_high, drain_alarm | vibration_high_1x_2x, axial_shift, low_superheat, inlet_out_of_range | — |
| `fi_instrument` | sensor_disagreement, power_residual_high, impossible_value, frozen | — | — |
| `fo_overspeed` | overspeed, trip_not_effective | speed_hunting, speed_offset | — |

### 5.4 Formal semantics (dictionary §5.7, §6.3; audit App. C)

Let P be the set of present symptoms, st(s) the status of symptom s, Cause(f) the symptoms f causes (primary or supporting), S(m) the symptoms of mechanism m, and M(f) the mechanisms of f.

- **Deductive rule:** [∀s ∈ S(m): st(s) = present] ∧ [∀x ∈ excludes(f): st(x) ≠ present] → Candidate({f}). Exclusions whose status is unknown, borderline, transient or expected do not block the rule; they are reported as `unverified_exclusion`.
- **Refutation:** refuted(f) ⇔ ∀m ∈ M(f) ∃s ∈ S(m): st(s) = absent. Unknown never refutes.
- **Set exclusion:** H fails ⇔ ∃f ∈ H, s with excludes(f, s), st(s) = present and ¬∃g ∈ H∖{f}: s ∈ Cause(g).
- **Abductive explanation (eq. 34, KB ∪ H ⊨ Obs⁺):** P ⊆ ⋃_{f∈H} Cause(f); no f ∈ H refuted; H passes set exclusion; |H| ≤ 3; **subset-minimal** (no admissible proper subset). This is not minimum cardinality.
- **Consistency-based diagnosis (eq. 35):** the weak "ok" model gives, for each s ∈ P, the conflict C(s) = {component(f) | s ∈ Cause(f)}. A diagnosis is a hitting set (components(H) ∩ C(s) ≠ ∅ for every s ∈ P), filtered by refutation and set exclusion, minimal. Candidates from other modes are *rejected* if they leave some s ∈ P unexplained, contain a refuted fault, or fail set exclusion.
- **Equivalence (AUD-02).** With one component per fault, components(H) ∩ C(s) ≠ ∅ ⇔ ∃f ∈ H: s ∈ Cause(f). So hitting every conflict is the covering condition, and both modes apply the same fault-model filters.
  - Verified: candidate sets are identical in **300/300** locked cases with multi-fault on, and differ in **61/300** with multi-fault off. There, abduction admits partially explanatory unrefuted singletons, while consistency generation still requires conflict coverage.
  - The consistency mode's distinct operational role is **rejection** of candidates from other modes (C2 → C3).
- **Single-fault mode** (`multi_fault(off)`): max_faults = 1. Abduction keeps unrefuted singletons that cause *some* present symptom, and the cover-based rejection is switched off.

### 5.5 Defaults and exceptions (SPEC 3.5; dictionary 8.1–8.5, 8.16)

| Default | Normally | Exception (needs positive evidence) | Effect |
|---|---|---|---|
| d1 | Low flow or power relative to the full-load reference is abnormal | Regime part_load, startup or shutdown: use scaled references | References are always load-scaled, so d1 is recorded in the trace only |
| d2 | Vibration above alarm indicates a mechanical symptom | Startup or shutdown with N_r observed, trusted and in 1700–2100 rpm (critical band) | `present(warn)` → `transient` for `vibration_high_1x_2x` and `subsync_whirl` |
| d3 | High exhaust pressure indicates a condenser fault | Startup with `vacuum_established = false` | `present(warn)` → `expected` for `exhaust_pressure_high` and `exhaust_temp_high` |
| d5 | A sensor reading is trusted | Suspect sensor (frozen, impossible, implausible, disagreement, power residual) | Dependent symptom → `unknown`; a severe reading is kept unless the value is impossible |

**Safety rule:** no exception ever lowers a severe symptom; this is tested for every governed symptom. A missing flag or an unrecognised regime triggers no exception. These are operational defaults; no stable-model or answer-set semantics is claimed (audit App. C).

### 5.6 Conflict resolution and cuts

- All candidates are collected with `findall/3`, and nothing is pruned by a cut.
- Ranking is safety, then size, then evidence. **A lower-ranked candidate can therefore have a higher confidence.** In 4 locked cases the lower-ranked F_T alternative scored higher: `lk_0189` 0.5772 vs 0.4228; `lk_0197` 0.5455 vs 0.4545; `lk_0204` 0.5301 vs 0.4699; `lk_0251` 0.5544 vs 0.4456. In `lk_0124` they were equal at 0.5000 (AUD-13).
- Ties are kept and the conclusion is marked ambiguous.
- Every cut in the source is marked `% CUT: green` and tested against a cut-free copy (`tests/test_cuts.pl`). `diagnose/3` is deterministic and produces exactly one result per case (audit §4).

### 5.7 Uncertainty treatment (framework §3.6)

- **Hard constraints:** band limits, exclusions, refutation, consistency.
- **Soft evidence:** E(H) and C(H), used only to order logically derived candidates. Evidence never creates or removes a candidate (tested).
- **Origin:** dictionary 8.7. **Normalisation:** per case.
- **Calibration:** none. There are no probabilities and no estimated priors, so eqs. 32–33 are not implemented.
- **Missing data:** missing is unknown, never "normal". The coverage gate (κ ≥ 0.80) is required to conclude normal operation.

---

## 6. Representative Prolog code extracts (verbatim from the Phase 1.1 source)

**A Horn rule and the positive exclusion test** (`src/rules_deductive.pl`):
```prolog
fault_rule(m_fb_thermal, fb_bearing, C, Opts, Support) :-
    present(C, bearing_temp_high, Opts, S1),
    exclusions_clear(fb_bearing, C, Opts, U),
    append([S1], U, Support).
exclusions_clear(F, C, Opts, Unverified) :-
    findall(S-St, ( excludes(F, S), symptom(C, S, Opts, St) ), Pairs),
    \+ memberchk(_-present(_), Pairs),          % closed, fully computed list
    findall(unverified_exclusion(S),
            ( member(S-St, Pairs), St \== absent ),
            Unverified).
```

**Refutation, set exclusion and the minimal-covering search** (`src/abduction.pl`):
```prolog
refuted(Table, F) :-
    fault(F),
    forall(mechanism(_, F, Ss),
           ( member(S, Ss), tab_status(Table, S, absent) )).

%! set_excluded(+Table, +FaultSet, -Reason) is nondet.
%  Dictionary 6.3 rule 3: some f in FaultSet excludes a present symptom that
%  no other member of FaultSet causes. Reason = excluded(F, S).
set_excluded(Table, H, excluded(F, S)) :-
    member(F, H),
    excludes(F, S),
    tab_status(Table, S, present(_)),
    \+ ( member(G, H), G \== F, causes(G, S) ).  % closed relations over a ground set
search_size(K, Max, Table, Present, Fs, Acc, All) :-
    findall(H,
            ( subsets_of_size(K, Fs, H),
              \+ ( member(A, Acc), subset(A, H) ),
              covers(H, Present),
              \+ set_excluded(Table, H, _)
            ),
            New),
    append(Acc, New, Acc1),
    K1 is K + 1,
    search(K1, Max, Table, Present, Fs, Acc1, All).

%! subsets_of_size(+K, +List, -Subset) is nondet.
%  Subsets of List with K elements, in list order.
```

**Conflicts and hitting sets** (`src/consistency.pl`):
```prolog
conflicts(Table, Conflicts) :-
    present_set(Table, Present),
    findall(Cs,
            ( member(S, Present),
              findall(Comp, expected(Comp, ok, S, absent), Cs0),
              sort(Cs0, Cs)
            ),
            All),
    minimal_sets(All, Conflicts).

%! minimal_hitting_sets(+Conflicts, +MaxSize, -HittingSets) is det.
%  Every subset-minimal set of at most MaxSize elements that intersects every
%  conflict (Reiter's diagnoses). Recursive: take the first conflict not yet
%  hit, branch on each of its elements.
%  Example: minimal_hitting_sets([[a,b],[b,c],[c,d]], 3, H) gives H = [[a,c],[b,c],[b,d]].
minimal_hitting_sets(Conflicts, Max, HS) :-
    findall(H, hit(Conflicts, [], Max, H), Hs0),
    minimal_sets(Hs0, HS).

hit(Conflicts, Acc, _, H) :-
    \+ ( member(C, Conflicts), \+ intersects(C, Acc) ),   % every conflict hit
    sort(Acc, H).
hit(Conflicts, Acc, K, H) :-
    K > 0,
    first_unhit(Conflicts, Acc, C),
    member(X, C),
    K1 is K - 1,
    hit(Conflicts, [X|Acc], K1, H).

first_unhit([C|_], Acc, C) :-
    \+ intersects(C, Acc).
```

**Set evidence and relative confidence** (`src/evidence.pl`):
```prolog
evidence(Ev, Bl, H, Opts, E) :-
    findall(Best,
            ( member(S-Es, Ev),
              aggregate_all(max(W), ( member(F, H), weight(F, S, Opts, W) ), Wmax0),
              cap(S, Bl, Opts, Wmax0, Wmax),
              Best is Wmax * Es
            ),
            Parts),
    sum_list(Parts, E).

%! confidence(+Evidence, +Candidates, +Opts, -Scored) is det.
%  Eq. 31: Scored = list of C-FaultSet, C = E(H) / (sum of E over Candidates + eps).
%  Relative to the candidates of this case only.
confidence(Ev, Cands, Opts, Scored) :-
    confidence(Ev, [], Cands, Opts, Scored).

%! confidence(+Evidence, +Borderline, +Candidates, +Opts, -Scored) is det.
%  As confidence/4 with the borderline symptoms capped at the supporting weight.
confidence(Ev, Bl, Cands, Opts, Scored) :-
    maplist(set_evidence(Ev, Bl, Opts), Cands, Es),
    sum_list(Es, Total),
    ref(epsilon, Eps),
    maplist(normalise(Total, Eps), Es, Cands, Scored).

set_evidence(Ev, Bl, Opts, H, E) :-
    evidence(Ev, Bl, H, Opts, E).

normalise(Total, Eps, E, H, C-H) :-
    C is E / (Total + Eps).

cap(S, Bl, Opts, W0, W) :-
```

**Ranking key and conclusion** (`src/engine.pl`):
```prolog
rank_key(Table, Score-H, key(Safety, Size, Neg)) :-
    (   safety_severe(Table, H) -> Safety = 0 ; Safety = 1 ),
    length(H, Size),
    (   number(Score) -> Neg is -Score ; Neg = 0 ).

same_key(key(S, N, A), key(S, N, B)) :-
    abs(A - B) < 1.0e-9.

safety_severe(Table, H) :-
    member(F, H),
    safety_class(F),
    role(F, S, primary),                 % dictionary 8.19
    tab_status(Table, S, present(severe)).

%! conclude(+Modes, +Ranked0, +Top, +Present, +Kappa, +Kmin, -Status, -Diagnoses, -Ranked) is det.
%  Dictionary 6.4 and 8.6.
conclude(Modes, Ranked0, Top, Present, Kappa, Kmin, Status, Diagnoses, Ranked) :-
    (   Ranked0 = [_|_]
    ->  Status = diagnosed, Diagnoses = Top, Ranked = Ranked0
    ;   Present = [_|_], memberchk(consistency, Modes)
    ->  Status = inconsistent_observations, Diagnoses = [], Ranked = []
    ;   Present = [_|_]
    ->  Status = insufficient_evidence, Diagnoses = [], Ranked = []
    ;   Kappa >= Kmin
    ->  Status = normal, Diagnoses = [[fn_normal]], Ranked = [1.0-[fn_normal]]
    ;   Status = insufficient_evidence, Diagnoses = [], Ranked = []
    ).

%! basis(+Pred, +Fired, +Abd, +Cons, -Basis) is det.
%  Fault-Why for the plan trace.
basis(Pred, Fired, Abd, Cons, Basis) :-
    findall(F-Why,
            ( member(F, Pred),
              F \== fn_normal,
```

**Default exceptions: only warn is ever lowered** (`src/defaults.pl`):
```prolog
apply_exceptions(C, S, Opts, St0, St, Notes) :-
    (   defaults_on(Opts)
    ->  findall(Id-Low-Reason,
                ( governs(Id, S, Low), default_exception(Id, C, Reason) ),
                Hits),
        lower(Hits, St0, St, Notes)
    ;   St = St0,
        Notes = []
    ).

lower([], St, St, []).
lower([Id-Low-Reason|_], present(warn), Low, [exception(Id, Reason)]).
lower([Id-_-Reason|_], present(severe), present(severe), [severe_kept(Id, Reason)]).
lower([_|_], St, St, []) :-
    St \= present(_).
```

**Sensor-trust discount: severe kept unless impossible** (`src/symptoms.pl`):
```prolog
    suspects(C, Vars, Opts, Sus),
    discounted(Sus, St0, St, Notes).

discounted([], St, St, []).
%  Dictionary 8.2: a severe reading is kept unless a sensor reading is impossible.
discounted([S|Ss], present(severe), present(severe), [severe_kept(d5, [S|Ss])]) :-
    \+ memberchk(_-impossible(_, _), [S|Ss]).
discounted([S|Ss], St0, unknown, [discounted(d5, [S|Ss])]) :-
    (   St0 \== present(severe)
    ->  true
    ;   memberchk(_-impossible(_, _), [S|Ss])
    ).

%! trusted_value(+C, +Var, +Opts, -V) is det.
%  Value(X), or none if missing or suspect.
```

**Prolog features actually used** (for §3.4 of the report):
- Unification and backtracking throughout.
- Recursion: `search/7`, `hit/4`, `subsets_of_size/3`, interpolation.
- Green cuts, each tested.
- Negation as failure (`\+`) only over closed or fully computed relations, never to mean "symptom absent".
- `findall/3` and `aggregate_all/3`.
- `forall/2`.
- `once/1`.
- If-then-else.
- Dynamic case facts.
- A meta-interpreter: `solve_traced/3`, using `clause/2`.

---

## 7. Worked diagnostic examples and explanation traces

All examples are produced by the Phase 1.1 code under C5. Indicator lines, absent symptoms and default lines are omitted for brevity.

### 7.1 hm_05: hot bearing with low oil pressure (exclusion at work)

Observations: T_b = 112 °C, P_o = 0.85 bar(g), all others at the design point. F_B's rule is blocked because `oil_pressure_low` is present and excludes F_B. F_L's rule fires.

```
Explanation for case hm_05 (stated regime: full_load)

1. Observations (25): P_in = 60 bar(a), T_in = 480 degC, P_1 = 42 bar(a), P_ex = 8 kPa(a), T_ex = 41.5 degC, m_s = 24 kg/s, N_r = 3000 rpm, T_l,in = 45 degC, T_l,out = 60 degC, dP_v = 2.5 bar, x_v = 80 %, e_g = 0 %, sigma_N = 1 rpm, V_rms = 1.8 mm/s, V_rms,2 = 1.8 mm/s, a_rms = 4 m/s^2, f_v = 1 order, eta_t = 0.84 -, dT_case = 10 K, z_ax = 0.05 mm, w_oil = 40 ppm, P_gl = 20 kPa(g), T_b = 112 degC, P_o = 0.85 bar(g), P_sh = 24.279 MW.
2. All core variables are observed.
3. Sensor check: no frozen, impossible, disagreeing or residual-inconsistent sensor.
31. Symptom bearing_temp_high: PRESENT (warn); t_b compared with the warn limit 105.0 [source: assumption].
32. Symptom oil_pressure_low: PRESENT (warn); p_o compared with the warn limit 1.0 [source: assumption].
60. Rule m_fl_pressure fired: fl_lubrication (Lubrication fault), supported by [symptom(oil_pressure_low,present(warn))].
61. Abduction: minimal fault sets that explain every present symptom without contradicting a normal one: [[fl_lubrication]].
62. Consistency check: conflict sets [[lube_system]]; rejected candidates [].
63. Consistency-based diagnoses: minimal fault sets consistent with every observation that hit every conflict: [[fl_lubrication]].
64. Relative confidence (a heuristic evidence score, not a probability): [fl_lubrication]: 1.000.
65. Observation coverage kappa = 1.000 (minimum 0.8 for a normal conclusion; suspect sensors excluded: []).
66. Conclusion: diagnosed [[fl_lubrication]].
67. The plan follows from: [fl_lubrication-[rule(m_fl_pressure),abduction,consistency]].

Corrective-maintenance plan (advisory)
  pi_1 [p3_planned] a_fl_check (fl_lubrication, inspect): Check oil header pressure, filter differential pressure and cooler water flow; start the standby pump or change over the filter or cooler
      prerequisites: [permit_to_work,operations_approval]
      verify: [verify(p_o,ge(1.3)),verify(t_b,le(95))]
  pi_2 [p3_planned] a_fl_correct (fl_lubrication, correct): Repair the pump or relief valve, clean the cooler or filter, take an oil sample
      prerequisites: [permit_to_work,loto(lube_oil_system),unit_tripped,hot_work_prohibited(lube_system)]
      verify: [verify(p_o,ge(1.3)),verify(t_b,le(95))]
Decision support only. Execute under the site's authorised procedures, permits and OEM instructions.
```

### 7.2 hm_07: two simultaneous faults across reasoning modes

Observations: P_o = 0.9 bar(g), P_ex = 18 kPa(a), T_ex = 58.5 °C.

| Modes (evidence off) | Conclusion |
|---|---|
| deductive | [[fc_condenser], [fl_lubrication]]: two single-fault candidates, tied |
| deductive + abductive | [[fc_condenser], [fl_lubrication]]: the singletons still rank first by size |
| deductive + abductive + consistency | **[[fc_condenser, fl_lubrication]]**: singletons rejected as `unexplained(...)` |

Full system explanation (excerpt):
```
Explanation for case hm_07 (stated regime: full_load)

1. Observations (25): P_in = 60 bar(a), T_in = 480 degC, P_1 = 42 bar(a), m_s = 24 kg/s, N_r = 3000 rpm, T_b = 85 degC, T_l,in = 45 degC, T_l,out = 60 degC, dP_v = 2.5 bar, x_v = 80 %, e_g = 0 %, sigma_N = 1 rpm, V_rms = 1.8 mm/s, V_rms,2 = 1.8 mm/s, a_rms = 4 m/s^2, f_v = 1 order, eta_t = 0.84 -, dT_case = 10 K, z_ax = 0.05 mm, w_oil = 40 ppm, P_gl = 20 kPa(g), P_o = 0.9 bar(g), P_ex = 18 kPa(a), T_ex = 58.5 degC, P_sh = 22.366 MW.
2. All core variables are observed.
3. Sensor check: no frozen, impossible, disagreeing or residual-inconsistent sensor.
32. Symptom oil_pressure_low: PRESENT (warn); p_o compared with the warn limit 1.0 [source: assumption].
38. Symptom exhaust_pressure_high: PRESENT (warn); p_ex compared with the warn limit 15.0 [source: assumption].
39. Symptom exhaust_temp_high: PRESENT (warn); t_ex compared with the warn limit 55.0 [source: assumption].
60. Rule m_fl_pressure fired: fl_lubrication (Lubrication fault), supported by [symptom(oil_pressure_low,present(warn))].
61. Rule m_fc_vacuum fired: fc_condenser (Condenser / exhaust-side abnormality), supported by [symptom(exhaust_pressure_high,present(warn))].
62. Abduction: minimal fault sets that explain every present symptom without contradicting a normal one: [[fc_condenser,fl_lubrication]].
63. Consistency check: conflict sets [[condenser],[lube_system]]; rejected candidates [[fc_condenser]-unexplained(oil_pressure_low),[fl_lubrication]-unexplained(exhaust_pressure_high)].
64. Consistency-based diagnoses: minimal fault sets consistent with every observation that hit every conflict: [[fc_condenser,fl_lubrication]].
65. Relative confidence (a heuristic evidence score, not a probability): [fc_condenser,fl_lubrication]: 1.000.
66. Observation coverage kappa = 1.000 (minimum 0.8 for a normal conclusion; suspect sensors excluded: []).
67. Conclusion: diagnosed [[fc_condenser,fl_lubrication]].
68. The plan follows from: [fc_condenser-[rule(m_fc_vacuum),abduction,consistency],fl_lubrication-[rule(m_fl_pressure),abduction,consistency]].

Corrective-maintenance plan (advisory)
  pi_1 [p3_planned] a_fc_check (fc_condenser, inspect): Check air ejectors or vacuum pumps and cooling-water flow; run an air in-leakage test
      prerequisites: [permit_to_work]
      verify: [verify(p_ex,le(10)),verify(t_ex,le(46))]
  pi_2 [p3_planned] a_fc_correct (fc_condenser, correct): Repair the air leak, restore cooling-water flow or clean the condenser tubes; reduce load meanwhile
      prerequisites: [permit_to_work,loto(cooling_water),operations_approval]
      verify: [verify(p_ex,le(10)),verify(t_ex,le(46))]
  pi_3 [p3_planned] a_fl_check (fl_lubrication, inspect): Check oil header pressure, filter differential pressure and cooler water flow; start the standby pump or change over the filter or cooler
      prerequisites: [permit_to_work,operations_approval]
      verify: [verify(p_o,ge(1.3))]
  pi_4 [p3_planned] a_fl_correct (fl_lubrication, 
```

### 7.3 SLD resolution trace (excerpt, `results/traces/sld_hm_05.txt`)

The tracer records the selected goal, the renamed clause, the argument bindings and the clause body. As the audit notes (AUD-11), it lists argument differences rather than the full most general unifier, so variable sharing can be missed. It shows the local clause body rather than the full resolvent with outstanding goals. Below the depth limit, goals are called directly. Hand-annotate one derivation in the report.

```
SLD derivations of fault_rule(R, F, hm_05, Support)

--- derivation: R = m_fl_pressure, F = fl_lubrication
    Support = [symptom(oil_pressure_low,present(warn))]
1    ?- fault_rule(_26934,_26936,hm_05,_26940)
        clause: fault_rule(_27152,_27154,hm_05,_27158) :- fault_rule(_27152,_27154,hm_05,[],_27158)
        mgu (argument = value): []
2      ?- fault_rule(_27240,_27242,hm_05,[],_27248)
          clause: fault_rule(m_fl_pressure,fl_lubrication,hm_05,[],_27540) :- present(hm_05,oil_pressure_low,[],_27556),exclusions_clear(fl_lubrication,hm_05,[],_27572),append([_27556],_27572,_27540)
          mgu (argument = value): [1=m_fl_pressure,2=fl_lubrication]
3        ?- present(hm_05,oil_pressure_low,[],_27670)
            clause: present(hm_05,oil_pressure_low,[],symptom(oil_pressure_low,present(_27954))) :- symptom(hm_05,oil_pressure_low,[],present(_27954))
            mgu (argument = value): [4=symptom(oil_pressure_low,present(_27934))]
4          ?- symptom(hm_05,oil_pressure_low,[],present(_28064))
              clause: symptom(hm_05,oil_pressure_low,[],present(_28286)) :- symptom_detail(hm_05,oil_pressure_low,[],present(_28286),_28298)
              mgu (argument = value): []
5            ?- symptom_detail(hm_05,oil_pressure_low,[],present(_28380),_28376)
                clause: symptom_detail(hm_05,oil_pressure_low,[],present(_28674),_28670) :- nonvar(oil_pressure_low)->once(symptom_detail_(hm_05,oil_pressure_low,[],_28706,_28708)),present(_28674)=_28
                mgu (argument = value): []
6              ?- nonvar(oil_pressure_low)   [called directly]
```

The full file contains both derivations of `fault_rule(R, F, hm_05, S)` (F_L via `m_fl_pressure`). `sld_hm_07.txt` contains the derivations for F_C and F_L.

---

## 8. Dataset design and provenance

### 8.1 Files

| Set | Cases | Seed | Use |
|---|---|---|---|
| Handmade | 12 original (`hm_00`–`hm_10`, `hm_empty`) + 6 demonstration cases (`hm_11`–`hm_16`) | — | Unit and end-to-end tests, worked examples. Not evaluation data |
| Development | 108 | 20261204 | Design and tuning record |
| Locked | 300 | 91517 | Evaluation. Read-only. SHA-256 `fb352ef7639dd5b18fa539e9a88329c08a0ada13a9e340a86eda1c9eb7ae9082` |

Generator `gen-1.0` (`data/generator.pl`) builds each case in six steps:
1. operating point (λ, N_r) for the regime;
2. one mechanism per injected fault, with supporting effects applied with probability 0.6 in the borderline band;
3. coupled variables recomputed (ṁ_s, P_1, P_sh from the power model, T_ex = T_sat(P_ex) + U(0, 2) K, T_l,out, ΔP_v, e_g, v_rms_2);
4. Gaussian noise (Box–Muller);
5. deliberate sensor breaks (instrument and conflicting cases);
6. missingness.

Each record contains:
- `case(Id, Regime, Tags)`;
- `obs/3` facts (missing variables are absent);
- flags;
- `label(Id, Faults)`;
- `expected_actions(Id, Actions)`;
- `meta(Id, missing(Vars), noise(σ))` and two further `meta/3` facts (mechanisms and test; generation spec);
- `provenance(Id, synthetic(Seed, 'gen-1.0'))`.

Reference values are computed (eq. 44), not stored, and the expected *status* is not stored (gap G22).

### 8.2 Noise model (approved deviation D-01)

Standard deviation = Z × 10·H_V × σ/100, where H_V is the variable's normal half-band. Settings σ = 0, 1, 2, 5 give 0, 0.1H, 0.2H and 0.5H. At σ = 5 that is 5 K on T_in and 7.5 rpm on speed. **It is a synthetic perturbation relative to operating tolerances, not "5 % sensor noise"** (audit §7).

Development-set comparison with the SPEC's reference-value model (same 108 plants, `results/v2/noise_review/dev_comparison.csv`):

| noise_model | sigma_pct | normal_cases_with_false_alarm | strict_exact_match | coverage | macro_f1 | fp | fn |
|---|---|---|---|---|---|---|---|
| spec_reference | 0 | 0 | 0.9259 | 0.9815 | 0.9647 | 1 | 8 |
| spec_reference | 1 | 4 | 0.713 | 0.9815 | 0.9173 | 25 | 11 |
| spec_reference | 2 | 9 | 0.463 | 0.9167 | 0.8129 | 49 | 24 |
| spec_reference | 5 | 10 | 0.1204 | 0.6481 | 0.4901 | 86 | 67 |
| tolerance | 0 | 0 | 0.9259 | 0.9815 | 0.9647 | 1 | 8 |
| tolerance | 1 | 0 | 0.9074 | 0.9815 | 0.9559 | 3 | 8 |
| tolerance | 2 | 0 | 0.8981 | 0.9815 | 0.9524 | 4 | 8 |
| tolerance | 5 | 4 | 0.713 | 0.9907 | 0.8689 | 28 | 14 |

### 8.3 Locked-set distribution

| Test | Scenario | Cases |
|---|---|---|
| A | Normal | 30 (6 per regime) |
| B | Single fault | 144 (12 per fault class) |
| C | Multiple faults | 30 (8 exclusion-crossing pairs, 16 random pairs, 6 triples) |
| D | Ambiguous | 20 |
| E | Incomplete | 24 (18 with 1–3 core variables removed, 6 with 5–8) |
| F | Noisy (σ = 5) | 24 |
| G | Conflicting | 16 |
| H | Instrument | 12 new + the 12 F_I cases of B = 24 evaluated |

- **Regimes:** full_load 100, part_load 98, startup 48, shutdown 41, trip_test 13.
- **Noise σ:** 0: 74; 1: 108; 2: 94; 5: 24.
- **Label size:** 1: 262; 2: 32; 3: 6.
- **Class occurrences in labels (344 positive associations):** F_V 20, F_B 28, F_L 28, F_S 18, F_G 22, F_R 21, F_C 18, F_E 30, F_T 25, F_D 20, F_I 45, F_O 17, F_N 52.
- **Mechanism balance within B is uneven** (e.g. `m_fb_thermal` 3 vs `m_fb_damage` 9).
- **Development set:** A 10, B 48, C 12, D 8, E 10, F 10, G 6, H 4.

### 8.4 Data-set properties that must be disclosed

- **F_D supporting T_in effect** (D-02, dictionary 8.20). The generator draws T_in at 452–462 °C for F_D's supporting effect, which is in the *warn* band of `inlet_out_of_range` (< 465 °C). In 11 locked cases (`lk_0040`, `0064`, `0124`, `0136`, `0160`, `0172`, `0189`, `0197`, `0204`, `0251`, `0256`) that symptom is present. Correctness metrics are unaffected. In 5 cases an F_T alternative appears, with lower rank.
  - **Temperature probes** (audit App. F), changing only T_in on copies:
    - `lk_0189` changes F_D → F_R at 466–480 °C;
    - `lk_0204` gains a tied {F_L, F_R} alternative at 470–480 °C.

    The locked results stand. Qualify causal claims (AUD-07).
- **Shared model** (AUD-01). The generator and the diagnostic knowledge share mechanisms, thresholds, effects and the power and valve relations, so high agreement is expected.
- **Pre-lock exposure** (AUD-12). Three design changes (tolerance noise, borderline evidence cap, primary-only safety ranking; dictionary 8.17–8.19) were made on the development set before locking. Generator tests use locked-seed σ = 0 variants. The pre-lock chronology cannot be fully reconstructed. The audit found no evidence of improper tuning (audit §7).
- **Isolation.** No identical records exist across the development, locked and handmade sets, and no label or expected-action lookup occurs in the diagnostic path (audit §7).

---

## 9. Experimental methodology

- **Separation:** rule-base development set (108) and locked test set (300). The locked file is checksummed, and the runner refuses to run on a mismatch. No locked-set tuning took place.
- **Tests:** A–H as above. Tests I and J apply explanation completeness (ER) and plan validity (PV, action match) to all 300 cases.
- **Configurations:** C1–C7 (§3.3).
- **Metrics:**
  - per class: TP, FP, FN, TN, precision, recall, F1, accuracy (eqs. 36–39);
  - macro-F1 over the classes occurring in the subset, and micro-F1 (eq. 53);
  - Hamming loss over 13 classes (eq. 52);
  - coverage = answered/N (eq. 40), where `insufficient_evidence` and `inconsistent_observations` are unanswered;
  - ER = explained/diagnosed (eq. 42, structural);
  - PV = valid plans / plans (eq. 43, structural);
  - action match (agreement with the catalogue; circular);
  - CPU time: per-case median of 50 runs (`timing.csv`) and mean (eq. 41);
  - inferences per case.
- **Strict versus union-credit exact match (D-13).** Strict credits a case only if the single concluded set equals the label; a tie counts as wrong. Union credit (historical) credits the union of tied sets. Other ambiguity-aware measures: ambiguity rate, abstention rate, label-in-candidates (the complete label appears among the ranked candidates), ambiguous hit rate.
- **Sensitivity:** 60 settings = σ {0, 1, 2, 5} × threshold scale k {0.8, 0.9, 1.0, 1.1, 1.2} × weights {1/0.5, 1/1, 1/0.25}. They are run on noise variants of the same locked plants, so the variants are **dependent**.
- **Uncertainty:** no confidence intervals were computed. Strata are small (e.g. Test C n = 30).

---

## 10. Complete verified results

### 10.0 Revisions

| Results | Revision | Notes |
|---|---|---|
| `results/` (historical) | `36ef594` (2026-12-04) | Original run |
| `results/v2/` | `55295eb` (Phase 1 closure) | Adds per-class accuracy and the ambiguity metrics; independently verified by the audit |
| `results/v3/` | Phase 1.1 code (`b254c72`) | **Every diagnostic metric identical to v2, cell by cell.** Plans and traces corrected; timing re-measured |

The tables below are from `results/v3/` and equal v2 except for timing.

### 10.1 Headline metrics, all configurations (`results/v3/headline_metrics.csv`)

| config | strict_exact_match | exact_match | macro_f1 | micro_f1 | coverage | ambiguity_rate | label_in_candidates | ambiguous_hit_rate | abstention_rate | mean_ms |
|---|---|---|---|---|---|---|---|---|---|---|
| c1 | 0.7933 | 0.8633 | 0.9207 | 0.921 | 0.97 | 0.1067 | 0.82 | 0.2188 | 0.03 | 0.4902 |
| c2 | 0.6433 | 0.7133 | 0.8447 | 0.8509 | 0.9867 | 0.2733 | 0.92 | 0.6951 | 0.0133 | 0.5127 |
| c3 | 0.7 | 0.7033 | 0.8439 | 0.8499 | 0.9867 | 0.2 | 0.8967 | 0.9833 | 0.0133 | 0.5582 |
| c4 | 0.7267 | 0.73 | 0.8585 | 0.8655 | 0.9867 | 0.2067 | 0.9233 | 0.9516 | 0.0133 | 0.9136 |
| c5 | 0.9233 | 0.9267 | 0.9588 | 0.9615 | 0.9867 | 0.0033 | 0.9233 | 0 | 0.0133 | 0.911 |
| c6 | 0.85 | 0.8533 | 0.9152 | 0.9173 | 0.9867 | 0.0033 | 0.8533 | 0 | 0.0133 | 0.8727 |
| c7 | 0.9233 | 0.9267 | 0.9588 | 0.9615 | 0.9867 | 0.0033 | 0.9233 | 0 | 0.0133 | 0.7189 |

The audit independently re-aggregated these as strict counts: C1 238, C2 193, C3 210, C4 218, **C5 277**, C6 255, C7 277 of 300 (audit §8).

C5 micro precision = 325/(325 + 7) = 0.9789; micro recall = 325/(325 + 19) = 0.9448; Hamming loss = 26/(300 × 13) = 0.0067.

### 10.2 Counts, structural measures (`results/v3/ablation.csv`)

| config | description | tp | fp | fn | hamming_loss | er | pv | actions_match |
|---|---|---|---|---|---|---|---|---|
| c1 | deductive only | 309 | 18 | 35 | 0.0136 | 1 | 1 | 0.877 |
| c2 | deductive + abductive | 314 | 80 | 30 | 0.0282 | 1 | 1 | 0.6787 |
| c3 | deductive + abductive + consistency | 320 | 89 | 24 | 0.029 | 1 | 1 | 0.6667 |
| c4 | C3 + defaults | 325 | 82 | 19 | 0.0259 | 1 | 1 | 0.6926 |
| c5 | C4 + evidence (full system) | 325 | 7 | 19 | 0.0067 | 1 | 1 | 0.9344 |
| c6 | C5 with multi_fault(off) | 294 | 3 | 50 | 0.0136 | 1 | 1 | 0.8443 |
| c7 | C5 with explain(off) | 325 | 7 | 19 | 0.0067 | na | 1 | 0.9344 |

### 10.3 Ambiguity-aware measures (`results/v3/ambiguity_by_config.csv`)

| config | n | strict_exact_match | exact_match | unambiguous_accuracy | ambiguous_hit_rate | ambiguity_rate | abstention_rate | insufficient_rate | inconsistent_rate | mean_tie_size | uniform_choice_exact |
|---|---|---|---|---|---|---|---|---|---|---|---|
| c1 | 300 | 0.7933 | 0.8633 | 0.9189 | 0.2188 | 0.1067 | 0.03 | 0.03 | 0 | 2.125 | 0.8044 |
| c2 | 300 | 0.6433 | 0.7133 | 0.9019 | 0.6951 | 0.2733 | 0.0133 | 0.0133 | 0 | 2.1951 | 0.7311 |
| c3 | 300 | 0.7 | 0.7033 | 0.8898 | 0.9833 | 0.2 | 0.0133 | 0.0133 | 0 | 2.2333 | 0.7908 |
| c4 | 300 | 0.7267 | 0.73 | 0.9316 | 0.9516 | 0.2067 | 0.0133 | 0.0133 | 0 | 2.2419 | 0.8169 |
| c5 | 300 | 0.9233 | 0.9267 | 0.939 | 0 | 0.0033 | 0.0133 | 0.0133 | 0 | 2 | 0.9233 |
| c6 | 300 | 0.85 | 0.8533 | 0.8644 | 0 | 0.0033 | 0.0133 | 0.0133 | 0 | 2 | 0.85 |
| c7 | 300 | 0.9233 | 0.9267 | 0.939 | 0 | 0.0033 | 0.0133 | 0.0133 | 0 | 2 | 0.9233 |

### 10.4 C5 per-class results (eqs. 36–39; `results/v3/metrics_c5.csv`)

| class | tp | fp | fn | tn | precision | recall | f1 | accuracy |
|---|---|---|---|---|---|---|---|---|
| fv_valve | 17 | 0 | 3 | 280 | 1 | 0.85 | 0.9189 | 0.99 |
| fb_bearing | 26 | 0 | 2 | 272 | 1 | 0.9286 | 0.963 | 0.9933 |
| fl_lubrication | 27 | 1 | 1 | 271 | 0.9643 | 0.9643 | 0.9643 | 0.9933 |
| fs_seal | 16 | 0 | 2 | 282 | 1 | 0.8889 | 0.9412 | 0.9933 |
| fg_governor | 19 | 0 | 3 | 278 | 1 | 0.8636 | 0.9268 | 0.99 |
| fr_rotor | 18 | 0 | 3 | 279 | 1 | 0.8571 | 0.9231 | 0.99 |
| fc_condenser | 18 | 0 | 0 | 282 | 1 | 1 | 1 | 1 |
| fe_fouling | 30 | 1 | 0 | 269 | 0.9677 | 1 | 0.9836 | 0.9967 |
| ft_steam_condition | 23 | 0 | 2 | 275 | 1 | 0.92 | 0.9583 | 0.9933 |
| fd_water_induction | 20 | 1 | 0 | 279 | 0.9524 | 1 | 0.9756 | 0.9967 |
| fi_instrument | 45 | 2 | 0 | 253 | 0.9574 | 1 | 0.9783 | 0.9933 |
| fo_overspeed | 16 | 0 | 1 | 283 | 1 | 0.9412 | 0.9697 | 0.9967 |
| fn_normal | 50 | 2 | 2 | 246 | 0.9615 | 0.9615 | 0.9615 | 0.9867 |

Per-class accuracy is ≥ 0.9867 for every class because true negatives dominate it. F1 is the informative per-class measure (e.g. F_V recall 0.85 behind accuracy 0.99).

### 10.5 Per-class F1 across configurations (`results/v3/metrics_c1.csv` … `metrics_c7.csv`)

| class | C1 | C2 | C3 | C4 | C5 | C6 | C7 |
|---|---|---|---|---|---|---|---|
| fv_valve | 0.9231 | 0.8 | 0.7907 | 0.7907 | 0.9189 | 0.8889 | 0.9189 |
| fb_bearing | 0.9434 | 0.7937 | 0.7647 | 0.7647 | 0.963 | 0.902 | 0.963 |
| fl_lubrication | 0.9286 | 0.7879 | 0.806 | 0.806 | 0.9643 | 0.9231 | 0.9643 |
| fs_seal | 0.8889 | 0.8889 | 0.9143 | 0.9412 | 0.9412 | 0.9091 | 0.9412 |
| fg_governor | 0.9268 | 0.8636 | 0.8636 | 0.8636 | 0.9268 | 0.8421 | 0.9268 |
| fr_rotor | 0.8444 | 0.6786 | 0.6102 | 0.6429 | 0.9231 | 0.8947 | 0.9231 |
| fc_condenser | 0.9231 | 0.9231 | 0.9231 | 1 | 1 | 0.9714 | 1 |
| fe_fouling | 0.8679 | 0.9655 | 0.9836 | 0.9836 | 0.9836 | 0.9655 | 0.9836 |
| ft_steam_condition | 0.913 | 0.875 | 0.92 | 0.92 | 0.9583 | 0.8372 | 0.9583 |
| fd_water_induction | 0.9756 | 0.7407 | 0.7273 | 0.7273 | 0.9756 | 1 | 0.9756 |
| fi_instrument | 0.9556 | 0.9556 | 0.9783 | 0.9783 | 0.9783 | 0.8642 | 0.9783 |
| fo_overspeed | 0.9697 | 0.8 | 0.7805 | 0.7805 | 0.9697 | 0.9375 | 0.9697 |
| fn_normal | 0.9091 | 0.9091 | 0.9091 | 0.9615 | 0.9615 | 0.9615 | 0.9615 |

### 10.6 By test category, C5 (`results/v3/by_test.csv`)

| test | description | n | strict_exact_match | exact_match | label_in_candidates | coverage | macro_f1 | micro_f1 | fp | fn | er | pv | actions_match |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| A | normal | 30 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | na | na | na |
| B | single | 144 | 0.9861 | 0.9861 | 0.9861 | 1 | 0.9161 | 0.9861 | 2 | 2 | 1 | 1 | 1 |
| C | multi | 30 | 0.5667 | 0.6 | 0.5667 | 1 | 0.8943 | 0.9 | 0 | 12 | 1 | 1 | 0.6 |
| D | ambiguous | 20 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | 1 | 1 | 1 |
| E | incomplete | 24 | 0.8333 | 0.8333 | 0.8333 | 0.8333 | 0.7667 | 0.9091 | 0 | 4 | 1 | 1 | 1 |
| F | noisy | 24 | 0.8333 | 0.8333 | 0.8333 | 1 | 0.8808 | 0.8846 | 5 | 1 | 1 | 1 | 0.7778 |
| G | conflicting | 16 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | 1 | 1 | 1 |
| H | instrument | 24 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | 1 | 1 | 1 |
| I | explanations (all cases) | 300 | 0.9233 | 0.9267 | 0.9233 | 0.9867 | 0.9588 | 0.9615 | 7 | 19 | 1 | 1 | 0.9344 |
| J | maintenance plans (all cases) | 300 | 0.9233 | 0.9267 | 0.9233 | 0.9867 | 0.9588 | 0.9615 | 7 | 19 | 1 | 1 | 0.9344 |

Rows I and J repeat the 300 cases to assess explanations and plans. ER and PV are structural.

### 10.7 C5 confusion matrix, single-label fault cases (`results/v3/confusion_c5.csv`)

Rows give the true class; columns the predicted class. A prediction with several faults counts once in each of its columns.

| true_class | fv_valve | fb_bearing | fl_lubrication | fs_seal | fg_governor | fr_rotor | fc_condenser | fe_fouling | ft_steam_condition | fd_water_induction | fi_instrument | fo_overspeed | fn_normal | insufficient_evidence | inconsistent_observations |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| fv_valve | 12 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| fb_bearing | 0 | 19 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 |
| fl_lubrication | 0 | 0 | 17 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 1 | 0 | 0 | 1 | 0 |
| fs_seal | 0 | 0 | 0 | 14 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 0 |
| fg_governor | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| fr_rotor | 0 | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| fc_condenser | 0 | 0 | 0 | 0 | 0 | 0 | 15 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| fe_fouling | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 19 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| ft_steam_condition | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| fd_water_induction | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 14 | 0 | 0 | 0 | 0 | 0 |
| fi_instrument | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 34 | 0 | 0 | 0 | 0 |
| fo_overspeed | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 12 | 0 | 1 | 0 |
| fn_normal | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

### 10.8 False alarms (normal cases diagnosed faulty, C5)

(no rows: no normal case was diagnosed as faulty under C5)

### 10.9 Reasoning time (`results/v3/timing.csv`; Apple-silicon laptop, SWI-Prolog 10.1.5)

| Config | Median CPU ms per case (median of 50 runs) | Median inferences per case |
|---|---|---|
| C5 (explanation on) | 0.969 | 18,855 |
| C7 (explanation off) | 0.788 | 15,074 |

The Phase 1 (v2) values were 0.944 ms / 18,749 and 0.770 ms / 15,034. Phase 1.1 adds the consistency-provenance step and the validation checks (+0.57 % inferences for C5). Times are machine-dependent and are **not** real-time guarantees.

### 10.10 Development-set results (tuning record; `results/v3/dev/ablation.csv`)

| config | strict_exact_match | exact_match | macro_f1 | coverage | fp | fn |
|---|---|---|---|---|---|---|
| c1 | 0.7778 | 0.8426 | 0.8939 | 0.9722 | 8 | 17 |
| c2 | 0.6574 | 0.7222 | 0.8399 | 0.9815 | 25 | 15 |
| c3 | 0.6852 | 0.6852 | 0.8399 | 0.9815 | 33 | 10 |
| c4 | 0.713 | 0.713 | 0.8532 | 0.9815 | 30 | 9 |
| c5 | 0.8889 | 0.8889 | 0.9454 | 0.9815 | 5 | 9 |
| c6 | 0.8056 | 0.8148 | 0.8938 | 0.9815 | 5 | 20 |
| c7 | 0.8889 | 0.8889 | 0.9454 | 0.9815 | 5 | 9 |

---

## 11. Ablation and sensitivity

### 11.1 Strict exact match differences between configurations (audit App. G)

| Comparison | Δ strict (percentage points) | Reading |
|---|---|---|
| C1 → C2 (+ abduction) | −15.00 | More tied answers (32 → 82), despite more candidate hits (246 → 276) |
| C2 → C3 (+ consistency) | +5.67 | Rejection of non-covering candidates (not new explanations) |
| C3 → C4 (+ defaults) | +2.67 | Regime and sensor exceptions |
| C4 → C5 (+ evidence) | **+19.67** | Candidate hits unchanged (277): the gain is in *selection* among tied candidates |
| C5 → C6 (single-fault) | −7.33 | Exact recovery of multi-fault labels lost |
| C5 → C7 (no explanation) | 0.00 | Explanation costs time only |

Sequential ablation cannot isolate every interaction between components (audit §8).

### 11.2 Full sensitivity grid (`results/v3/sensitivity.csv`)

Dependent noise variants of the 300 locked plants; full system with explanation off.

| noise_sigma | threshold_scale | weights | coverage | fp | fn | macro_f1 | mean_ms | strict_exact_match | ambiguity_rate |
|---|---|---|---|---|---|---|---|---|---|
| 0 | 0.8 | 1/0.5 | 0.9867 | 6 | 18 | 0.962 | 0.7513 | 0.9267 | 0.0133 |
| 0 | 0.8 | 1/1 | 0.9867 | 50 | 18 | 0.8966 | 0.7641 | 0.7867 | 0.1533 |
| 0 | 0.8 | 1/0.25 | 0.9867 | 6 | 18 | 0.962 | 0.7527 | 0.9267 | 0.0133 |
| 0 | 0.9 | 1/0.5 | 0.9867 | 1 | 16 | 0.9706 | 0.7534 | 0.94 | 0.0067 |
| 0 | 0.9 | 1/1 | 0.9867 | 45 | 16 | 0.904 | 1.0064 | 0.7967 | 0.15 |
| 0 | 0.9 | 1/0.25 | 0.9867 | 1 | 16 | 0.9706 | 0.9879 | 0.94 | 0.0067 |
| 0 | 1.0 | 1/0.5 | 0.9867 | 0 | 16 | 0.9724 | 1.081 | 0.9433 | 0.0033 |
| 0 | 1.0 | 1/1 | 0.9867 | 48 | 16 | 0.9002 | 1.0166 | 0.7867 | 0.16 |
| 0 | 1.0 | 1/0.25 | 0.9867 | 0 | 16 | 0.9724 | 0.9533 | 0.9433 | 0.0033 |
| 0 | 1.1 | 1/0.5 | 0.9867 | 0 | 16 | 0.9724 | 1.0156 | 0.9433 | 0.0033 |
| 0 | 1.1 | 1/1 | 0.9867 | 51 | 16 | 0.8963 | 1.0785 | 0.78 | 0.1667 |
| 0 | 1.1 | 1/0.25 | 0.9867 | 0 | 16 | 0.9724 | 1.0535 | 0.9433 | 0.0033 |
| 0 | 1.2 | 1/0.5 | 0.9867 | 0 | 16 | 0.9724 | 0.9621 | 0.9433 | 0.0033 |
| 0 | 1.2 | 1/1 | 0.9867 | 53 | 16 | 0.8942 | 1.1256 | 0.7733 | 0.1733 |
| 0 | 1.2 | 1/0.25 | 0.9867 | 0 | 16 | 0.9724 | 0.9546 | 0.9433 | 0.0033 |
| 1 | 0.8 | 1/0.5 | 0.9867 | 5 | 18 | 0.9633 | 0.9904 | 0.93 | 0.01 |
| 1 | 0.8 | 1/1 | 0.9867 | 50 | 18 | 0.8966 | 0.9755 | 0.7867 | 0.1533 |
| 1 | 0.8 | 1/0.25 | 0.9867 | 5 | 18 | 0.9633 | 1.0435 | 0.93 | 0.01 |
| 1 | 0.9 | 1/0.5 | 0.9867 | 1 | 17 | 0.9694 | 1.0305 | 0.94 | 0.0033 |
| 1 | 0.9 | 1/1 | 0.9867 | 48 | 17 | 0.8984 | 0.9621 | 0.79 | 0.1533 |
| 1 | 0.9 | 1/0.25 | 0.9867 | 1 | 17 | 0.9694 | 0.9209 | 0.94 | 0.0033 |
| 1 | 1.0 | 1/0.5 | 0.9867 | 1 | 17 | 0.9694 | 0.9932 | 0.94 | 0.0033 |
| 1 | 1.0 | 1/1 | 0.9867 | 49 | 17 | 0.8973 | 0.8695 | 0.7833 | 0.16 |
| 1 | 1.0 | 1/0.25 | 0.9867 | 1 | 17 | 0.9694 | 0.834 | 0.94 | 0.0033 |
| 1 | 1.1 | 1/0.5 | 0.9867 | 2 | 19 | 0.965 | 0.8286 | 0.9333 | 0.0033 |
| 1 | 1.1 | 1/1 | 0.9867 | 52 | 19 | 0.89 | 0.8361 | 0.7733 | 0.1633 |
| 1 | 1.1 | 1/0.25 | 0.9867 | 2 | 19 | 0.965 | 0.8285 | 0.9333 | 0.0033 |
| 1 | 1.2 | 1/0.5 | 0.9867 | 2 | 19 | 0.965 | 0.817 | 0.9333 | 0.0033 |
| 1 | 1.2 | 1/1 | 0.9867 | 53 | 19 | 0.889 | 0.8451 | 0.77 | 0.1667 |
| 1 | 1.2 | 1/0.25 | 0.9867 | 2 | 19 | 0.965 | 0.8206 | 0.9333 | 0.0033 |
| 2 | 0.8 | 1/0.5 | 0.9867 | 10 | 18 | 0.9564 | 0.835 | 0.92 | 0.02 |
| 2 | 0.8 | 1/1 | 0.9867 | 52 | 18 | 0.895 | 0.8465 | 0.7867 | 0.1533 |
| 2 | 0.8 | 1/0.25 | 0.9867 | 10 | 18 | 0.9564 | 0.8233 | 0.92 | 0.02 |
| 2 | 0.9 | 1/0.5 | 0.9867 | 4 | 17 | 0.965 | 0.8298 | 0.9333 | 0.01 |
| 2 | 0.9 | 1/1 | 0.9867 | 48 | 17 | 0.899 | 0.8265 | 0.7933 | 0.15 |
| 2 | 0.9 | 1/0.25 | 0.9867 | 4 | 17 | 0.965 | 0.8143 | 0.9333 | 0.01 |
| 2 | 1.0 | 1/0.5 | 0.9867 | 2 | 19 | 0.965 | 0.7793 | 0.9333 | 0.0033 |
| 2 | 1.0 | 1/1 | 0.9867 | 49 | 19 | 0.8945 | 0.7716 | 0.7833 | 0.1533 |
| 2 | 1.0 | 1/0.25 | 0.9867 | 2 | 19 | 0.965 | 0.7848 | 0.9333 | 0.0033 |
| 2 | 1.1 | 1/0.5 | 0.9867 | 2 | 19 | 0.965 | 0.76 | 0.9333 | 0.0033 |
| 2 | 1.1 | 1/1 | 0.9867 | 50 | 19 | 0.8931 | 0.7847 | 0.78 | 0.1567 |
| 2 | 1.1 | 1/0.25 | 0.9867 | 2 | 19 | 0.965 | 0.7611 | 0.9333 | 0.0033 |
| 2 | 1.2 | 1/0.5 | 0.9867 | 2 | 19 | 0.965 | 0.7701 | 0.9333 | 0.0033 |
| 2 | 1.2 | 1/1 | 0.9867 | 51 | 19 | 0.892 | 0.775 | 0.7767 | 0.16 |
| 2 | 1.2 | 1/0.25 | 0.9867 | 2 | 19 | 0.965 | 0.772 | 0.9333 | 0.0033 |
| 5 | 0.8 | 1/0.5 | 0.9633 | 73 | 36 | 0.8688 | 0.7943 | 0.7167 | 0.0367 |
| 5 | 0.8 | 1/1 | 0.9633 | 121 | 42 | 0.7962 | 0.7964 | 0.6 | 0.17 |
| 5 | 0.8 | 1/0.25 | 0.9633 | 73 | 36 | 0.8688 | 0.7822 | 0.7167 | 0.0367 |
| 5 | 0.9 | 1/0.5 | 0.9633 | 57 | 33 | 0.8872 | 0.7802 | 0.76 | 0.0233 |
| 5 | 0.9 | 1/1 | 0.9633 | 108 | 39 | 0.8078 | 0.7977 | 0.63 | 0.1667 |
| 5 | 0.9 | 1/0.25 | 0.9633 | 57 | 33 | 0.8872 | 0.781 | 0.76 | 0.0233 |
| 5 | 1.0 | 1/0.5 | 0.9633 | 47 | 34 | 0.8954 | 0.7886 | 0.78 | 0.01 |
| 5 | 1.0 | 1/1 | 0.9633 | 101 | 39 | 0.8117 | 0.7962 | 0.6433 | 0.1667 |
| 5 | 1.0 | 1/0.25 | 0.9633 | 47 | 34 | 0.8954 | 0.777 | 0.78 | 0.01 |
| 5 | 1.1 | 1/0.5 | 0.9633 | 44 | 36 | 0.8919 | 0.783 | 0.7867 | 0.0067 |
| 5 | 1.1 | 1/1 | 0.9633 | 98 | 41 | 0.809 | 0.7807 | 0.6433 | 0.1667 |
| 5 | 1.1 | 1/0.25 | 0.9633 | 44 | 36 | 0.8919 | 0.7872 | 0.7867 | 0.0067 |
| 5 | 1.2 | 1/0.5 | 0.9633 | 46 | 43 | 0.88 | 0.7649 | 0.77 | 0.0033 |
| 5 | 1.2 | 1/1 | 0.9633 | 97 | 47 | 0.8008 | 0.7975 | 0.6367 | 0.1567 |
| 5 | 1.2 | 1/0.25 | 0.9633 | 46 | 43 | 0.88 | 0.7668 | 0.77 | 0.0033 |

Summary:

| σ | Macro-F1 | Strict exact match | FP |
|---|---|---|---|
| 0 | 0.894–0.972 | 0.773–0.943 | 0–53 |
| 1 | 0.889–0.969 | 0.770–0.940 | 1–53 |
| 2 | 0.892–0.965 | 0.777–0.933 | 2–52 |
| 5 | 0.796–0.895 | 0.600–0.787 | 44–121 |

Equal weights (1/1) produce many ties and false positives (FP 45–53 at σ = 0). The 1/0.5 and 1/0.25 schemes give identical results.

---

## 12. Multi-fault failure analysis (13 strict failures of 30)

Test C: strict exact match **0.5667 (17/30)**; union credit 0.6000 (18/30).

| Subgroup | Cases | Strict failures | Union-credit failures |
|---|---|---|---|
| Exclusion-crossing pairs | 8 | 7 | 7 |
| Random pairs | 16 | 3 | 3 |
| Triples | 6 | 3 | 2 |

Per-case records (`results/v2/analysis/multi_fault_failures.csv`, Phase 1):

| case | group | regime | sigma | label | mechanisms | concluded | dominating_subsets | cause |
|---|---|---|---|---|---|---|---|---|
| lk_0176 | group1 | full_load | 2 | [fg_governor,fv_valve] | [m_fg_hunting,m_fv_response] | [[fv_valve]] | [[fv_valve]] | subset_minimality |
| lk_0177 | group1 | part_load | 2 | [fe_fouling,fv_valve] | [m_fe_deposit,m_fv_response] | [[fe_fouling]] | [[fe_fouling]] | subset_minimality |
| lk_0178 | group1 | startup | 0 | [fd_water_induction,ft_steam_condition] | [m_fd_drain,m_ft_inlet] | [[fd_water_induction]] | [[fd_water_induction]] | subset_minimality |
| lk_0179 | group1 | startup | 1 | [fb_bearing,fl_lubrication] | [m_fb_damage,m_fl_cooling] | [[fl_lubrication]] | [[fl_lubrication]] | subset_minimality |
| lk_0180 | group1 | full_load | 0 | [fg_governor,fv_valve] | [m_fg_offset,m_fv_response] | [[fv_valve]] | [[fv_valve]] | subset_minimality |
| lk_0181 | group1 | full_load | 1 | [fe_fouling,fv_valve] | [m_fe_deposit,m_fv_response] | [[fe_fouling]] | [[fe_fouling]] | subset_minimality |
| lk_0182 | group1 | full_load | 2 | [fd_water_induction,ft_steam_condition] | [m_fd_drain,m_ft_superheat] | [[fd_water_induction]] | [[fd_water_induction]] | subset_minimality |
| lk_0189 | group1 | startup | 2 | [fd_water_induction,fr_rotor] | [m_fd_casing,m_fr_sync] | [[fd_water_induction]] | [[fd_water_induction]] | subset_minimality |
| lk_0194 | group1 | part_load | 2 | [fe_fouling,fv_valve] | [m_fe_erosion,m_fv_response] | [[fe_fouling]] | [[fe_fouling]] | subset_minimality |
| lk_0197 | group1 | full_load | 1 | [fd_water_induction,fr_rotor] | [m_fd_casing,m_fr_sync] | [[fd_water_induction]] | [[fd_water_induction]] | subset_minimality |
| lk_0203 | group1 | full_load | 1 | [fg_governor,ft_steam_condition,fv_valve] | [m_fg_offset,m_ft_inlet,m_fv_response] | [[ft_steam_condition,fv_valve]] | [[ft_steam_condition,fv_valve]] | subset_minimality |
| lk_0204 | group1 | part_load | 2 | [fd_water_induction,fl_lubrication,fr_rotor] | [m_fd_drain,m_fl_cooling,m_fr_sync] | [[fd_water_induction,fl_lubrication]] | [[fd_water_induction,fl_lubrication]] | subset_minimality |
| lk_0200 | group2 | part_load | 0 | [fb_bearing,fl_lubrication,fo_overspeed] | [m_fb_damage,m_fl_flow,m_fo_speed] | [[fb_bearing,fo_overspeed],[fl_lubrication,fo_overspeed]] | [[fb_bearing,fo_overspeed],[fl_lubrication,fo_overspeed]] | subset_minimality |

Raw evidence E (eq. 30, before normalisation), injected label versus selected set (audit §9):

| Case | E(label) | E(selected) | Difference |
|---|---|---|---|
| lk_0176 | 2.647 | 2.111 | +0.536 |
| lk_0177 | 3.556 | 3.000 | +0.556 |
| lk_0178 | 2.500 | 2.000 | +0.500 |
| lk_0179 | 2.614 | 1.745 | +0.869 |
| lk_0180 | 2.422 | 1.922 | +0.500 |
| lk_0181 | 3.259 | 2.500 | +0.759 |
| lk_0182 | 3.240 | 2.030 | +1.210 |
| lk_0189 | 3.413 | 2.500 | +0.913 |
| lk_0194 | 3.950 | 3.000 | +0.950 |
| lk_0197 | 3.000 | 2.500 | +0.500 |
| lk_0200 | 3.000 | 2.500 / 2.500 | +0.500 |
| lk_0203 | 3.493 | 2.993 | +0.500 |
| lk_0204 | 4.407 | 3.907 | +0.500 |

**Finding.** In every failure, the injected label covers every present symptom, contains no refuted fault, passes exclusion, and has its injected primary mechanisms present, with no missing measurements. A **proper subset also covers** the symptoms, so subset-minimality removes the complete label *before* evidence ranking, even though the label always has higher evidence. The covering patterns are:
- valve covers governor symptoms (`0176`, `0180`, `0203`);
- fouling covers valve symptoms (`0177`, `0181`, `0194`);
- water induction covers steam-condition symptoms (`0178`, `0182`) and rotor symptoms (`0189`, `0197`, `0204`);
- lubrication covers bearing symptoms (`0179`);
- `0200` has reciprocal bearing and lubrication alternatives.

Contributing factors: supporting causal links that let one fault explain another's primary symptom; overlapping injected effects; size-first ordering.

**Interpretation.** Logical sufficiency is not diagnostic completeness (dictionary 8.21). The engine, signatures, weights and ranking were deliberately **not** changed. Alternatives (primary-cover minimality, evidence-aware parsimony, cost-based or probabilistic abduction) are future work and would need a fresh evaluation population.

---

## 13. Maintenance-planning examples

**Planner rules.**
- Every fault class has an inspect/confirm action and a correct action: 24 actions, 9 safety constraints.
- Priorities: `p1_immediate`, `p2_urgent_24h`, `p3_planned`, `p4_next_outage`.
  - Base priority from the worst present symptom the fault causes: severe → p2; warn → p3; otherwise p4.
  - A primary severe symptom of F_O, F_D or F_L → p1.
  - F_O always at least p2. F_E and F_I at least p3.
- Verification readings come from the normal edges of the abnormal keys.
- Every plan ends with: "Decision support only. Execute under the site's authorised procedures, permits and OEM instructions."
- **Validation (PV) is structural.** It checks diagnosed fault, known action, priority level, non-empty and known prerequisites, a verifiable abnormal key, safety constraints, and inspect + correct per fault. Since Phase 1.1 it also rejects unknown priorities, malformed items and prerequisites, and flattened ambiguous plans. **The actions have not been reviewed by a turbine engineer** (AUD-04).

### 13.1 Action catalogue

| Fault | Action | Kind | Description | Prerequisites | Safety constraints |
|---|---|---|---|---|---|
| `fv_valve` | `a_fv_stroke_test` | inspect | Stroke-test the control valve; compare position feedback with the command; check strainer differential pressure | [permit_to_work,operations_approval] | [] |
| `fv_valve` | `a_fv_repair` | correct | Free or repair the valve stem and actuator, clean the strainer, recalibrate the positioner | [permit_to_work,loto(steam_isolation),unit_tripped] | [requires(loto(steam_isolation))] |
| `fb_bearing` | `a_fb_confirm` | inspect | Confirm bearing metal temperature against the second thermocouple; trend vibration and high-frequency acceleration | [permit_to_work] | [] |
| `fb_bearing` | `a_fb_replace` | correct | Inspect the journal bearing at shutdown; replace damaged pads or re-babbitt | [permit_to_work,loto(steam_isolation),loto(lube_oil_system),unit_tripped] | [requires(unit_tripped)] |
| `fl_lubrication` | `a_fl_check` | inspect | Check oil header pressure, filter differential pressure and cooler water flow; start the standby pump or change over the filter or cooler | [permit_to_work,operations_approval] | [] |
| `fl_lubrication` | `a_fl_correct` | correct | Repair the pump or relief valve, clean the cooler or filter, take an oil sample | [permit_to_work,loto(lube_oil_system),unit_tripped,hot_work_prohibited(lube_system)] | [requires(hot_work_prohibited(lube_system)),requires(unit_tripped)] |
| `fs_seal` | `a_fs_check` | inspect | Check the gland-steam header regulator and gland exhauster; test the oil for water | [permit_to_work] | [] |
| `fs_seal` | `a_fs_correct` | correct | Adjust or repair the gland-steam regulator; purify the oil; renew gland seals at the next outage | [permit_to_work,loto(gland_steam)] | [] |
| `fg_governor` | `a_fg_check` | inspect | Verify the speed pick-ups and controller settings against trends of speed, command and valve position | [permit_to_work,operations_approval] | [] |
| `fg_governor` | `a_fg_retune` | correct | Retune the speed controller or replace the faulty pick-up or module under the control-system procedure | [permit_to_work,operations_approval,control_change_authorised] | [requires(control_change_authorised)] |
| `fr_rotor` | `a_fr_analyse` | inspect | Take vibration spectrum and phase readings; review alignment and balance records | [permit_to_work] | [] |
| `fr_rotor` | `a_fr_correct` | correct | Balance or realign the rotor; inspect for rub, bow or crack at shutdown | [permit_to_work,loto(steam_isolation),unit_tripped] | [requires(unit_tripped)] |
| `fc_condenser` | `a_fc_check` | inspect | Check air ejectors or vacuum pumps and cooling-water flow; run an air in-leakage test | [permit_to_work] | [] |
| `fc_condenser` | `a_fc_correct` | correct | Repair the air leak, restore cooling-water flow or clean the condenser tubes; reduce load meanwhile | [permit_to_work,loto(cooling_water),operations_approval] | [] |
| `fe_fouling` | `a_fe_test` | inspect | Run a performance test; check steam purity (silica, sodium) | [permit_to_work,operations_approval] | [] |
| `fe_fouling` | `a_fe_clean` | correct | Plan an on-line wash or blade cleaning or repair at the next outage | [permit_to_work,loto(steam_isolation),unit_tripped] | [requires(loto(steam_isolation))] |
| `ft_steam_condition` | `a_ft_boiler` | inspect | Notify boiler control; check the superheater and attemperator against inlet pressure and temperature | [operations_approval] | [] |
| `ft_steam_condition` | `a_ft_restrict` | correct | Restrict or hold load until inlet pressure, temperature and superheat are back in band | [operations_approval] | [] |
| `fd_water_induction` | `a_fd_drains` | inspect | Open casing and steam-line drains; check drain pots and attemperator spray valves | [operations_approval] | [] |
| `fd_water_induction` | `a_fd_hold` | correct | Trip or hold the unit while casing temperature difference stays high; do not restart until drains are clear | [operations_approval] | [] |
| `fi_instrument` | `a_fi_validate` | inspect | Cross-check the suspect sensor against redundant and analytical values; mark it untrusted in the control system | [permit_to_work] | [] |
| `fi_instrument` | `a_fi_replace` | correct | Recalibrate or replace the sensor or transmitter | [permit_to_work,instrument_isolation] | [requires(instrument_isolation)] |
| `fo_overspeed` | `a_fo_trip` | correct | Trip the unit or close the stop valves manually; confirm that speed is falling | [operations_approval] | [] |
| `fo_overspeed` | `a_fo_test` | inspect | Inspect the trip valve and overspeed protection; repeat the trip test before return to service | [permit_to_work,loto(steam_isolation),unit_tripped] | [requires(unit_tripped)] |

### 13.2 Unambiguous plan: hm_05 (lubrication)
See §7.1: `a_fl_check` and `a_fl_correct` at p3_planned, with verification P_o ≥ 1.3 bar(g) and T_b ≤ 95 °C.

### 13.3 Ambiguous conclusion with a common fault: `lk_0200` (C5, Phase 1.1 representation)

```
status diagnosed
conclusion [[fb_bearing,fo_overspeed],[fl_lubrication,fo_overspeed]]
ranked [0.2777777777469136-[fb_bearing,fo_overspeed],0.2777777777469136-[fl_lubrication,fo_overspeed],0.22222222219753085-[fb_bearing,fg_governor],0.22222222219753085-[fg_governor,fl_lubrication]]
Corrective-maintenance plan (advisory)
  pi_1 [p1_immediate] a_fo_trip (fo_overspeed, correct): Trip the unit or close the stop valves manually; confirm that speed is falling
      prerequisites: [operations_approval]
      verify: [verify(n_r,le(3015))]
  pi_2 [p1_immediate] a_fo_test (fo_overspeed, inspect): Inspect the trip valve and overspeed protection; repeat the trip test before return to service
      prerequisites: [permit_to_work,loto(steam_isolation),unit_tripped]
      verify: [verify(n_r,le(3015))]

The diagnosis is ambiguous between the alternative hypotheses [[fb_bearing,fo_overspeed],[fl_lubrication,fo_overspeed]].
These are alternatives, not confirmed simultaneous faults. The items above concern [fo_overspeed], common to all of them.
Do now, to resolve the ambiguity:
  pi_3 [p2_urgent_24h] a_fb_confirm (fb_bearing, inspect): Confirm bearing metal temperature against the second thermocouple; trend vibration and high-frequency acceleration
      prerequisites: [permit_to_work]
      verify: [verify(a_rms,le(10)),verify(oil_temp_rise,le(20))]
  pi_4 [p2_urgent_24h] a_fl_check (fl_lubrication, inspect): Check oil header pressure, filter differential pressure and cooler water flow; start the standby pump or change over the filter or cooler
      prerequisites: [permit_to_work,operations_approval]
      verify: [verify(a_rms,le(10)),verify(oil_temp_rise,le(20))]
Only if hypothesis [fb_bearing,fo_overspeed] is confirmed:
  pi_5 [p2_urgent_24h] a_fb_replace (fb_bearing, correct): Inspect the journal bearing at shutdown; replace damaged pads or re-babbitt
      prerequisites: [permit_to_work,loto(steam_isolation),loto(lube_oil_system),unit_tripped]
      verify: [verify(a_rms,le(10)),verify(oil_temp_rise,le(20))]
Only if hypothesis [fl_lubrication,fo_overspeed] is confirmed:
  pi_6 [p2_urgent_24h] a_fl_correct (fl_lubrication, correct): Repair the pump or relief valve, clean the cooler or filter, take an oil sample
      prerequisites: [permit_to_work,loto(lube_oil_system),unit_tripped,hot_work_prohibited(lube_system)]
      verify: [verify(a_rms,le(10)),verify(oil_temp_rise,le(20))]
Safety: no corrective action of an unconfirmed hypothesis is to be executed; constraints: [a_fb_replace-requires(unit_tripped),a_fl_correct-requires(unit_tripped),a_fl_correct-requires(hot_work_prohibited(lube_system))].
Decision support only. Execute under the site's authorised procedures, permits and OEM instructions.
```

Phase 1 (v2) produced a single flat plan for F_B, F_L and F_O, as if all three were confirmed (AUD-10).

### 13.4 Ambiguous conclusion without a common fault: hm_10 under C3

```
status diagnosed
conclusion [[fb_bearing],[fl_lubrication]]
Corrective-maintenance plan (advisory)

The diagnosis is ambiguous between the alternative hypotheses [[fb_bearing],[fl_lubrication]].
These are alternatives, not confirmed simultaneous faults. No fault is common to all of them.
Do now, to resolve the ambiguity:
  pi_1 [p3_planned] a_fb_confirm (fb_bearing, inspect): Confirm bearing metal temperature against the second thermocouple; trend vibration and high-frequency acceleration
      prerequisites: [permit_to_work]
      verify: [verify(t_b,le(95))]
  pi_2 [p3_planned] a_fl_check (fl_lubrication, inspect): Check oil header pressure, filter differential pressure and cooler water flow; start the standby pump or change over the filter or cooler
      prerequisites: [permit_to_work,operations_approval]
      verify: [verify(t_b,le(95))]
      measure or restore: [p_o,t_l_in,t_l_out]
Only if hypothesis [fb_bearing] is confirmed:
  pi_3 [p3_planned] a_fb_replace (fb_bearing, correct): Inspect the journal bearing at shutdown; replace damaged pads or re-babbitt
      prerequisites: [permit_to_work,loto(steam_isolation),loto(lube_oil_system),unit_tripped]
      verify: [verify(t_b,le(95))]
Only if hypothesis [fl_lubrication] is confirmed:
  pi_4 [p3_planned] a_fl_correct (fl_lubrication, correct): Repair the pump or relief valve, clean the cooler or filter, take an oil sample
      prerequisites: [permit_to_work,loto(lube_oil_system),unit_tripped,hot_work_prohibited(lube_system)]
      verify: [verify(t_b,le(95))]
Safety: no corrective action of an unconfirmed hypothesis is to be executed; constraints: [a_fb_replace-requires(unit_tripped),a_fl_correct-requires(unit_tripped),a_fl_correct-requires(hot_work_prohibited(lube_system))].
Decision support only. Execute under the site's authorised procedures, permits and OEM instructions.
```

Plans for tied conclusions changed in Phase 1.1 for C1 44, C2 110, C3 82, C4 85, C5 3, C6 4 and C7 3 of the 420 original cases. All other plans are byte-identical. PV and action match are unchanged.

---

## 14. Independent audit and remediation evidence

**Audit.** Independent technical and research audit of `55295eb`. Report dated 14 December 2026, expanded edition 15 December 2026, 61 pp.
- **Verdict:** "Proceed to Phase 2 with specified conditions".
- **Findings:** 20 (0 critical, 6 high, 10 medium, 3 low, 1 informational).
- **Verified:** locked data, historical results and behaviour preserved (all 2,940 results matched); test counts; the seven headline metric rows; the 11 F_D cases and 5 F_T alternatives.
- **Partially verified:** distinct contributions of the two search procedures; equation counts.
- **Contradicted:** robust handling of all invalid observations.
- **Unverifiable:** industrial validity; original framework compliance. The latter is now resolved: `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` §12.

**Audit conditions for proceeding (audit §13), and how each is met.**
1. Preserve `55295eb`: done.
2. Use 92.3 % strict as the primary headline: done.
3. Report 56.7 % multi-fault prominently: done.
4. Explain the equivalence of abductive and consistency candidates: §5.4.
5. Qualify engineering, explanation and maintenance validity claims: done throughout.
6. Correct reproduced defects in a separately authorised revision: Phase 1.1.
7. Obtain the original framework: done.

**Defensible research conclusion (audit §13, quoted):** "An explainable Prolog expert system combining deduction, bounded abductive covering, consistency filtering, defeasible reasoning and heuristic ranking achieved 92.33% strict exact match on 300 preserved synthetic cases. … Simultaneous faults proved more difficult. In all thirteen strict failures, a smaller set covered every present symptom despite observable primary evidence for the omitted fault. This explains why a logically sufficient diagnosis may remain incomplete. The study does not establish industrial generalisability."

### 14.1 Phase 1.1 corrections, checked against the audit's own counterexamples

| Audit counterexample | Phase 1 (audit) | Phase 1.1 |
|---|---|---|
| P_in = 60 bar, P_ex = 0 | `evaluation_error(zero_divisor)` | `diagnosed [[fi_instrument]]`; explanation prints |
| Entropy 0 at 8 kPa (eq. 45) | x = −0.077605, h = −12.643 kJ/kg accepted | `outside_model(compressed_liquid)`, no enthalpy |
| `lk_0040` plan, priority `bogus` | no violation | `[unknown_priority(pi_1, bogus)]` |
| `lk_0040`, consistency mode only | diagnosed F_D, explanation incomplete | diagnosed F_D, explanation complete |
| `lk_0200`, C5 | one plan for F_B, F_L and F_O | F_O unconditional; F_B and F_L inspections now; their corrective actions conditional |
| Abductive vs consistency candidate sets, 300 locked cases | 0 differ (multi-fault on); 61 differ (off) | Reproduced: 0 and 61 |

**Phase 1.1 verification results.**
- 307 tests + 1,210 sub-tests pass (Phase 1: 261 + 608).
- Locked SHA-256 unchanged.
- 368 historical files and 395 v2 files byte-identical.
- Data sets regenerate byte-identically.
- Conclusions and rankings unchanged for all 420 cases × C1–C7.
- Traces changed only by the added consistency step and the plan ids of tied cases.
- `results/v3` equals `results/v2` in every non-timing cell (strict comparator).

### 14.2 Disposition of all twenty findings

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
| AUD-20 | Info. | Original framework unavailable | **Open** | The framework was supplied to the student but is not yet stored in or readable from the repository | Requirement-by-requirement verification (the academic requirements matrix (ACADEMIC_REQUIREMENTS_MATRIX.md, pending), pending the framework file) |

---

## 15. Research contributions and limitations

### 15.1 Contributions supported by the evidence [interpretation for the writer]

1. A strictly Prolog expert system that integrates deductive, abductive and consistency-based diagnosis with explicit defaults and a non-probabilistic evidence ranking, evaluated by ablation (strict 0.7933 → 0.9233, C1 → C5).
2. Four-valued qualitative abstraction with explicit missing-data semantics and a coverage gate. Incomplete cases are answered "insufficient evidence", never "normal" (Test E).
3. Sensor-trust reasoning by analytical redundancy (power residual, redundant probes, physical ranges): Tests G and H 1.000 on synthetic data.
4. Auditable explanations with provenance for every reasoning mode, and advisory plans that keep alternative hypotheses distinct.
5. An empirical characterisation of parsimonious covering for simultaneous faults: logical sufficiency without diagnostic completeness (13/30 failures).
6. A reproducibility protocol: locked set, checksums, behaviour and component fingerprints, separate result revisions, independent audit.

### 15.2 Limitations (all must be disclosed)

- **Data:**
  - synthetic data only, with a shared generator and knowledge model (AUD-01);
  - possible pre-lock exposure (AUD-12);
  - small strata; no confidence intervals;
  - the F_D T_in discrepancy and temperature sensitivity (AUD-07);
  - the noise model is a tolerance-relative perturbation (AUD-14).
- **Engineering:**
  - 26 of 28 thresholds are assumptions, none yet literature-backed (AUD-05);
  - steam tables not validated against IAPWS-IF97 (8 kPa residual);
  - eq. 13 is a liquid-sizing proxy;
  - interval-scale ratios (eqs. 19, 20, 26);
  - raw vibration waveforms are not analysed (V_rms and order are supplied inputs);
  - extraction and reheat interfaces are not modelled.
- **Reasoning:**
  - subset-minimality bias (AUD-03);
  - abduction and consistency coincide in candidate generation (AUD-02);
  - the SLD tracer is restricted (AUD-11);
  - operational defaults with no formal non-monotonic semantics;
  - no calibration of confidence; the ranking can prefer a lower confidence value (AUD-13).
- **Explanation and maintenance:** structural completeness and validity only; no explanation-quality study; actions not engineering-reviewed (AUD-04).
- **Software:**
  - malformed non-numeric readings raise an exception (G40);
  - input-schema validation is limited (AUD-16);
  - the historical comparator tolerates appended rows (AUD-15);
  - SLD text traces are not byte-reproducible (AUD-18);
  - no branch-coverage measurement;
  - single platform (macOS).
- **Outside the knowledge base:**
  - vibration at orders outside 1X, 2X and 0.42–0.48X;
  - faults not in the 13 classes;
  - a fault whose only observable variable is missing while κ ≥ 0.80 (concluded "normal"; dictionary 8.15).

### 15.3 RQ answers available from the evidence (the basis for the §4.6 table and §7)

| RQ | Answer the evidence supports | Key figures |
|---|---|---|
| RQ1 | High accuracy on synthetic single faults and normal cases; much weaker on simultaneous faults | Strict 0.9233; B 0.9861; C 0.5667; macro-F1 0.9588 |
| RQ2 | Qualitative four-band abstraction of indicators derived from thermodynamic, flow, mechanical and control equations; mechanism groups; causal roles with exclusions; regime gating | 55 equations (32 meaningful); 28 symptoms; 24 mechanisms |
| RQ3 | Horn rules diagnose single faults reliably but cannot form multi-fault sets; SLD traces demonstrated (restricted tracer) | C1 strict 0.7933; hm_07 |
| RQ4 | Missing data → abstention rather than false normal; sensor checks catch conflicting and instrument cases; performance degrades under σ = 5 perturbation | E 0.8333 (4 abstentions); G, H 1.000; σ = 5 strict 0.600–0.787 |
| RQ5 | Subset-minimal covering generates plausible hypothesis sets and raises candidate hits, but creates ties without ranking and misses supersets | Hits 246 → 276; strict 0.7933 → 0.6433 (C1 → C2); C 0.5667 |
| RQ6 | Conflict-based rejection removes non-covering candidates (+5.67 points); candidate generation coincides with abduction under one component per fault | 300/300 identical; 61/300 differ with single-fault |
| RQ7 | Positive-evidence exceptions that only lower warn levels; severe never lowered (tested) | C3 → C4 +2.67 points; d2/d3 tests |
| RQ8 | Heuristic evidence orders logically derived candidates without creating any; largest single gain; not a probability | C4 → C5 +19.67 points with hits fixed at 277 |
| RQ9 | A trace per diagnosis with all required elements; structural completeness verified for every mode combination; quality not assessed | ER 1.000 |
| RQ10 | Catalogue-based plans with priorities, prerequisites, safety constraints and verification; ambiguous conclusions planned as alternatives; appropriateness not engineering-validated | PV 1.000; action match 0.9344 (circular) |
| RQ11 | More modes → more coverage and candidates but more ties until evidence ranking; explanation costs ≈ 20 % time; sub-millisecond per case | Coverage 0.970 → 0.987; 0.969 vs 0.788 ms |
| RQ12 | Fully reproducible (checksums, fingerprints, byte-identical regeneration, independent audit reproduction); extensibility argued but not demonstrated | 307 tests; v3 = v2 |

---

## 16. Required figures, tables and appendices: content specification

**Figures (§6.3; LaTeX/TikZ; none produced yet).**

| Figure | Content |
|---|---|
| 1 Steam-turbine functional architecture | Admission and control valves → nozzle and stages → exhaust and condenser; rotor and bearings, lube system, glands, drains, trip system, instrumentation; the 23 core variables placed on it |
| 2 Fault taxonomy | 13 classes grouped by component (§4.1) |
| 3 Observation-to-diagnosis workflow | §3.2 steps 1–9 |
| 4 Knowledge-representation model | Fault → mechanism group (all-present) → symptom (four-band status) → indicator (equation) → variable; supporting and exclusion links; defaults acting on statuses |
| 5 Prolog architecture | Modules by layer (§3.1) |
| 6 Inference trace | hm_05 SLD derivation (§7.3), hand-annotated |
| 7 Explanation workflow | Trace step order (§3.2, step 10) → printer → completeness check |
| 8 Experimental protocol | Generator → dev (108) / locked (300, SHA-256) → C1–C7 × tests A–J → metrics; sensitivity grid; independent audit |
| 9 Confusion matrix or performance plot | §10.7 heat map, and/or a bar chart of strict exact match by configuration (§10.1) |
| 10 Diagnosis-to-maintenance decision chain | Conclusion → (unambiguous) plan items, or (tied) common / discriminating / conditional + safety hold → priority → prerequisites → verification → disclaimer (§13.3) |

**Tables (§6.2).**
- Literature synthesis: from the literature review.
- Fault taxonomy: §4.1.
- Variable dictionary: §4.2.
- Mathematical-model table: §4.4.
- Predicate catalogue: `docs/PREDICATES.md`.
- Rule catalogue: §5.3.
- Knowledge-source traceability: build per proposition (literature brief §3).
- Dataset schema: §8.1.
- Case distribution: §8.3.
- Test matrix: tests A–J × configurations × metrics.
- Confusion matrix: §10.7.
- Performance metrics: §10.1, §10.4.
- Ablation results: §10.1–10.3, §11.1.
- Explanation-quality assessment: *not available; must be designed* (e.g. a rubric over the 12 handmade explanations), or the absence stated.
- Maintenance-plan validation: structural PV plus action match, labelled as structural.
- RQ traceability: §15.3 plus `docs/RESEARCH_TRACEABILITY.md`.

**Appendices A–K.**
- A: `docs/PREDICATES.md` (193 predicates).
- B: `USER_GUIDE.md` queries.
- C: §4.2–4.3 and §5.2 (add data type and source columns).
- D: `docs/EQUATION_AUDIT.md`.
- E: §5.
- F: locked set and generator, expected and observed outputs (`results/v3/traces/lk_*.pl`).
- G: §8 and `data/schema.md`.
- H: `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` and `docs/TRACEABILITY.md`.
- I: `results/v3/`.
- J: `src/`.
- K: matrix §11.1.

---

## 17. Outstanding literature and engineering validation requirements

1. **Literature.** 70–90 sources, distributed by area; at least 60 % recent peer-reviewed where the topic permits; EndNote; APA 7. Currently 23 verified references, mostly classic or standards. See `docs/LITERATURE_RESEARCH_BRIEF.md`.
2. **Research-gap table** (§1.5) derived from the reviewed literature.
3. **Knowledge-source traceability table** (§3.3): source, proposition, predicate, rule, validation status, location for each threshold, mechanism and action.
4. **Thresholds.** Literature or standards evidence for the 26 assumption rows, or explicit retention as assumptions.
5. **Steam tables.** Check against IAPWS-IF97 reference values, including the 8 kPa row.
6. **Fault signatures and effects.** Literature support for the 24 mechanisms, the 57 causal roles and the 6 exclusions.
7. **Maintenance actions.** Literature or practice support; ideally an engineer's review. Otherwise state the absence.
8. **Explanation-quality assessment and maintenance-plan validation** beyond structural measures, or a clearly stated limitation.
9. **Formal write-up.** FOL formulas, a worked SLD proof, worked minimal-covering and hitting-set examples, and the equivalence argument.
10. **Requirements specification** (FR/NFR, user roles; §3.1) and the development-procedure narrative (§5.2).
11. **Figures** (10) and the executive summary.

---

## 18. Source-file and revision references

**Revisions.**
- Initial implementation: `36ef594`.
- Locked-set record: `57f31e1`.
- Phase 1 closure (experimental reference): **`55295eb`**.
- Phase 1.1 corrections:
  - `02dc012` AUD-06;
  - `ca913db` AUD-08;
  - `05be572` AUD-04;
  - `ff4cd9b` AUD-09;
  - `c916916` AUD-10;
  - `b254c72` v3 results;
  - `ba85975`, `5ac2e49`, `186028e` documentation and audit reconciliation;
  - final freeze commit: see `docs/IMPLEMENTATION_FREEZE.md`.

**Environment:** SWI-Prolog 10.1.5 (arm64-darwin); macOS 15.1 (Darwin 24.1.0, Apple silicon); Visual Studio Code with the Claude Code extension. Libraries (bundled with SWI-Prolog): lists, apply, aggregate, pairs, option, plunit, random, csv, statistics, readutil, sha, yall.

**Commands.**
- Tests: `swipl -g run_tests -t halt tests/run_tests.pl`.
- Results into a new directory: `swipl -g "run_all('results/v3x', [])" -t halt experiments/run_all.pl`.
- Strict comparison: `swipl -g "strict_compare('results/v3', 'results/v3x')" -t halt experiments/strict_compare.pl`.
- Interactive: `swipl src/main.pl`, then `run_case(hm_05).`

### 18.1 Files the student should supply to the writer (the writer cannot open the repository)

| Purpose | Files |
|---|---|
| Requirements and status | `docs/reference/MSc_KRR_Mini_Project_15_Industrial_Steam_Turbine_Fault_Diagnosis_Framework.pdf`, `docs/ACADEMIC_REQUIREMENTS_MATRIX.md` |
| Evidence | this file, `docs/ACADEMIC_REPORT_EVIDENCE.md`, `docs/ESSENTIAL_AUDIT_REMEDIATION_REPORT.md`, `docs/reference/Turbine-Audit-Complete.docx` |
| Literature | `docs/LITERATURE_RESEARCH_BRIEF.md`, `docs/literature/shortlist.ris`, `docs/literature/shortlist.md` |
| Knowledge base | `ENGINEERING_DICTIONARY.md` (v0.4.3), `docs/RULES.md`, `docs/PREDICATES.md`, `docs/EQUATION_AUDIT.md`, `docs/SPEC_DEVIATION_REGISTER.md` |
| Analyses | `docs/MULTI_FAULT_FAILURE_ANALYSIS.md`, `docs/METRICS_AUDIT.md`, `docs/NOISE_MODEL_REVIEW.md` |
| LaTeX tables | `results/v3/headline_metrics.tex`, `ablation.tex`, `by_test.tex`, `metrics_c5.tex`, `confusion_c5.tex`, `sensitivity.tex`, `timing.tex` |
| Traces for worked examples | `results/traces/sld_hm_05.txt`, `results/traces/sld_hm_07.txt`, `results/traces/explain_hm_*.txt`; current explanations via `run_case/1` |
| User documentation | `README.md`, `USER_GUIDE.md`, `data/schema.md`, `VERSION` |
| Development record (for §5.2) | `docs/CHANGELOG.md`, `docs/TEST_LOG.md`, `docs/TECHNICAL_VALIDATION_REPORT.md` |
| Source code (Appendix J) | `src/*.pl`, `data/generator.pl`, `experiments/*.pl`, `tests/*.pl` |
