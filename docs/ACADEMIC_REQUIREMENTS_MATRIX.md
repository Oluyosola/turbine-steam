# Academic requirements matrix

Controlling specification: *Expert Systems Mini-Project 15 — Development of an Explainable Prolog-Based Expert System for Industrial Steam Turbine Fault Diagnosis and Corrective Maintenance Planning. Framework for MSc Students, 2026* (13 pages), stored at `docs/reference/MSc_KRR_Mini_Project_15_Industrial_Steam_Turbine_Fault_Diagnosis_Framework.pdf`.

Page numbers are the framework's own; they coincide with the PDF page index. Quotations are verbatim, with only line-break spacing restored. Prepared 2026-12-15 at the implementation freeze (branch `phase-1.1-audit-remediation`). This matrix resolves audit finding AUD-20 (§12).

**Status values.**
- **Met:** implementation and evidence exist and satisfy the requirement.
- **Partly met:** evidence exists but is incomplete, or only structural.
- **Report task:** the requirement is satisfied by writing in the report; the technical evidence it needs exists unless stated otherwise.
- **Not met:** neither evidence nor written material exists yet.

"Evidence" points to repository files. The report-writing agent receives their content through `docs/REPORT_WRITING_HANDOVER.md`.

---

## 1. Front matter and report structure

| ID | Exact requirement | Page | Evidence | Status | Outstanding | Report location |
|---|---|---|---|---|---|---|
| FM-1 | Title: "Development of an Explainable Prolog-Based Expert System for Industrial Steam Turbine Fault Diagnosis and Corrective Maintenance Planning" | 1 | `README.md`, all phase documents | Met | Use verbatim on the title page | Title page |
| FM-2 | Short title: "Prolog-Based Intelligent Industrial Steam Turbine Fault Diagnosis and Maintenance Planning System" | 1 | — | Report task | Use as running or short title | Title page |
| FM-3 | "Write a 200–300 word executive summary … The final student submission should state: (i) the industrial steam-turbine context and operational consequence of undetected faults; (ii) the specific diagnostic and maintenance-planning problem; (iii) the KRR concepts used; (iv) the engineering variables and formal knowledge representation adopted; (v) the strictly Prolog implementation; (vi) the dataset/test-case construction; (vii) the experimental validation protocol; (viii) the principal quantitative results obtained; and (ix) the contribution and limitations. The final version must not claim results that were not actually measured." | 2 | `docs/executive_summary.md` (draft, 300 words, Phase 1) | Partly met | Rewrite against items (i)–(ix). Use strict exact match 92.33 % and Test C 56.67 %. Do not include element (i)'s consequences without literature | Before §1 |
| FM-4 | "Contents" | 2 | — | Report task | Table of contents | Before §1 |
| FM-5 | Checklist: "Project title and executive summary appear before Section 1." | 12 | — | Report task | — | Front matter |
| FM-6 | Deliverable 1: "a seven-section research report" | 10 | — | Not met (writing pending, as planned) | Write §1–§7 (below) | Whole report |
| FM-7 | Checklist: "Sections 1–7 are complete and logically connected." | 12 | — | Not met | — | Whole report |

**The seven sections.** These are the framework's own section titles (pp. 3–11), which the report follows:

| Report section | Framework heading | Pages | Sub-sections |
|---|---|---|---|
| 1 | Introduction | 3–4 | 1.1 Engineering Context · 1.2 Fault-Diagnosis Context · 1.3 KRR Context · 1.4 Problem Statement Framework · 1.5 Research Gap Framework · 1.6 Aim · 1.7 Research Questions · 1.8 Specific Objectives · 1.9 Literature Requirement |
| 2 | Theoretical Foundation and Knowledge Representation | 4–7 | 2.1 Industrial Steam-Turbine Engineering Foundation · 2.2 Fault Universe · 2.3 Observation Vector · 2.4 Required Mathematical Formulation (2.4.1–2.4.8) · 2.5 Knowledge Representation Requirements · 2.6 KRR Reasoning Requirements |
| 3 | Design and Development of the Prolog Expert System | 8–9 | 3.1 System Requirements · 3.2 System Architecture · 3.3 Knowledge Acquisition and Validation · 3.4 Strict Prolog Implementation · 3.5 Inference Engine · 3.6 Evidence and Uncertainty · 3.7 Corrective Maintenance Planner · 3.8 Explanation Facility |
| 4 | Dataset, Experimental Methodology and Evaluation | 9–10 | 4.1 Dataset Framework · 4.2 Experimental Cases · 4.3 Experimental Protocol · 4.4 Evaluation · 4.5 Ablation and Sensitivity Analysis · 4.6 Research-Question Traceability |
| 5 | Expert-System Software Development, Documentation and Reproducibility | 10 | 5.1 Development Environment · 5.2 Development Procedure · 5.3 Software Testing · 5.4 Reproducibility · 5.5 User Documentation |
| 6 | Assessment Framework and Research Deliverables | 10–11 | 6.1 Required Technical Deliverables · 6.2 Required Tables · 6.3 Required Figures · 6.4 KRR Assessment Criteria · 6.5 Engineering Assessment Criteria · 6.6 Software Assessment Criteria |
| 7 | Conclusion and Final Project Specification | 11 | The complete chain; critical statement of capability, evidence, uncertainty, out-of-scope cases and limitations; answers to all RQs |
| App. | A–K | 11–13 | A Predicate Reference · B Suggested Prolog Queries · C Variable and Threshold Dictionary · D Extended Mathematical Formulation · E Knowledge-Base Specification · F Validation and Test Cases · G Dataset Documentation · H Software Traceability Matrix · I Supplementary Results · J Complete Prolog Source Code · K Final Submission Checklist |

