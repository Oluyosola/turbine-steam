# Literature research brief

**For:** the literature-research and report-writing phase. This brief identifies the scholarly evidence the report needs, what is already verified, what is missing, and where to look.
**Prepared:** 2026-12-15, at the implementation freeze.
**Controlling requirement:** framework §1.9 (p. 4); quoted in §1.
**Rule:** no reference, DOI, engineering limit or validation outcome may be invented. Search terms and venues below are *where to look*, not citations. Every source must be found, read and verified before it is cited.

## 1. Requirement (framework §1.9, p. 4, and §1.5, p. 3)

- "Target 70–90 unique scholarly sources."
- "Recommended distribution: Introduction 8–12; steam-turbine engineering 10–15; KRR and logic 10–15; fault diagnosis 15–20; Prolog/expert systems 8–12; maintenance planning 8–12; evaluation/explainable AI 8–12."
- "At least 60% should be recent peer-reviewed literature where the topic permits."
- "Manage references with EndNote and format the final reference list in APA 7th edition."
- Research-gap table, columns: "prior approach, engineering system, reasoning method, representation, uncertainty treatment, explanation capability, maintenance planning, limitation, and gap addressed by this project. Do not invent gaps; derive them from the reviewed literature."
- §3.3 (p. 8): a "knowledge-acquisition table linking source, proposition, predicate, rule, validation status and implementation location".

**Current state:** 23 verified references (`docs/literature/shortlist.ris`, `shortlist.md`; DOIs or links checked 2026-12-04). They are mostly classic papers and standards. **47–67 further sources are needed.** Most of them must be recent, peer-reviewed work to reach the 60 % share.

**Planning targets by framework area.**

