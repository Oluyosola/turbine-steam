# Equation audit

Technical-validation phase, 2026-12-14 (Task 4). Audits every numbered equation of the framework (eqs. 1–43) and the project additions (eqs. 44–55, dictionary §5) against the implementation. Evidence is the source location and, where they exist, the unit tests. This is **software verification** (the code computes what the documentation says, with consistent units). It is **not** engineering validation of the equations or of their applicability to a real turbine.

## 1. Counts

| Count | Value | How it is counted |
|---|---|---|
| Total numbered equations | **55** | Framework 1–43, project additions 44–55 |
| Implemented in code (any form) | 43 | All except the 12 in class 8. Eq. 36 was added to the evaluation in this phase |
| Mathematically distinct formulations | **46** | 55 minus 1 exact equivalence (eq. 4 ≡ eq. 6: both state P = τω) minus 8 instances of a general form already numbered: eqs. 15, 18, 19, 20, 47, 48 are instances of the relative deviation (eq. 27), eqs. 26 and 50 of the normalised deviation (eq. 29). Under a narrower criterion that merges only exact restatements, the count is 54 |
| Engineering and computationally meaningful applications | **32** | Implemented equations that contribute to diagnosis (11), pre-processing that feeds diagnosis (7), evidence ranking (3) or evaluation (11). Each engineering application counts separately even when it shares a mathematical form (e.g. speed error eq. 18 and valve residual eq. 15 both count); a general form whose only use is through a numbered application (eq. 27) is not counted again |

Mathematical equivalence and engineering significance are different things. Eqs. 15, 18, 47 and 48 share one formula but measure four different physical discrepancies, so each counts as a meaningful application. The handover of 2026-12-14 gave 33 meaningful equations: it counted eq. 27 separately and predated eq. 36. The figure above (32) replaces it.

## 2. Classification of every equation

Classes (primary use; a secondary use is noted): **1** directly used in diagnosis · **2** pre-processing or indicator computation feeding diagnosis · **3** evidence ranking · **4** experimental evaluation · **5** synthetic data generation only · **6** display-only (computed and shown in explanations, used by no symptom or rule) · **7** implemented but unused · **8** not implemented · **9** duplicate or mathematically equivalent to another equation.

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

**Generation-only relations** (class 5) are not numbered: ṁ_s = 24λ, P_1 = 1.75 ṁ_s(1 + r_P1), ΔP_v,ref = max(1.5, 2.5 + 55(1 − λ)), x_v,ref by inverse interpolation, T_ex = T_sat(P_ex) + U(0, 2), T_l,out = T_l,in + ΔT_l, e_g = 100(N_r − 3000)/3000, Box–Muller noise, and the noise scale of dictionary 8.17. They are in `data/generator.pl` (`couple_values/7`, `noise/5`, `gauss/1`) and dictionary §4.5, §7. They should be presented as the synthetic-data model, not as diagnostic equations.

## 3. Specific checks

### 3.1 Ratios on the Celsius and gauge-pressure scales (eqs. 19, 20, 26)

e_b = (T_b − T_b,ref)/T_b,ref uses temperatures in °C. A relative deviation is only meaningful on a ratio scale, which has a true zero. On the Celsius scale the value depends on the arbitrary zero: for T_b = 110 °C, e_b = 0.294 in °C but (383.15 − 358.15)/358.15 = 0.070 in kelvin. The quantity is therefore not dimensionally invariant and has no physical interpretation as a fractional change. The same applies to e_o and P_l,dev, which use gauge pressure (bar(g)): their values would change if absolute pressure were used.

Consequences: in this implementation all three are display-only, so no diagnosis depends on them. The dictionary (§4.2) already restricts e_b to "ranking and display", but in fact no ranking uses it either. Recommendation for the report: present them as deviation indices on the stated scale, or replace them in the text with the differences T_b − T_b,ref (K) and P_o − P_o,ref (bar), which are scale-independent. A difference-based form is what the bands effectively use.

Differences (eqs. 22, 46, 49) and the residuals on absolute pressure or on ratio-scale quantities (eqs. 15, 18, 47, 48) have no such problem.

### 3.2 Steam-property interpolation

`steam_props.pl` holds typed values from standard IAPWS-IF97 steam tables (saturation at 5–50 kPa, T_sat at 4–8 MPa, superheated steam at 5, 6 and 7 MPa from 300 to 600 °C). It interpolates linearly, bilinearly in the superheated region. Outside the tables a lookup fails and the dependent symptoms become `unknown`.