**Interpretation of Section 6 [I].** The framework's §6 specifies deliverables, required tables and figures, and assessment criteria (§6.4–6.6), not a results chapter; the results belong to §4.4–4.6. The report's Section 6 should therefore be an *assessment of the delivered system against the KRR, engineering and software criteria of §6.4–6.6*, with an inventory of the §6.1 deliverables, §6.2 tables and §6.3 figures. This reading should be confirmed with the supervisor; the framework does not say it explicitly.

---

## 2. Section 1 — Introduction

| ID | Exact requirement | Page | Evidence | Status | Outstanding | Report |
|---|---|---|---|---|---|---|
| 1.1 | "Establish the role of industrial steam turbines in combined-cycle, cogeneration, process-steam, refinery, petrochemical, power-generation and other energy-intensive facilities. Explain the turbine train as a coupled thermodynamic, fluid, mechanical and control system. Discuss why changes in steam conditions, rotor dynamics, bearings, lubrication, seals, valves and instrumentation can propagate across the train." | 3 | Reference machine (`ENGINEERING_DICTIONARY.md` §1); coupled-variable model (dictionary §7) | Report task (needs literature) | Literature on turbine applications and coupling | §1.1 |
| 1.2 | "Frame diagnosis as inference from incomplete, noisy and sometimes conflicting observations. Require students to distinguish symptom, abnormal condition, fault hypothesis, root cause and maintenance action. Explain why a rule-only symptom lookup table is insufficient for an MSc KRR project." | 3 | Symptom statuses (`src/symptoms.pl`), fault hypotheses (`abduction.pl`), mechanisms (`signatures.pl`), actions (`planner.pl`); Tests E–G | Report task | Define the five terms and map each to the implementation; root cause is represented only at mechanism level | §1.2 |
| 1.3 | "Require a critical discussion of first-order logic, Horn clauses, unification, SLD resolution, deductive diagnosis, abductive diagnosis, consistency-based diagnosis, defaults/exceptions, evidence aggregation, explanation facilities, expressiveness and tractability. Connect each concept to an implemented software feature rather than describing KRR only theoretically." | 3 | Every concept has an implementation (handover §5; evidence §6–§10) | Report task | Critical discussion with literature; must include the audit's qualifications (restricted SLD tracer AUD-11; shared abductive/consistency semantics AUD-02) | §1.3 |
| 1.4 | "Define the problem in terms of converting measured steam-turbine observations into an explainable fault hypothesis and a defensible corrective-maintenance recommendation while preserving traceability from observation to rule to conclusion. Identify the limitations of purely data-driven classification and purely numerical threshold alarms that motivate a symbolic KRR layer." | 3 | Trace chain (`engine:build_trace/2`) | Report task | Literature on data-driven and alarm-based diagnosis | §1.4 |
| 1.5 | "Prepare a literature-supported gap table with columns: prior approach, engineering system, reasoning method, representation, uncertainty treatment, explanation capability, maintenance planning, limitation, and gap addressed by this project. Do not invent gaps; derive them from the reviewed literature." | 3 | — | Not met | Requires the literature review (`docs/LITERATURE_RESEARCH_BRIEF.md`) | §1.5 (Table: literature synthesis/gap) |
| 1.6 | "Aim: To build and test an explainable Prolog expert system that uses logic-based knowledge and reasoning to diagnose industrial steam-turbine faults and recommend appropriate corrective maintenance actions." | 3 | Whole system | Met (technical) | State verbatim. "Appropriate" actions are not engineering-validated (AUD-04) | §1.6 |
| 1.7 | "Answer the following questions experimentally and analytically:" RQ1–RQ12 (§3 below) | 3–4 | `docs/RESEARCH_TRACEABILITY.md` | See §3 | — | §1.7, §4.6, §7 |
| 1.8 | "The completed project should:" objectives 1–22 (§4 below) | 4 | `docs/RESEARCH_TRACEABILITY.md` §2 | See §4 | — | §1.8 |
| 1.9a | "Target 70–90 unique scholarly sources." | 4 | 23 verified references (`docs/literature/shortlist.ris`) | Not met | 47–67 more sources | References |
| 1.9b | "Recommended distribution: Introduction 8–12; steam-turbine engineering 10–15; KRR and logic 10–15; fault diagnosis 15–20; Prolog/expert systems 8–12; maintenance planning 8–12; evaluation/explainable AI 8–12." | 4 | — | Not met | Plan by area in the literature brief | All sections |
| 1.9c | "At least 60% should be recent peer-reviewed literature where the topic permits." | 4 | Existing 23 are mostly classic or standards | Not met | Recent peer-reviewed sources | References |
| 1.9d | "Manage references with EndNote and format the final reference list in APA 7th edition." | 4 | RIS file for EndNote import | Partly met | Import into EndNote; APA 7 formatting | References |

## 3. Research questions (pages 3–4; quoted verbatim)