| Framework area | Target | Verified now (shortlist #) | Still needed |
|---|---|---|---|
| Introduction (context, problem, gap) | 8–12 | 17 (partly) | ~8–11 |
| Steam-turbine engineering | 10–15 | 1, 2, 3, 4, 5, 6, 7, 8, 19, 23 (10, mostly standards) | 5–10 peer-reviewed engineering sources |
| KRR and logic | 10–15 | 9, 10, 11, 12, 13, 14 (6) | 4–9 |
| Fault diagnosis | 15–20 | 17, 18, 20, 21, 22 (5) | 10–15 |
| Prolog / expert systems | 8–12 | 15, 16 (2) | 6–10 |
| Maintenance planning | 8–12 | 0 | 8–12 |
| Evaluation / explainable AI | 8–12 | 0 | 8–12 |

## 2. Research areas

For each area: the claims that need support, the verified references already held, the missing evidence, search terms, appropriate source types, and the relevant RQs and report sections. The shortlist numbers (#) refer to `docs/literature/shortlist.md`.

### 2.1 Industrial steam-turbine operation and thermodynamics

- **Claims to support:**
  - Steam turbines in combined-cycle, cogeneration, process-steam, refinery, petrochemical and power applications (§1.1).
  - The turbine train as a coupled thermodynamic, fluid, mechanical and control system.
  - Stage expansion and enthalpy drop (eqs. 2–7).
  - Isentropic efficiency (eq. 3).
  - First-stage pressure proportional to flow (eq. 48, Stodola).
  - Throttle governing and valve characteristics (eqs. 13–15).
  - Superheat margin (eq. 46).
  - Operating regimes: start-up, part load, full load, shutdown, trip test (§2.1).
- **Verified:** #5 IAPWS-IF97 (Wagner et al. 2000); #7 Cooke 1985 (Stodola ellipse); #19 IEC 60534-2-1 (valve sizing; scope limit of eq. 13).
- **Missing:**
  - Peer-reviewed or textbook treatment of turbine architecture and operation.
  - Recent reviews of steam turbines in industrial plants.
  - Sources for part-load behaviour and throttle governing.
  - Compressible valve flow and choking (to state the eq. 13 limitation).
- **Search terms:** "industrial steam turbine" operation review; "steam turbine" "off-design" performance; Stodola ellipse law validation; throttle governing steam turbine control valve characteristic; "steam turbine" thermodynamic model diagnosis.
- **Sources:** engineering textbooks on steam turbines and power plants; *Applied Thermal Engineering*; *Energy*; *Energy Conversion and Management*; ASME *Journal of Engineering for Gas Turbines and Power*; IAPWS releases.
- **RQs and sections:** RQ2; §1.1, §2.1, §2.4.1–2.4.2.

### 2.2 Steam-turbine failure mechanisms

- **Claims to support:**
  - The 12 abnormal classes and their mechanisms (§2.2): valve sticking or response; bearing thermal damage and wear; lubrication pressure, cooling and flow faults; gland and seal water ingress; governor hunting and offset; rotor unbalance and misalignment (1X/2X); condenser vacuum loss; deposits and erosion (efficiency drop, stage-pressure shift); steam-condition upsets; water induction (casing ΔT, drains); instrumentation faults; overspeed and trip failure.
  - The supporting and exclusion links (§3.3 table below).
  - Oil whirl at 0.42–0.48X.
- **Verified:** #3 ASME TDP-1 (water induction); #6 Beebe 2003 (deposits and performance); #8 Muszynska 1986 (whirl and whip; DOI to verify); #4 ASTM D4378 (oil condition).
- **Missing:**
  - Recent failure-statistics and root-cause studies for steam turbines.
  - Bearing and lubrication failure literature (babbitt temperature limits).
  - Governor and control fault literature.
  - Condenser air in-leakage effects.
  - Solid-particle erosion and deposit mechanisms.
  - Rotor-dynamics fault signatures (1X unbalance, 2X misalignment).
  - The F_T / F_D separation.
- **Search terms:** steam turbine failure analysis root cause; journal bearing babbitt temperature limit failure; oil whirl whip journal bearing; steam turbine water induction damage; steam turbine deposits silica efficiency; solid particle erosion steam turbine nozzle; misalignment 2X vibration signature rotor; condenser air in-leakage backpressure effect.
- **Sources:** *Engineering Failure Analysis*; *Tribology International*; *Wear*; *Mechanical Systems and Signal Processing*; *Journal of Sound and Vibration*; EPRI reports (often grey literature: label them as such); Texas A&M Turbomachinery and Pump Symposia proceedings.
- **RQs and sections:** RQ2, RQ5; §2.2, §3.3.

### 2.3 Condition monitoring and fault diagnosis

- **Claims to support:**
  - Diagnosis as inference from incomplete, noisy and conflicting observations (§1.2).
  - The limits of data-driven classification and of threshold alarms (§1.4).
  - Residual-based and analytical-redundancy fault detection (eqs. 47, 50).
  - Sensor-fault detection (frozen, impossible, disagreement).
  - Vibration monitoring practice (V_rms zones).
- **Verified:** #17 Venkatasubramanian et al. 2003 (Part I; also read Parts II and III); #18 Isermann 2006; #1 ISO 20816-3; #20 Kirk & Guo 2003; #21 Song et al. 2009; #22 Aronson et al. (year to confirm).
- **Missing:**
  - Recent reviews (≥ 2020) of turbine and rotating-machinery diagnosis.
  - Hybrid knowledge-based and data-driven diagnosis.
  - Sensor validation and fault-tolerant monitoring.
  - Comparisons of symbolic and machine-learning diagnosis for turbomachinery.
- **Search terms:** steam turbine fault diagnosis review; rotating machinery fault diagnosis review 2020; knowledge-based fault diagnosis turbomachinery; sensor validation analytical redundancy power plant; hybrid model-based data-driven fault diagnosis.
- **Sources:** *Mechanical Systems and Signal Processing*; *Reliability Engineering & System Safety*; *Annual Reviews in Control*; *Control Engineering Practice*; *IEEE Transactions on Industrial Electronics*; *Computers & Chemical Engineering*.
- **RQs and sections:** RQ1, RQ4; §1.2, §1.4, §1.5.

### 2.4 Engineering thresholds and operating limits

- **Claims to support:** each of the 28 limit rows (§3.1). The reference machine's design values (24 MW, 3000 rpm, 60 bar / 480 °C, 8 kPa).
- **Verified:** #1 (V_rms), #2 and #23 (trip speed), #3 (water induction, partly), #4 (oil water content, partly).
- **Missing:** sources for 26 of 28 rows. See §3.1.
- **Search terms:** see the §3.1 table.
- **Sources:** standards (ISO, API, IEC, ASME, ASTM); OEM manuals (often not citable: state where used "with permission"); peer-reviewed operational studies.
- **RQs and sections:** RQ2; §2.4, §3.3, App. C.

### 2.5 Knowledge-based expert systems

- **Claims to support:**
  - Rule-based expert systems and explanation facilities (§1.3, §3.8).
  - Knowledge acquisition and validation (§3.3).
  - Certainty factors versus probability (eqs. 30–33).
  - Expert systems in power and process plants.
- **Verified:** #15 Buchanan & Shortliffe 1984 (MYCIN); #20–#22 (turbine expert systems).
- **Missing:**
  - Expert-system textbooks and surveys.
  - Recent expert-system applications in energy and maintenance.
  - Knowledge acquisition and verification-and-validation of knowledge bases.
- **Search terms:** expert system review industrial application; knowledge base verification validation; knowledge acquisition engineering diagnosis; expert system power plant diagnosis.
- **Sources:** *Expert Systems with Applications*; *Knowledge-Based Systems*; *Engineering Applications of Artificial Intelligence*; *AI Magazine*.
- **RQs and sections:** RQ9, RQ11; §1.3, §3.3, §3.8.

### 2.6 First-order logic and Horn clauses

- **Claims to support:** FOL representation of the domain (objective 6); Horn clauses as the rule language; universal rules versus case facts (§2.5); the limits of Horn rules for multi-fault conclusions (RQ3).
- **Verified:** #14 Clark 1978 (negation as failure).
- **Missing:** logic and KR textbooks (KR&R, logic programming foundations); Horn-clause expressiveness and tractability.
- **Search terms:** knowledge representation and reasoning textbook; Horn clause logic programming semantics; expressiveness tractability knowledge representation.
- **Sources:** KR textbooks; *Artificial Intelligence*; *Journal of Logic Programming* / *Theory and Practice of Logic Programming*.
- **RQs and sections:** RQ2, RQ3, RQ11; §1.3, §2.5.

### 2.7 Prolog and SLD resolution

- **Claims to support:**
  - SLD resolution and unification (§2.6).
  - Backtracking, cuts (green and red), negation as failure, meta-interpreters (§3.4).
  - ISO Prolog versus SWI-Prolog-specific features (§5.1).
  - The restricted tracer (AUD-11).
- **Verified:** #16 Sterling & Shapiro 1994; #14 Clark 1978.
- **Missing:** Prolog textbooks (e.g. Bratko; Clocksin & Mellish; to verify); the SWI-Prolog system paper; logic-programming semantics.
- **Search terms:** SWI-Prolog system description; Prolog programming artificial intelligence textbook; SLD resolution completeness; meta-interpreter Prolog explanation.
- **Sources:** *Theory and Practice of Logic Programming*; textbooks; the SWI-Prolog reference manual (documentation, not peer-reviewed).
- **RQs and sections:** RQ3, RQ12; §2.6, §3.4, §5.1.

### 2.8 Abductive reasoning

- **Claims to support:**
  - KB ∪ H ⊨ Obs with explicit minimality (§2.4.7).
  - Parsimonious covering and its bias toward small sets: the 13 Test C failures (RQ5).
  - Alternatives: cost-based or weighted abduction, probabilistic abduction.
- **Verified:** #11 Peng & Reggia 1990; #13 Poole 1988.
- **Missing:**
  - Abductive logic programming surveys.
  - Recent abductive diagnosis papers.
  - Literature on the limits of minimal-cardinality and subset-minimal criteria.
- **Search terms:** abductive logic programming survey; parsimonious covering theory diagnosis; abductive diagnosis minimality criteria; weighted abduction cost.
- **Sources:** *Artificial Intelligence*; *Journal of Logic and Computation*; *Theory and Practice of Logic Programming*; KR and IJCAI proceedings.
- **RQs and sections:** RQ5; §2.4.7, §3.5, §4.5.

### 2.9 Consistency-based and model-based diagnosis

- **Claims to support:**
  - Diagnosis restoring consistency (eq. 35).
  - Conflicts and minimal hitting sets.
  - Weak versus strong fault models.
  - **The relation between abductive and consistency-based diagnosis.** This is needed to discuss the observed equivalence of candidate sets (AUD-02).
- **Verified:** #9 Reiter 1987 (with the 1989 HS-tree correction by Greiner, Smith and Wilkerson; to locate); #10 de Kleer & Williams 1987.
- **Missing:**
  - The classic comparison paper between abductive and consistency-based diagnosis (Console & Torasso's spectrum of logical definitions is a candidate; verify it).
  - Fault models in model-based diagnosis.
  - Recent model-based diagnosis applications in energy systems.
- **Search terms:** "abductive" "consistency-based" diagnosis spectrum; model-based diagnosis fault models strong weak; minimal hitting set diagnosis algorithm; model-based diagnosis power plant.
- **Sources:** *Artificial Intelligence*; *Computational Intelligence*; DX workshop proceedings.
- **RQs and sections:** RQ6; §2.4.7, §3.5.

### 2.10 Non-monotonic reasoning, defaults and exceptions

- **Claims to support:**
  - Default rules with exceptions (§2.6, RQ7).
  - Negation as failure versus classical negation (open versus closed world; audit App. C).
  - Defeasible reasoning in safety-critical settings: the safety rule never lowers severe evidence.
- **Verified:** #12 Reiter 1980; #13 Poole 1988; #14 Clark 1978.
- **Missing:** answer-set / stable-model semantics (to state what the project does *not* claim); defeasible logic; defaults in engineering diagnosis.
- **Search terms:** default logic survey; stable model semantics logic programs; defeasible reasoning engineering; closed world assumption diagnosis.
- **Sources:** *Artificial Intelligence*; *Journal of Logic Programming*; KR proceedings.
- **RQs and sections:** RQ7; §1.3, §2.6.

### 2.11 Evidence weighting and uncertainty

- **Claims to support:**
  - Heuristic evidence scores versus probabilities (§2.4.5–2.4.6).
  - Why no calibrated probabilities are claimed (§3.6).
  - Certainty-factor critiques.
  - Bayesian diagnosis as the alternative not taken (eqs. 32–33).
- **Verified:** #15 (MYCIN certainty factors).
- **Missing:** the Heckerman critique of certainty factors (to verify); Bayesian networks for fault diagnosis; Dempster–Shafer evidence in diagnosis; calibration literature.
- **Search terms:** certainty factors probabilistic interpretation; Bayesian network fault diagnosis power plant; Dempster-Shafer fault diagnosis; probability calibration classifiers.
- **Sources:** *International Journal of Approximate Reasoning*; *Artificial Intelligence*; *Reliability Engineering & System Safety*.
- **RQs and sections:** RQ8; §2.4.5–2.4.6, §3.6.

### 2.12 Explainable artificial intelligence

- **Claims to support:** auditable explanations (RQ9); explanation versus trace; structural completeness versus explanation quality (§3.8, objective 20); evaluating explanations.
- **Verified:** #15 (MYCIN explanation facility).
- **Missing:**
  - XAI surveys.
  - Explanation-evaluation frameworks (needed to design or justify the absent explanation-quality assessment).
  - XAI in industrial maintenance and prognostics.
- **Search terms:** explainable artificial intelligence survey; evaluating explanations XAI metrics human; explainable AI predictive maintenance; symbolic explanation rule-based systems.
- **Sources:** *Artificial Intelligence*; *Information Fusion*; *ACM Computing Surveys*; *IEEE Access* (check peer review and quality); *Reliability Engineering & System Safety*.
- **RQs and sections:** RQ9; §3.8, §4.4, §6.4.

### 2.13 Corrective maintenance planning

- **Claims to support:**
  - Corrective versus preventive versus predictive maintenance.
  - Prioritisation by severity.
  - Permits and lock-out / tag-out as prerequisites.
  - Post-maintenance verification.
  - Decision support versus authorised procedures (§3.7).
  - Planning under diagnostic ambiguity (Phase 1.1 alternative plans).
- **Verified:** none.
- **Missing:**
  - Maintenance-management textbooks.
  - Maintenance decision-support literature.
  - LOTO and permit-to-work standards (e.g. OSHA 29 CFR 1910.147; to verify).
  - Turbine maintenance practice.
- **Search terms:** maintenance decision support system review; corrective maintenance prioritization criticality; permit to work lockout tagout standard; steam turbine maintenance practice inspection; maintenance under diagnostic uncertainty.
- **Sources:** *Reliability Engineering & System Safety*; *Journal of Quality in Maintenance Engineering* (#6 is from it); *International Journal of Production Research*; regulatory standards.
- **RQs and sections:** RQ10; §3.7, §4.4.

### 2.14 Synthetic experimental validation

- **Claims to support:**
  - Use of synthetic cases when plant data are unavailable (§4.1).
  - The limits of internal validation when the generator and the model share assumptions (AUD-01).
  - Locked test sets and leakage (AUD-12).
  - Noise as a perturbation model (AUD-14).
- **Verified:** none.
- **Missing:** benchmark and simulation-based validation of diagnosis systems; data-leakage and evaluation-protocol literature; reproducible-research practice.
- **Search terms:** synthetic data validation fault diagnosis limitations; simulation-based benchmark fault detection; data leakage evaluation machine learning; reproducible computational research.
- **Sources:** *Reliability Engineering & System Safety*; *Annual Reviews in Control*; methodological journals (e.g. *PLOS Computational Biology* on reproducibility).
- **RQs and sections:** RQ1, RQ4, RQ12; §4.1, §4.3, §5.4.

### 2.15 Multi-label and multi-fault evaluation

- **Claims to support:**
  - Exact match (subset accuracy), Hamming loss, macro and micro F1 (eqs. 36–39, 52–54).
  - Why strict exact match is primary and union credit secondary.
  - Per-class accuracy dominated by true negatives.
  - Multi-fault diagnosis evaluation.
- **Verified:** none.
- **Missing:** multi-label learning metrics reviews (Tsoumakas et al.; Zhang & Zhou; to verify); multiple-fault diagnosis evaluation; class-imbalance effects on accuracy.
- **Search terms:** multi-label classification evaluation metrics review; subset accuracy Hamming loss; multiple simultaneous fault diagnosis evaluation; accuracy class imbalance misleading.
- **Sources:** *IEEE Transactions on Knowledge and Data Engineering*; *Pattern Recognition*; *Data Mining and Knowledge Discovery*.
- **RQs and sections:** RQ1, RQ5; §2.4.8, §4.4.

## 3. Evidence-acquisition tables

### 3.1 The 28 engineering threshold rows (`src/thresholds.pl`)

Status S means the project marks the row as standard-derived; A means engineering assumption. The audit notes that "the source labels alone do not verify the exact values" and that ISO 20816-3's scope alone cannot fix thresholds for this machine (audit App. E). For every row, record the source, its operating scope and the validation status in the knowledge-acquisition table (§3.3). If no source is found, keep the row as an **assumption** and say so.

| Row | Key, direction, regimes | Normal / warn / severe | Status | Existing evidence | Search terms | Source type |
|---|---|---|---|---|---|---|
| T1 | `v_rms` high all | 2.3 / 4.5 / 7.1 | S | #1 ISO 20816-3 (standard; confirm group/support class for a ~24 MW unit) | ISO 20816-3 zone boundaries rigid support group 1 | Standard |
| T2 | `n_r` high except([trip_test]) | 3015 / 3150 / 3300 | S | #2 API 612, #23 ISO 10437 (trip >= 110 %); warn 105 % unsourced | steam turbine overspeed trip setting percent rated speed API 612 | Standard |
| T3 | `n_r` high only([trip_test]) | 3333 / 3333 / 3333 | A | #2 API 612, #23 ISO 10437 (trip >= 110 %); warn 105 % unsourced | steam turbine overspeed trip setting percent rated speed API 612 | Standard |
| T4 | `p_in` high all | 63 / 65 / 66 | A | none verified | steam turbine inlet pressure deviation alarm limits OEM operating envelope | OEM manual / handbook |
| T5 | `p_in` low all | 57 / 55 / 50 | A | none verified | steam turbine inlet pressure deviation alarm limits OEM operating envelope | OEM manual / handbook |
| T6 | `t_in` high all | 490 / 495 / 505 | A | none verified | main steam temperature deviation limits steam turbine alarm | OEM manual / handbook / paper |
| T7 | `t_in` low all | 470 / 465 / 450 | A | none verified | main steam temperature deviation limits steam turbine alarm | OEM manual / handbook / paper |
| T8 | `p_gl` high all | 30 / 40 / 60 | A | none verified | gland steam header pressure normal range steam turbine seal system | OEM manual / handbook |
| T9 | `p_gl` low all | 10 / 5 / 2 | A | none verified | gland steam header pressure normal range steam turbine seal system | OEM manual / handbook |
| T10 | `t_b` high all | 95 / 105 / 115 | A | none verified | babbitt tilting pad journal bearing metal temperature alarm trip limit | Paper (tribology), API 670/API 612 practice, OEM |
| T11 | `p_o` low all | 1.3 / 1.0 / 0.7 | A | none verified | turbine lube oil header pressure low alarm trip API 614 | Standard (API 614) / OEM |
| T12 | `t_l_in` high all | 50 / 52 / 60 | A | none verified | lube oil supply temperature limits steam turbine bearing | Standard (API 614) / OEM |
| T13 | `oil_temp_rise` high all | 20 / 25 / 30 | A | none verified | bearing oil temperature rise drain minus supply typical | Paper / handbook |
| T14 | `p_ex` high all | 10 / 15 / 25 | A | none verified | condenser backpressure alarm limit steam turbine exhaust pressure | Paper / OEM / HEI standards |
| T15 | `t_ex` high all | 46 / 55 / 70 | A | none verified | exhaust hood temperature limit steam turbine | OEM / handbook |
| T16 | `superheat` low all | 180 / 150 / 100 | A | none verified | minimum superheat margin steam turbine inlet water induction | Paper / ASME TDP-1 (#3) |
| T17 | `dt_case` high all | 25 / 30 / 45 | A | #3 ASME TDP-1 (water induction; check for casing differential criteria) | casing top bottom temperature differential water induction alarm | Standard / paper |
| T18 | `valve_flow_residual` abs_high all | 0.05 / 0.1 / 0.2 | A | none verified | control valve position flow mismatch fault detection residual threshold | Paper (FDI) |
| T19 | `speed_error` abs_high all | 0.005 / 0.01 / 0.02 | A | none verified | governor speed regulation steady-state error tolerance | Standard (IEC 60045-1 / NEMA SM-23, to verify) / paper |
| T20 | `sigma_n` high all | 3 / 5 / 15 | A | none verified | governor hunting speed oscillation detection | Paper |
| T21 | `efficiency_drop` high all | 0.01 / 0.02 / 0.04 | A | #6 Beebe 2003 (performance monitoring) | steam turbine efficiency degradation deposits percent | Paper |
| T22 | `stage_pressure_residual` high all | 0.02 / 0.05 / 0.1 | A | #6 Beebe 2003, #7 Cooke 1985 | first stage pressure flow ratio deposit monitoring | Paper |
| T23 | `stage_pressure_residual` low all | -0.02 / -0.05 / -0.1 | A | #6 Beebe 2003, #7 Cooke 1985 | first stage pressure flow ratio deposit monitoring | Paper |
| T24 | `power_residual` abs_high all | 0.04 / 0.08 / 0.15 | A | #18 Isermann 2006 (residual concept only) | analytical redundancy power residual threshold sensor fault | Paper (FDI) |
| T25 | `vib_disagreement` high all | 0.15 / 0.3 / 0.5 | A | #18 Isermann 2006 (concept only) | redundant sensor disagreement threshold vibration probe | Paper (FDI) |
| T26 | `w_oil` high all | 100 / 100 / 200 | A | #4 ASTM D4378 (oil monitoring practice) | turbine oil water content ppm limit in-service | Standard |
| T27 | `z_ax` abs_high all | 0.25 / 0.25 / 0.4 | A | none verified | thrust position axial displacement alarm trip steam turbine | API 670 / OEM |
| T28 | `a_rms` high all | 10 / 10 / 20 | A | none verified | bearing high frequency acceleration rms alarm rolling fluid film | Paper / ISO 13373 series (to verify) |

Units: V_rms in mm/s; N_r in rpm; P_in in bar(a); T_in in °C; P_gl in kPa(g); T_b in °C; P_o in bar(g); T_l,in in °C; oil temperature rise in K; P_ex in kPa(a); T_ex in °C; superheat in K; ΔT_case in K; residuals and efficiency drop dimensionless; σ_N in rpm; w_oil in ppm; z_ax in mm; a_rms in m/s².

### 3.2 Steam-property tables (`src/steam_props.pl`)

| Item | Current state | Evidence needed |
|---|---|---|
| Saturation table 5–50 kPa (T_sat, h_f, h_fg, s_f, s_fg) | Typed from standard IAPWS-IF97 tables; internal hold-out check only (`results/v2/analysis/interpolation_holdout.csv`, ≤ 0.1 % in h in the operating range) | Compare every row with the IAPWS-IF97 verification tables or an independent implementation. **Check the 8 kPa row:** the internal check h_fg − T_K·s_fg = 0.734 kJ/kg, against < 0.074 for other rows (audit §6) |
| T_sat at 4–8 MPa | Typed values | Same comparison |
| Superheated steam at 5, 6, 7 MPa, 300–600 °C (h, s) | Typed values; bilinear interpolation | Same comparison; state the interpolation error |
| Reference | #5 Wagner et al. (2000), IAPWS-IF97 | Also cite the current IAPWS IF97 revised release (iapws.org) |

Do not change the tables without verified authoritative evidence. Any change would be a post-freeze change requiring a new revision.

### 3.3 Fault signatures: the 24 mechanism groups, supporting links and exclusions (`src/signatures.pl`)

For every row, find literature that a fault of that class produces the listed primary symptom(s). Also find support for each supporting link (a weaker or secondary manifestation) and each exclusion (evidence against the fault on its own).

**Priority:** the supporting links that make one fault explain another's primary symptom. They drive the 13 multi-fault failures (AUD-03): F_V ↔ governor symptoms; F_E ↔ valve symptoms; F_D ↔ steam-condition and rotor symptoms; F_L ↔ bearing symptoms.

| Mechanism (rule) | Fault | Primary symptoms (all present) | Supporting symptoms (fault level) | Exclusions (fault level) |
|---|---|---|---|---|
| `m_fv_response` | `fv_valve` | valve_flow_residual_high | speed_hunting, speed_offset, efficiency_drop | stage_pressure_residual_high |
| `m_fb_thermal` | `fb_bearing` | bearing_temp_high | oil_temp_rise_high, subsync_whirl, vibration_high_1x_2x, axial_shift | oil_pressure_low, oil_temp_high |
| `m_fb_damage` | `fb_bearing` | hf_accel_high | oil_temp_rise_high, subsync_whirl, vibration_high_1x_2x, axial_shift | oil_pressure_low, oil_temp_high |
| `m_fl_pressure` | `fl_lubrication` | oil_pressure_low | bearing_temp_high, subsync_whirl, hf_accel_high, water_in_oil_high, gland_pressure_abnormal | — |
| `m_fl_cooling` | `fl_lubrication` | oil_temp_high | bearing_temp_high, subsync_whirl, hf_accel_high, water_in_oil_high, gland_pressure_abnormal | — |
| `m_fl_flow` | `fl_lubrication` | oil_temp_rise_high | bearing_temp_high, subsync_whirl, hf_accel_high, water_in_oil_high, gland_pressure_abnormal | — |
| `m_fs_water` | `fs_seal` | water_in_oil_high | vibration_high_1x_2x, efficiency_drop | — |
| `m_fs_gland` | `fs_seal` | gland_pressure_abnormal | vibration_high_1x_2x, efficiency_drop | — |
| `m_fg_hunting` | `fg_governor` | speed_hunting | overspeed, trip_not_effective | valve_flow_residual_high |
| `m_fg_offset` | `fg_governor` | speed_offset | overspeed, trip_not_effective | valve_flow_residual_high |
| `m_fr_sync` | `fr_rotor` | vibration_high_1x_2x | bearing_temp_high, hf_accel_high, axial_shift, casing_dt_high, drain_alarm | — |
| `m_fc_vacuum` | `fc_condenser` | exhaust_pressure_high | exhaust_temp_high, efficiency_drop | — |
| `m_fe_deposit` | `fe_fouling` | efficiency_drop + stage_pressure_residual_high | valve_flow_residual_high, axial_shift | — |
| `m_fe_erosion` | `fe_fouling` | efficiency_drop + stage_pressure_residual_low | valve_flow_residual_high, axial_shift | — |
| `m_ft_superheat` | `ft_steam_condition` | low_superheat | efficiency_drop | casing_dt_high, drain_alarm |
| `m_ft_inlet` | `ft_steam_condition` | inlet_out_of_range | efficiency_drop | casing_dt_high, drain_alarm |
| `m_fd_casing` | `fd_water_induction` | casing_dt_high | vibration_high_1x_2x, axial_shift, low_superheat, inlet_out_of_range | — |
| `m_fd_drain` | `fd_water_induction` | drain_alarm | vibration_high_1x_2x, axial_shift, low_superheat, inlet_out_of_range | — |
| `m_fi_disagree` | `fi_instrument` | sensor_disagreement |  | — |
| `m_fi_power` | `fi_instrument` | power_residual_high |  | — |
| `m_fi_range` | `fi_instrument` | impossible_value |  | — |
| `m_fi_frozen` | `fi_instrument` | frozen |  | — |
| `m_fo_speed` | `fo_overspeed` | overspeed | speed_hunting, speed_offset | — |
| `m_fo_trip` | `fo_overspeed` | trip_not_effective | speed_hunting, speed_offset | — |

Search terms by fault class:
- **F_V:** control valve stem sticking actuator fault detection.
- **F_B:** babbitt bearing overheating wear acceleration.
- **F_L:** lube oil pressure loss cooler fouling bearing temperature.
- **F_S:** gland seal steam leakage water in oil.
- **F_G:** governor instability hunting speed offset.
- **F_R:** unbalance misalignment 1X 2X vibration.
- **F_C:** condenser vacuum loss exhaust temperature.
- **F_E:** deposits erosion efficiency first-stage pressure.
- **F_T:** inlet steam condition deviation superheat.
- **F_D:** water induction casing temperature differential drains.
- **F_I:** sensor fault analytical redundancy.
- **F_O:** overspeed trip valve failure.

### 3.4 Maintenance recommendations (24 actions, `src/planner.pl`)

| Fault | Inspect / confirm action | Correct action | Evidence needed |
|---|---|---|---|
| F_V | `a_fv_stroke_test`: stroke-test the valve; compare position feedback with command; check strainer ΔP | `a_fv_repair`: free or repair stem and actuator, clean strainer, recalibrate positioner | Valve diagnostic and maintenance practice; actuator testing |
| F_B | `a_fb_confirm`: confirm T_b with the second thermocouple; trend vibration and acceleration | `a_fb_replace`: inspect the bearing at shutdown; replace pads or re-babbitt | Bearing inspection and repair practice; babbitt failure modes |
| F_L | `a_fl_check`: check header pressure, filter ΔP, cooler water flow; start the standby pump or change over the filter or cooler | `a_fl_correct`: repair pump or relief valve, clean cooler or filter, take an oil sample | Lube-system standards (API 614, to verify); ASTM D4378 (#4) |
| F_S | `a_fs_check`: check gland-steam regulator and exhauster; test oil for water | `a_fs_correct`: adjust or repair the regulator; purify oil; renew seals at outage | Gland-seal maintenance; oil purification |
| F_G | `a_fg_check`: verify speed pick-ups and controller settings against trends | `a_fg_retune`: retune the controller or replace the faulty pick-up or module | Governor tuning and testing practice |
| F_R | `a_fr_analyse`: spectrum and phase readings; review alignment and balance records | `a_fr_correct`: balance or realign; inspect for rub, bow or crack | Balancing and alignment standards and practice |
| F_C | `a_fc_check`: check air ejectors or vacuum pumps and cooling-water flow; air in-leakage test | `a_fc_correct`: repair the leak, restore cooling water or clean tubes; reduce load meanwhile | Condenser performance and leak-detection practice (HEI, to verify) |
| F_E | `a_fe_test`: performance test; steam purity (silica, sodium) | `a_fe_clean`: on-line wash, or blade cleaning or repair at outage | #6 Beebe 2003; steam chemistry guidance (e.g. IAPWS technical guidance documents, to verify) |
| F_T | `a_ft_boiler`: notify boiler control; check superheater and attemperator | `a_ft_restrict`: restrict or hold load until steam conditions are back in band | Boiler and turbine coordination practice |
| F_D | `a_fd_drains`: open casing and line drains; check drain pots and attemperator spray | `a_fd_hold`: trip or hold while casing ΔT stays high; no restart until drains are clear | #3 ASME TDP-1 |
| F_I | `a_fi_validate`: cross-check the sensor against redundant and analytical values; mark it untrusted | `a_fi_replace`: recalibrate or replace the sensor | Instrument maintenance; sensor validation (#18) |
| F_O | `a_fo_trip`: trip the unit or close stop valves manually; confirm speed falling (correct, p1) | `a_fo_test`: inspect trip valve and overspeed protection; repeat the trip test before return to service | #2 API 612, #23 ISO 10437; overspeed protection testing practice |

Prerequisites (permit to work, LOTO, unit tripped, operations approval, hot-work prohibition, instrument isolation) need a permit-to-work / LOTO source. **No action has been reviewed by a turbine engineer.** The report must say so unless such a review is obtained (AUD-04).

## 4. Process recommendations

1. Search Scopus, Web of Science, IEEE Xplore, ScienceDirect and Google Scholar. Record each search string, date and counts so the review method can be described.
2. Import into EndNote (the existing `shortlist.ris` first). Tag each record by framework area (§1) and by claim (§2, §3).
3. Prefer peer-reviewed sources from roughly the last five years where the topic permits. Keep classic foundations (Reiter, de Kleer, Peng & Reggia, Clark, Poole) as the non-recent share.
4. Build the research-gap table (§1.5) only from the reviewed sources.
5. Build the knowledge-acquisition table (§3.3 of the framework) from §3.1–3.4 here. Rows without a source keep the status "assumption".
6. Verify every DOI before citing it. Two shortlist items lack confirmed DOIs: #8 Muszynska 1986 and #20 Kirk & Guo 2003.