What has been checked:
1. **Transcription and interpolation at the design point.** The unit tests compare interpolated values with values calculated by hand from the same table entries (`tests/test_indicators.pl`: `sat_table_point`, `superheated_design_inlet`, `superheated_bilinear`, `design_point:*`). This checks the code, not the table values.
2. **Internal hold-out check** (new, `experiments/interpolation_check.pl` → `results/v2/analysis/interpolation_holdout.csv`, 74 comparisons). Each interior table point is predicted from its two neighbours. Largest relative errors: superheated h along temperature 0.26–0.58 % (at 350 °C, near the saturation curve; ≤ 0.1 % at 450–500 °C, the operating range); superheated h along pressure ≤ 0.1 %; s ≤ 0.62 %; low-pressure saturation T_sat, h_f and s_f up to 2.1 % (8 kPa predicted from 5 and 10 kPa: 0.9 K in T_sat), h_fg and s_fg ≤ 0.5 %. These errors are measured at **twice** the table spacing. For a smooth function, linear-interpolation error grows roughly with the square of the spacing, so errors at the actual spacing should be smaller, though that factor has not been measured.

What has **not** been done: an independent validation against IAPWS-IF97 reference software or the IAPWS verification tables. The tabulated values themselves were typed from standard tables and have not been cross-checked against an authoritative source in this project. That would require either the IAPWS-IF97 release's computer-program verification values or an IF97 implementation, and remains open (gap analysis).

Practical effect: the design-point quantities are table points or interpolated within the operating range (0.1 % level). The power residual's normal band is ±4 % and its alarm ±8 %, so interpolation errors of this size cannot by themselves raise a power-residual symptom at the operating points. Exhaust pressures between table points (e.g. 12 kPa) carry a larger interpolation error in h_f (up to about 1–2 % of a small term).

### 3.3 Steam-valve flow proxy (eq. 13)

See the eq. 13 row: valid only as a normalised characteristic around the reference curve. Compressible-flow sizing (IEC 60534-2-1) and choking are outside the model. This is a modelling assumption that needs engineering validation, not a software defect.

### 3.4 Measured versus derived quantities

| Quantity | Status in the system | Comment |
|---|---|---|
| η_t | Observed input (kind `c`: computed upstream) | Eq. 3 is not used to compute it; eq. 49 compares it with the clean value |
| f_v, σ_N | Observed inputs (kind `c`) | From spectrum analysis and speed statistics outside the system |
| V_rms, a_rms | Observed inputs (kind `m`) | Eqs. 16–17 are pre-processing outside the system |
| ΔP_v | Measured input | Eq. 12 is not computed |
| P_sh | Measured input | Compared with η_m Ẇ_t (eq. 47) |
| ω, τ, Π_s, h_in, s_in, h_ex,s, Δh, Ẇ_t, λ, φ_v, Q_v, r_Q, e_N, ΔT_sh, ΔT_l, Δη_t, r_P1, r_Pw, δ_V | Derived indicators (`indicator/3`) | Computed only when every input is observed |

## 4. Vibration RMS and acceleration RMS (resolved)

**Discrepancy:** dictionary §5.3 (v0.4) stated that eqs. 16–17 are computed by the generator from synthetic samples. The generator draws V_rms and a_rms directly (`data/generator.pl` `primary/3` for `m_fr_sync` and `m_fb_damage`, `supp/2`, operating-point values in `operating_point/3`).

**Decision (approved):** correct the documentation, not the implementation. Reasons:
1. In a plant, V_rms and a_rms come from the vibration-monitoring system as pre-processed values, exactly like f_v and σ_N. The expert system reasons on them, not on waveforms.
2. Sampling v_i and recomputing the RMS would add no diagnostic information: only the RMS enters any symptom.
3. Changing the generator's draws would change the random-number sequence and therefore the reproducibility of the locked set.

**Change made:** dictionary v0.4.1 §5.3 rows 16–17 now read "report-only: computed by the vibration-monitoring pre-processing outside the expert system". Eqs. 16–17 are class 8.

## 5. Summary of findings

| Finding | Severity | Action |
|---|---|---|
| Eqs. 16–17 documentation claimed an implementation that does not exist | Documentation error | Corrected (dictionary v0.4.1) |
| Eqs. 19, 20, 26 are ratios on interval scales | Interpretation limit | Display-only; report must not present them as physical fractions. Recommend differences in the text |
| Eq. 13 liquid-sizing proxy; choked flow at part load not represented | Modelling assumption | Stated; needs engineering validation |
| Steam tables: internal interpolation error ≤ 0.1 % in the operating range at double spacing; no independent IAPWS-IF97 validation | Verification partial | Validation against IAPWS verification values remains open |
| Eq. 28 and the eq. 51 helper implemented but unused | Minor | Documented; no change |
| Equation counts in earlier documents (≈ 40 computed; 33 meaningful) | Counting inconsistency | Replaced by 55 / 46 / 32 |
| No unit conversion error found | — | All conversions checked against the code and tests |