| RQ | Exact wording | Evidence (verified) | Status | Outstanding | Report |
|---|---|---|---|---|---|
| RQ1 | "How accurately can the expert system diagnose predefined steam-turbine fault classes from engineering observations?" | C5 strict exact match 0.9233 (277/300); union-credit 0.9267; macro-F1 0.9588; per-class F1 0.919–1.000; no false alarm on 30 normal cases (`results/v3/headline_metrics.csv`, `metrics_c5.csv`, `false_alarms.csv`) | Answerable (synthetic data only) | Eq. 36 accuracy per class must also be reported | §4.4, §7 |
| RQ2 | "How should thermodynamic, fluid, mechanical and control knowledge be represented for symbolic reasoning?" | Four-band qualitative abstraction, mechanism groups, causal roles, exclusions, regime applicability (dictionary §4, §6) | Partly answerable (design evidence; no comparative representation study) | Analytical argument with literature; FOL formulation | §2.5, §3.4, §7 |
| RQ3 | "How effectively do Horn clauses, unification and SLD resolution support multi-symptom diagnosis?" | 24 Horn clauses; C1 strict 0.7933; C1 proposes single faults only (hm_07); SLD traces `results/traces/sld_hm_05.txt`, `sld_hm_07.txt` (restricted tracer, AUD-11) | Answerable | Worked proof by hand | §2.6, §4.5, §7 |
| RQ4 | "How does the system behave when observations are incomplete, noisy or conflicting?" | Test E 0.8333 (4 abstentions, never "normal"); Test F 0.8333; Test G 1.000; Test H 1.000 (24 cases); sensitivity σ = 5: strict 0.600–0.787 | Answerable (synthetic perturbation, not sensor noise; D-01, AUD-14) | Discuss the coverage-gate limit (dictionary 8.15) and G40 (malformed values) | §4.4–4.5, §7 |
| RQ5 | "How can abductive reasoning generate plausible fault hypotheses from observed symptoms?" | Subset-minimal covering; label-in-candidates 0.82 (C1) → 0.92 (C2); Test C strict 0.5667 (13 failures from subset-minimality, AUD-03) | Answerable | — | §2.4.7, §4.4, §7 |
| RQ6 | "How can consistency-based reasoning reject diagnoses inconsistent with observations?" | Conflicts, hitting sets, rejection; C2 → C3 strict 0.6433 → 0.7000; candidate generation equal to abduction in 300/300 cases (61/300 differ with multi-fault off) (AUD-02) | Partly answerable | Formal equivalence write-up; separate rejection from generation | §2.4.7, §3.5, §7 |
| RQ7 | "How should default rules and exceptions be represented without producing unsafe conclusions?" | d1–d5, safety rule tested; C3 → C4 strict 0.7000 → 0.7267 | Answerable (operational; no formal non-monotonic semantics, audit App. C) | — | §2.6, §3.5, §7 |
| RQ8 | "How can weighted or probabilistic evidence complement, without replacing, logical reasoning?" | Heuristic evidence; C4 → C5 strict 0.7267 → 0.9233 with label-in-candidates unchanged at 277; evidence never creates candidates (tested); no calibration | Answerable | Distinguish heuristic from probability (eqs. 32–33 not implemented) | §2.4.5–2.4.6, §3.6, §7 |
| RQ9 | "How can the system generate an auditable explanation for each diagnosis?" | Trace and explanation for every case; ER = 1.000 (structural); consistency provenance since Phase 1.1 | Partly answerable (structural completeness ≠ quality) | Explanation-quality assessment (§6.2 table) | §3.8, §4.4, §7 |
| RQ10 | "How can diagnostic conclusions be transformed into corrective-maintenance recommendations?" | Planner; PV = 1.000 (structural); action match 0.9344 (circular); ambiguous conclusions planned as alternatives (Phase 1.1) | Partly answerable (no engineering review) | Maintenance-plan validation table; engineering review | §3.7, §4.4, §7 |
| RQ11 | "What trade-offs exist among knowledge-base expressiveness, inference coverage, reasoning time and maintainability?" | Ablation C1–C7; coverage 0.970–0.987; C5 median 0.969 ms vs C7 0.788 ms; inferences 18,855 vs 15,074 (v3) | Partly answerable | Maintainability not measured; expressiveness discussion | §4.5, §7 |
| RQ12 | "How reproducible and extensible is the resulting strictly-Prolog software application?" | Locked checksum gate; byte-identical regeneration; historical results reproduced; behaviour and component fingerprints; 307 tests | Partly answerable | Extensibility not demonstrated (e.g. adding a class) | §5.4, §7 |

Framework §4.6 (p. 10): "Provide a table mapping every RQ to: theoretical basis, implementation component, experiment, metric/result and conclusion. Every RQ must be answerable from evidence in the submitted work." The conclusion column is a report task.

## 4. Specific objectives (page 4; quoted verbatim)

| # | Exact objective | Evidence | Status | Outstanding |
|---|---|---|---|---|
| 1 | "review industrial steam-turbine architecture and operating principles" | Dictionary §1 (reference machine only) | Not met | Literature review (report §2.1) |
| 2 | "classify credible turbine, valve, bearing, lubrication, seal, condenser/interface and instrumentation faults" | 13 classes (`ontology.pl`) | Met (taxonomy); credibility needs literature | Justify from literature (§2.2 requires justification of refinements) |
| 3 | "identify measurable variables and diagnostic symptoms for each fault class" | 25 variables, 28 symptoms, mechanism table | Met | — |
| 4 | "formulate engineering relationships used to derive diagnostic indicators" | Eqs. 1–55 inventory | Met | — |
| 5 | "construct an ontology/predicate vocabulary for turbine components, observations, faults and actions" | `ontology.pl`, `signatures.pl`, `planner.pl`, `docs/PREDICATES.md` | Met | KR model figure |
| 6 | "encode selected knowledge in first-order and Horn-clause form" | Horn clauses (`rules_deductive.pl`); FOL in prose and set notation only | Partly met | FOL formulas (gap G17) |
| 7 | "implement the knowledge base strictly in Prolog" | SWI-Prolog only | Met | — |
| 8 | "demonstrate unification and SLD-resolution traces" | `trace_sld.pl`; two trace files | Met with qualification (restricted tracer) | — |
| 9 | "implement deductive diagnosis" | `rules_deductive.pl` | Met | — |
| 10 | "implement abductive diagnosis" | `abduction.pl` | Met | — |
| 11 | "implement consistency-based diagnosis" | `consistency.pl` | Met (equivalent candidates under default config; AUD-02) | Discussion |
| 12 | "represent defaults and exceptions explicitly" | `defaults.pl` | Met | — |
| 13 | "implement evidence weighting or confidence without replacing logical entailment" | `evidence.pl` | Met | — |
| 14 | "implement an explanation facility that exposes rules and observations used" | `explain.pl`, traces | Met | — |
| 15 | "construct corrective-maintenance rules linked to diagnosed faults" | `planner.pl` | Met (not engineering-reviewed) | — |
| 16 | "document the software architecture and development process" | README, handover, CHANGELOG, TEST_LOG | Partly met | Development narrative (§5.2) and architecture figure |
| 17 | "create a reproducible labelled test dataset or benchmark case set" | `data/` (108 dev, 300 locked, 18 handmade) | Met | — |
| 18 | "test normal, single-fault, multiple-fault, ambiguous, incomplete and conflicting cases" | Tests A–H | Met | — |
| 19 | "quantify diagnostic performance and reasoning performance" | `results/v3/` | Met | — |
| 20 | "assess explanation quality and maintenance-plan validity" | ER, PV (structural only) | Partly met | Explanation-quality and plan-validation assessments |
| 21 | "evaluate expressiveness, coverage, tractability and reproducibility" | Coverage, timing, inferences, reproducibility | Partly met | Expressiveness and maintainability discussion |
| 22 | "critically discuss limitations and future extensions" | Limitations collected in the evidence package §21 | Report task | §7 |

## 5. Section 2 — Theoretical Foundation and Knowledge Representation

| ID | Exact requirement | Page | Evidence | Status | Outstanding | Report |
|---|---|---|---|---|---|---|
| 2.1 | "Cover steam admission, expansion through stages, nozzle/flow passages, rotor and shaft, bearings, lubrication, glands/seals, extraction or reheat interfaces, exhaust/condenser conditions, governing valves, trip systems and instrumentation. Explain normal operating regimes before defining abnormal conditions." | 4 | Reference machine and five regimes (dictionary §1, §4.5) | Report task (needs literature) | Extraction/reheat interfaces are not modelled; say so | §2.1, Fig. functional architecture |
| 2.2 | "F = {FV, FB, FL, FS, FG, FR, FC, FE, FT, FD, FI, FO, FN} … Students may refine the taxonomy, but every added or removed class must be justified." | 5 | Exactly these 13 classes, unchanged | Met | Fault taxonomy table and figure | §2.2 |
| 2.3 | "Define a project-specific vector, for example, x = [Pin, Tin, Pex, Tex, ṁs, Nr, ω, Po, Tb, Tl, Pl, ∆Pv, xv, eg, Vrms, arms, fv, ηt, Psh]ᵀ. All symbols must be defined in the final report. Distinguish measured variables, calculated indicators, reference values and inferred states." | 5 | 25 variables (`variable/5`, kinds measured/calculated-upstream); references `ref/2`, `reference_at/3`; inferred states = symptom statuses | Met (technical) | Report the project's vector, and note differences from the example: P_l is represented by P_o at the oil header; ω is calculated; T_l is split into T_l,in and T_l,out | §2.3, App. C |
| 2.4 | "The project must contain at least 25 meaningful equations; 35–45 are recommended. Equations must support engineering interpretation or KRR reasoning rather than being inserted only to increase count." | 5 | 55 numbered; 43 implemented (audit: 42 separately classified); 46 distinct; **32 meaningful** (`docs/EQUATION_AUDIT.md`) | Met (≥ 25). The recommended 35–45 is **not** reached under the project's strict "meaningful" convention | Present the counting conventions (AUD-17). Formal KRR definitions that are genuinely used could be numbered and counted: band classification, refutation, set exclusion, covering, hitting set, set-based E(H), borderline e_i, safety-first ordering. Do not add equations only to raise the count | §2.4, App. D |
| 2.4.1 | Eqs. (1)–(8) and symbol definitions (Π_s, Ẇ_t, η_t, Ẇ_sh, ω, P_sh, Δh_t, Q̇) | 5 | Eqs. 1–7 implemented (eq. 3 used inversely; eqs. 4 and 6 are one relation); eq. 8 report-only | Met | Define every symbol | §2.4.1 |
| 2.4.2 | Eqs. (9)–(15) (ṁ = ρAv, Re, Ma, ΔP_v, Q_v = C_v √(ΔP_v/SG), φ_v, r_Q) | 5–6 | Eqs. 13–15 implemented (normalised liquid-sizing proxy); 9–12 report-only | Met with limitation | State the choked-flow / compressibility limitation (EQUATION_AUDIT eq. 13) | §2.4.2 |
| 2.4.3 | Eqs. (16)–(21) (V_rms, a_rms, e_N, e_b, e_o, K_v) | 6 | 16–17 are pre-processing outside the system; 18 diagnostic; 19–21 display-only | Partly met | Celsius and gauge ratios (19, 20, 26) have no scale-invariant meaning; present them as indices or differences (G29) | §2.4.3 |
| 2.4.4 | Eqs. (22)–(26) (ΔT_l, Q̇_l, η_HX, R_th, P_l,dev) | 6 | 22 diagnostic; 26 display-only; 23–25 report-only | Partly met | — | §2.4.4 |
| 2.4.5 | Eqs. (27)–(31) and: "The student must specify whether these quantities are heuristic scores, probabilities, or both; they must not be presented as probabilities without justification." | 6 | E(H), C(H) heuristic (dictionary 8.7, 8.18); output text says "not a probability" | Met | State that eq. 30 is implemented per fault *set* (a variant of the per-fault sum); eq. 28 is unused; eq. 51's literal helper is unused | §2.4.5, §3.6 |
| 2.4.6 | Eqs. (32)–(35) and: "Use Bayesian expressions only if probabilities are estimated or explicitly treated as assumptions. Explain the distinction between probabilistic ranking and logical entailment." | 7 | 32–33 not implemented by design; 34 = `abduce/3`; 35 = `consistent_diagnoses/3`, `reject/4` | Met (technical) | Present 32–33 as reasoned exclusion, with the distinction explained | §2.4.6 |
| 2.4.7 | "Require the formalization of a diagnosis as a hypothesis set H such that KB ∪ H ⊨ Obs, with minimality criteria stated explicitly. For consistency-based diagnosis, require Diag to restore consistency between knowledge, observations and fault assumptions. Define all logical symbols used." | 7 | Dictionary §5.7, §6.3; audit App. C formalisation | Partly met | Formal write-up including the equivalence proof sketch (audit App. C) and the single-fault path | §2.4.7 |
| 2.4.8 | Eqs. (36)–(43) and: "Define TP, TN, FP, FN; Nanswered; Ncases; tj; Nexplained; Ndiagnosed; Nvalid plans; and Nplans. If multi-class diagnosis is used, report macro/micro averaging where appropriate." | 7 | All implemented and unit-tested (`tests/test_metrics.pl`); macro and micro reported | Met | Eq. 36 "Accuracy" is per class (one-vs-rest). The project's primary *case-level* metric, strict exact match (eq. 54 variant, register D-13), is an addition; report both and explain why | §2.4.8, §4.4 |
| 2.5 | "Require a formal mapping from engineering concepts to predicates. At minimum represent components, operating states, measurements, abnormalities, fault classes, evidence, diagnoses, maintenance actions and explanations. Provide examples of facts, rules, variables, constants and negated or exceptional conditions. Explain which statements are universal rules and which are case-specific facts." | 7 | `ontology.pl`, `case_db.pl`, `signatures.pl`, `excludes/2`, `default_exception/3`; `data/schema.md` | Met (technical) | Concept → predicate table | §2.5 |
| 2.6 | "Demonstrate unification, SLD resolution, deductive inference, abductive hypothesis generation, consistency checking, default reasoning and conflict handling. Students must include at least two worked inference traces showing how an observation becomes a diagnosis." | 7 | `sld_hm_05.txt`, `sld_hm_07.txt`; explanations `explain_hm_*.txt`; worked examples in the handover | Met (traces exist) | Present ≥ 2 worked traces; hand-annotate unifiers (the tracer omits variable sharing and outstanding goals, AUD-11) | §2.6, Fig. inference trace |

## 6. Section 3 — Design and Development

| ID | Exact requirement | Page | Evidence | Status | Outstanding | Report |
|---|---|---|---|---|---|---|
| 3.1a | "Specify functional requirements, non-functional requirements, inputs, outputs, user roles, explanation requirements, safety constraints, diagnostic coverage and maintenance-planning constraints." | 8 | `SPEC.md` (build contract, not an FR/NFR list) | Not met | FR/NFR table, user roles (G16) | §3.1 |
| 3.1b | "The application must be implemented strictly in Prolog; do not use Python, MATLAB, Java, CLIPS, Drools or a machine-learning runtime as the diagnostic engine." | 8 | All code is SWI-Prolog. The independent audit aggregated metrics in Python outside the repository; that is not part of the engine | Met | — | §3.1, §5.1 |
| 3.2 | "Use a layered architecture similar to the following and adapt it to the implementation." (Sensor/Case Observations → Pre-processing and Diagnostic Indicators → Engineering + KRR Knowledge Base → Prolog Inference Engine (SLD / Abduction / Consistency) → Explanation Facility, Corrective Maintenance Planner → Diagnosis, Confidence, Trace and Recommendation) | 8 | Module-to-layer mapping (handover §3.1) | Met (software); figure missing | Architecture figure | §3.2 |
| 3.3 | "Document how domain knowledge is collected from scholarly literature, engineering manuals where permitted, standards, expert consultation, and the student's justified engineering assumptions. Maintain a knowledge-acquisition table linking source, proposition, predicate, rule, validation status and implementation location." | 8 | `docs/KNOWLEDGE_ACQUISITION.md` (by source type); status codes S/L/A on thresholds | Partly met | Per-proposition table with all six columns (G7); no expert consultation took place, so say so | §3.3 (Table: knowledge-source traceability) |
| 3.4 | "The implementation must include a documented predicate catalogue and source-code traceability. … Explain recursion, backtracking, unification, cuts, negation-as-failure and any meta-predicates actually used. Avoid opaque procedural code where declarative representation is expected." | 8 | `docs/PREDICATES.md` (193 predicates); every cut marked and tested (`tests/test_cuts.pl`); NAF over closed relations | Met (technical) | Write-up of these Prolog features (G18) | §3.4, App. A |
| 3.5 | "Implement and demonstrate at least three reasoning modes: deductive diagnosis, abductive diagnosis and consistency-based diagnosis. Specify conflict resolution when multiple fault rules fire. If a cut is used, justify its semantic effect and demonstrate that it does not silently suppress valid alternative diagnoses." | 8 | Three modes; ranking (safety, size, evidence; ties kept); cut tests | Met | — | §3.5 |
| 3.6 | "If evidence scores or probabilities are used, document their origin, normalization, calibration and limitations. Separate hard logical constraints from soft evidence. Include incomplete-observation cases and show how the system avoids treating missing information as proof of absence." | 8 | Origin and normalisation: dictionary 8.7, 8.18. **No calibration.** Hard/soft separation tested; Test E | Partly met | State that no calibration was done and why (G19) | §3.6 |
| 3.7 | "For each supported fault, define one or more corrective actions, prerequisites, priority/severity, safety constraints and post-maintenance verification checks. Recommendations must be traceable to the diagnosed fault and should not imply that the software replaces authorized engineering procedures." | 9 | 24 actions, prerequisites, 9 safety constraints, 4 priorities, verifications; disclaimer on every plan; ambiguous plans (Phase 1.1) | Met (technical); not engineering-reviewed | Maintenance-plan validation table | §3.7 |
| 3.8 | "Every diagnosis must be accompanied by a trace containing the relevant observations, derived indicators, fired rules, hypothesis/consistency reasoning, confidence/evidence interpretation and recommended action. Provide both a human-readable explanation and a machine-readable trace where practical." | 9 | `build_trace/2`; `results/traces/*.pl` (machine) and `explain_*.txt` (human) | Met | Explanation-quality assessment (§6.2) | §3.8, Fig. explanation workflow |

## 7. Section 4 — Dataset, Experimental Methodology and Evaluation

| ID | Exact requirement | Page | Evidence | Status | Outstanding | Report |
|---|---|---|---|---|---|---|
| 4.1 | "Construct a reproducible case dataset. Each record should contain a case identifier, operating regime, observed variables, reference values, fault label(s), evidence source, missingness/noise indicators, expected diagnosis and expected maintenance action. If synthetic cases are used, document the generation equations and perturbation ranges. Do not present synthetic values as plant measurements." | 9 | `data/schema.md`; provenance `synthetic(Seed, gen-1.0)`; meta records; generator documented (dictionary §7, 8.12–8.17) | Partly met | Reference values are computed (`reference_at/3`), not stored per record; *expected status* is not stored (G22). The label serves as the expected diagnosis. State both | §4.1, App. G |
| 4.2 | Tests A–J (normal; single; multiple; ambiguous; incomplete; noisy; conflicting; instrumentation; explanation generation; corrective-maintenance validity) | 9 | All ten measured (`results/v3/by_test.csv`) | Met | Test matrix table | §4.2 |
| 4.3 | "Define train/development/test separation if learning or calibration is performed. Otherwise use an explicit rule-base development set and a locked test set. Report the number of cases per class, class balance, operating regimes, missing data, perturbation levels and random seeds for synthetic generation." | 9 | Dev 108 / locked 300; seeds 20261204 / 91517; distribution counted (handover §7.2) | Met | Report pre-lock exposure (AUD-12) | §4.3 (Table: case distribution) |
| 4.4 | "Report confusion matrices and the metrics defined in Section 2. Include diagnostic accuracy, precision, recall, F1, coverage, false-alarm behaviour, reasoning time, explanation rate and maintenance-plan validity. Where appropriate, report per-fault and macro-averaged results rather than only an aggregate score." | 9 | `results/v3/` (all present) | Met | Confusion-matrix figure | §4.4 |
| 4.5 | "Compare at least two reasoning configurations … Vary relevant thresholds or evidence weights and analyse changes in coverage, false positives, false negatives and reasoning time." | 9 | Seven configurations; 60-point sensitivity grid (k × weights × σ) | Met | Discussion | §4.5 |
| 4.6 | "Provide a table mapping every RQ to: theoretical basis, implementation component, experiment, metric/result and conclusion. Every RQ must be answerable from evidence in the submitted work." | 10 | `docs/RESEARCH_TRACEABILITY.md` (conclusion column not written) | Partly met | Conclusion column | §4.6 |

## 8. Section 5 — Software Development, Documentation and Reproducibility

| ID | Exact requirement | Page | Evidence | Status | Outstanding | Report |
|---|---|---|---|---|---|---|
| 5.1 | "Record operating system, Prolog implementation/version, editor/IDE, package dependencies if any, project directory structure and exact execution procedure. State whether SWI-Prolog or another ISO-compatible implementation is used and justify any implementation-specific features." | 10 | `VERSION` (SWI-Prolog 10.1.5, macOS 15.1, VS Code with Claude Code); `README.md`; SPEC §1 lists the SWI libraries used | Met | Justify the SWI-specific libraries (`library(sha)`, `csv`, `yall`, `plunit`) in the report | §5.1 |
| 5.2 | "Document the actual sequence used to develop the software: requirements analysis; knowledge acquisition; ontology/predicate design; mathematical-indicator implementation; rule construction; inference-engine construction; explanation facility; maintenance planner; unit testing; integration testing; validation; and packaging. Include a traceability matrix from requirements to predicates and tests." | 10 | Git history (36ef594 → Phase 1.1); CHANGELOG; `docs/TRACEABILITY.md` (SPEC requirements → code → tests) | Partly met | Narrative of the actual sequence, including the use of an AI implementation agent and the independent audit; framework-requirement traceability (this matrix + App. H) | §5.2, App. H |
| 5.3 | "Include unit tests for individual predicates, rule tests, inference tests, explanation tests and end-to-end case tests. Report failed tests and corrective changes rather than showing only successful examples." | 10 | 307 tests + 1,210 sub-tests (Phase 1.1); `docs/TEST_LOG.md` (failures and fixes); audit counterexamples and Phase 1.1 corrections | Met | — | §5.3 |
| 5.4 | "The final package must allow another student to reproduce the reported results using the supplied source code and case dataset. Include a README, installation instructions, execution commands, expected outputs, dataset schema, test protocol and version information." | 10 | README, `data/schema.md`, `VERSION`, checksum gate, `run_all`, strict comparator | Met | — | §5.4 |
| 5.5 | "Provide a concise user guide explaining how to enter observations, run diagnosis, inspect explanations, obtain maintenance recommendations and interpret uncertainty/evidence scores. Provide at least five example queries and their expected qualitative behaviour." | 10 | `USER_GUIDE.md` (10+ queries, one per class) | Met | Describe the ambiguous-plan output (Phase 1.1) | §5.5, App. B |

## 9. Section 6 — Deliverables, tables, figures and assessment criteria

### 9.1 Required technical deliverables (§6.1, pp. 10–11)

| # | Deliverable (verbatim) | Status | Evidence / outstanding |
|---|---|---|---|
| 1 | "a seven-section research report" | Not met | Writing phase |
| 2 | "a strictly-Prolog expert-system application" | Met | `src/` |
| 3 | "a documented knowledge base" | Met | `signatures.pl`, `thresholds.pl`, dictionary, `docs/RULES.md`, `docs/PREDICATES.md` |
| 4 | "a reproducible diagnostic dataset/case library" | Met | `data/` |
| 5 | "a complete test suite" | Met | `tests/` (no branch-coverage measurement; audit App. B) |
| 6 | "explanation traces for representative cases" | Met | `results/traces/` (v1), `results/v3/traces/` |
| 7 | "a maintenance-planning rule base" | Met | `planner.pl` |
| 8 | "evaluation tables and figures" | Partly met | LaTeX tables exist; **no figures** |
| 9 | "a software README and user guide" | Met | `README.md`, `USER_GUIDE.md` |
| 10 | "EndNote-managed APA 7 references" | Partly met | 23 RIS records |

### 9.2 Required tables (§6.2, p. 11): "Include, at minimum:"

| Table (verbatim) | Available source | Status |
|---|---|---|
| literature synthesis | — | Not met (literature review) |
| fault taxonomy | Dictionary §2; `ontology.pl` | Ready |
| variable dictionary | Dictionary §3; handover §4 | Ready |
| mathematical-model table | `docs/EQUATION_AUDIT.md` | Ready |
| predicate catalogue | `docs/PREDICATES.md` | Ready |
| rule catalogue | `docs/RULES.md` | Ready |
| knowledge-source traceability | Threshold status codes only | Not met (G7) |
| dataset schema | `data/schema.md` | Ready |
| case distribution | Handover §7.2 | Ready |
| test matrix | Tests A–J; test files | Partly (to assemble) |
| confusion matrix | `results/v3/confusion_c5.csv`, `.tex` | Ready |
| performance metrics | `results/v3/headline_metrics.*`, `metrics_c5.*`, `by_test.*` | Ready |
| ablation results | `results/v3/ablation.*` | Ready |
| explanation-quality assessment | ER only (structural) | Not met (G8) |
| maintenance-plan validation | PV, action match (structural, circular) | Partly met (G9) |
| RQ traceability | `docs/RESEARCH_TRACEABILITY.md` | Partly (conclusion column) |

### 9.3 Required figures (§6.3, p. 11): "Prepare: … Use LaTeX/TikZ for conceptual diagrams where appropriate and ensure no figure is clipped."

| Figure (verbatim) | Status | Content source |
|---|---|---|
| steam-turbine functional architecture | Not met | Dictionary §1; literature |
| fault taxonomy | Not met | 13 classes, components |
| observation-to-diagnosis workflow | Not met | Handover §3.2 data flow |
| knowledge-representation model | Not met | Fault → mechanism → symptom → indicator → variable (signatures, symptoms) |
| Prolog architecture | Not met | Module-to-layer mapping |
| inference trace | Not met | `sld_hm_05.txt`; hm_05 explanation |
| explanation workflow | Not met | `build_trace/2` step order |
| experimental protocol | Not met | Dev/locked, tests A–J, C1–C7, sensitivity |
| confusion matrix or performance plot | Not met | `confusion_c5.csv`, `ablation.csv` |
| final diagnosis-to-maintenance decision chain | Not met | Planner; `lk_0200` alternative plan |

### 9.4 Assessment criteria (§6.4–6.6, p. 11)

| Criterion (verbatim list) | Page | Evidence | Weaknesses to address openly |
|---|---|---|---|
| KRR: "correctness of formal representation, logical validity, inference completeness, treatment of defaults/exceptions, abductive and consistency-based reasoning, explainability, conflict handling, expressiveness and tractability" | 11 | Tests; ablation; formal definitions (dictionary §5.7, §6.3) | FOL formalisation incomplete; abduction and consistency coincide by construction (AUD-02); SLD tracer restricted (AUD-11); no formal non-monotonic semantics |
| Engineering: "physical plausibility, dimensional consistency, correct interpretation of turbine variables, fault coverage, maintenance-action appropriateness, treatment of operating regimes and engineering limitations" | 11 | Design-point check; unit checks (`docs/EQUATION_AUDIT.md`); regimes | 26/28 thresholds assumptions; no IAPWS-IF97 check (8 kPa residual, AUD-05); interval-scale ratios; valve proxy; actions not reviewed |
| Software: "modularity, strict Prolog compliance, readability, predicate design, testing, documentation, reproducibility, error handling and traceability" | 11 | 18 modules; 307 tests; checksum gate; Phase 1.1 corrections | Malformed non-numeric input raises an exception (G40); input-schema validation limited (AUD-16) |

## 10. Section 7 — Conclusion (page 11)

| ID | Exact requirement | Status | Outstanding |
|---|---|---|---|
| 7.1 | "The completed project must demonstrate the complete chain Steam-Turbine Observations → Knowledge Representation → Logical Reasoning → Fault Diagnosis → Explanation → Corrective …" (the end of the chain is cut off in the PDF at the page edge; read as "Corrective Maintenance Planning" from the title) | Met (technical); Not met (written) | Decision-chain figure |
| 7.2 | "The final report must critically state what the expert system can diagnose, what evidence supports each conclusion, where the reasoning is uncertain, which cases remain outside the knowledge base, and what engineering or software limitations remain." | Report task | Out-of-scope cases: vibration at orders outside 1X/2X/whirl (dictionary §4.9); extraction/reheat not modelled; raw-waveform analysis not done |
| 7.3 | "The conclusion must answer all research questions without introducing unsupported claims." | Report task | Use §3 above; no industrial generalisation |

## 11. Appendices A–K (pages 11–13)

| App. | Exact requirement | Evidence | Status |
|---|---|---|---|
| A | "Provide the final predicate signatures, argument meanings, modes where relevant, examples and source-code locations. Every predicate must have a clear semantic definition." | `docs/PREDICATES.md` (193 documented; some internal helpers undocumented) | Partly met |
| B | "Provide representative queries for normal operation, each fault class, multiple faults, incomplete observations, conflicting observations, explanation requests and maintenance recommendations." | `USER_GUIDE.md` (one per class via `hm_11`–`hm_16`) | Met |
| C | "Provide every variable used in equations, rules, datasets, figures and software, including symbol, name, unit, data type, source/reference, normal range and diagnostic role where applicable. No undefined symbol is permitted in the final report." | Dictionary §3–4; handover §4 tables | Partly met (data type and source columns to assemble; sources pending literature) |
| D | "Place additional derivations here. Check dimensional consistency and define every variable immediately after first use or in Appendix C." | `docs/EQUATION_AUDIT.md` (units and checks) | Partly met |
| E | "Document components, states, observations, fault hypotheses, rules, defaults, exceptions, evidence weights, maintenance actions and explanation predicates." | `signatures.pl`, `defaults.pl`, `planner.pl`, dictionary §6, §8 | Met (to assemble) |
| F | "Provide the full locked test set or an appropriately documented reproducible case generator, expected outputs and observed outputs." | `data/cases_locked.pl` (SHA-256), `data/generator.pl`; observed outputs `results/traces/lk_*.pl` | Partly met (expected status not stored, G22) |
| G | "Document file formats, fields, units, provenance, synthetic-generation assumptions, missing values, noise models, class labels and version identifiers." | `data/schema.md`, dictionary §7, 8.12–8.17, 8.20 | Met (to assemble) |
| H | "Map each research objective and functional requirement to predicates, source files, tests and reported evidence." | This matrix; `docs/TRACEABILITY.md`; `docs/RESEARCH_TRACEABILITY.md` | Partly met (FR list missing, 3.1a) |
| I | "Provide full confusion matrices, per-fault metrics, sensitivity analyses, reasoning-time measurements, explanation evaluations and maintenance-plan validation results." | `results/v3/` | Partly met (explanation evaluation missing) |
| J | "Include the final source code or provide it as a clearly referenced electronic submission. The report should reproduce the key predicates and architecture but must not omit the complete implementation from the submission package." | `src/` and the repository | Met (package) |
| K | Final submission checklist (17 items, pp. 12–13) | §11.1 below | — |

### 11.1 Appendix K checklist (verbatim items, pp. 12–13)

| Item | Status |
|---|---|
| "Project title and executive summary appear before Section 1." | Report task |
| "Sections 1–7 are complete and logically connected." | Report task |
| "The aim explicitly targets an explainable Prolog expert system." | Met (aim text) |
| "All research questions and objectives are answered/addressed." | Report task (evidence available; see §3–§4) |
| "At least 25 meaningful equations are included; 35–45 are recommended." | ≥ 25 met (32 meaningful); 35–45 not reached under the strict convention |
| "Every declared variable and logical symbol is defined." | Report task |
| "The expert-system software is implemented strictly in Prolog." | Met |
| "Deductive, abductive and consistency-based reasoning are demonstrated." | Met |
| "Defaults/exceptions and incomplete/conflicting observations are tested." | Met |
| "Explanation traces are included." | Met (files); include in report |
| "Corrective-maintenance recommendations are traceable to diagnoses." | Met (`plan_basis` step; alternative plans) |
| "Dataset and experimental protocol are reproducible." | Met |
| "Evaluation includes per-class and aggregate metrics where applicable." | Met |
| "Software development and documentation are explicitly described." | Partly met (development narrative pending) |
| "References are managed with EndNote and formatted in APA 7th edition." | Not met |
| "Figures and flowcharts are complete, readable and not clipped." | Not met (no figures) |
| "Source code, test data, README and supplementary materials are submitted." | Met (package ready) |

## 12. Resolution of AUD-20 (original framework unavailable)

The framework is now stored at `docs/reference/` and has been checked requirement by requirement (§1–§11). **AUD-20 is resolved: the original framework is available and compliance has been verified against it.**

Differences between the repository's earlier secondary description and the original:
1. **Literature distribution by topic** (§1.9, p. 4) was not previously recorded. It is now in §2 above and in the literature brief.
2. **"At least 60% should be recent peer-reviewed literature *where the topic permits*"**: the qualifier was missing from earlier descriptions.
3. **Executive summary** (p. 2): nine required elements, 200–300 words, and "must not claim results that were not actually measured".
4. **The recommended 35–45 equations** (§2.4): the project's strict count of 32 meaningful equations is below the recommended range, though above the minimum of 25. Earlier documents did not compare the count with the recommendation.
5. **Eq. 36 Accuracy** is per class in the framework. The project's primary case-level strict exact match is a project convention that must be reported *alongside* eq. 36, not instead of it.
6. **Figures:** "Use LaTeX/TikZ for conceptual diagrams where appropriate."
7. **Section 6 of the report:** see the interpretation note in §1.
8. **§7 chain:** the final element is cut off in the PDF.

None of these differences requires a software change. All of them are report tasks.

The audit's §10 and Appendix J provisional compliance assessment was made without the framework. It is consistent with this matrix, except that this matrix adds the items listed above.
