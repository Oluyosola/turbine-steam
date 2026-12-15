# Engineering Dictionary — Steam-Turbine Fault Diagnosis Expert System

Version 0.4.3 (2026-12-15). v0.4.3 adds 8.22–8.26 (Phase 1.1 audit corrections). Earlier: version 0.4.2 (2026-12-14). v0.4 added §8, the build decisions; v0.4.1 corrected the status of eqs. 16–17 (§5.3) and added the equation-audit reference (§5.11); v0.4.2 records the approved noise-model deviation (8.17), corrects 8.12 to match the generator and adds 8.20–8.21. Source for report Appendix C (variables and thresholds) and Appendix D (equations).

**Changes from 0.2** (second pre-build review): band edges are defined (a limit value belongs to the less severe band, so N_r severe becomes "> 1.10 N_ref"); flags are now three-valued (`true`, `false` or missing = unknown); per-regime reference values (§4.5); the valve characteristic table for eq. 13 (§4.6); the core variable set for κ (§4.7); a symptom applicability table, so speed, valve, efficiency and power-residual symptoms are evaluated only in synchronised steady regimes (§4.8); exact definitions for the composite, vibration-order and flag-based symptoms (§4.9); the d2 critical-speed band and the d3 vacuum flag (§4.10); a coupled-variable rule for the generator (§7).

**Changes from 0.1** (from the pre-build review): (1) exclusions are now judged across the whole fault set, so multi-fault pairs such as F_B + F_L are possible; (2) primary evidence is organised as alternative *mechanism groups*; (3) new `borderline` status for the band between normal and warn; (4) the overspeed trip test uses regime-specific thresholds rather than an exception; (5) thresholds added for P_in, T_in and P_gl, plus physical ranges and reference values, and the superheat limits are revised; (7) the checksum is computed in Prolog; (8) a note added on the valve-flow proxy in eq. 13.
Status codes on every threshold: **S** = taken from a standard, **L** = to be backed by a literature source during the literature review, **A** = engineering assumption, stated as such in the report. No **A** value may be presented as a plant measurement.

---

## 1. Reference machine (all synthetic cases are generated around this)

| Item | Value | Status |
|---|---|---|
| Type | Single-casing, condensing, industrial steam turbine driving a 50 Hz generator | A |
| Rated shaft power | ≈ 24 MW (internal power ≈ 25 MW) | A (derived, §4.1) |
| Rated speed N_ref | 3000 rpm (direct drive, 50 Hz) | A |
| Inlet steam | 60 bar(a), 480 °C | A |
| Exhaust | 8 kPa(a) condenser, saturated ≈ 41.5 °C | A |
| Steam mass flow (rated) | 24 kg/s | A |
| Isentropic efficiency (new and clean) | 0.84 | A |
| Mechanical efficiency η_m | 0.97 | A |
| Bearings | Babbitt-lined tilting-pad journal bearings + thrust bearing, forced-feed oil | A |
| Vibration class | ISO 20816-3, Group 1 (> 300 kW), rigid support | S |
| Operating regimes | `startup`, `part_load` (40–80 %), `full_load` (80–105 %), `shutdown`, `trip_test`; load-fraction ranges and nominal values in §4.5 | A |
| Governing | Throttle governing: one control-valve group upstream of a nozzle box; nozzle-box pressure taken as proportional to flow | A |

All the variables below share one notation in the equations, the Prolog code (`var/…` atom), the dataset and the report.

---

## 2. Fault taxonomy (13 classes)

| Id | Prolog atom | Class | Typical physical mechanisms | Primary discriminating evidence |
|---|---|---|---|---|
| F_V | `fv_valve` | Valve / governing-valve fault | Stem sticking, seat erosion, strainer blockage, actuator failure | Valve does not follow its command: flow residual r_Q large while the command x_v is normal |
| F_B | `fb_bearing` | Bearing fault | Babbitt wear or fatigue, pad damage, wiping | High bearing temperature T_b and/or high-frequency acceleration a_rms **with normal lube supply** |
| F_L | `fl_lubrication` | Lubrication fault | Low oil pressure, cooler fouling, pump/filter fault, oil degradation | Low P_l, high T_l,in, high ΔT_l, sub-synchronous whirl |
| F_S | `fs_seal` | Seal / gland fault | Gland seal wear, gland steam pressure fault, labyrinth rub | Water in oil w_oil high, gland header pressure P_gl abnormal |
| F_G | `fg_governor` | Governor / control fault | Controller tuning, speed-pickup or logic faults causing hunting or offset | Speed error e_N oscillating or offset **while the valve follows its command** |
| F_R | `fr_rotor` | Rotor / shaft fault | Unbalance, misalignment, bow, crack, rub | High V_rms with dominant 1X or 2X frequency, normal T_b |
| F_C | `fc_condenser` | Condenser / exhaust-side abnormality | Air in-leakage, cooling-water loss, fouled tubes | High exhaust pressure P_ex and exhaust temperature T_ex |
| F_E | `fe_fouling` | Erosion / deposition / fouling | Salt/silica deposits, solid-particle erosion | Efficiency drop Δη_t with a shift in stage-pressure ratio r_P1 |
| F_T | `ft_steam_condition` | Thermal / steam-condition abnormality | Boiler-side upset: low P_in, low T_in or low superheat | P_in, T_in or superheat margin ΔT_sh out of range, **with no casing ΔT evidence** |
| F_D | `fd_water_induction` | Drainage / water-induction abnormality | Drain blockage, attemperator leak, water carry-over | Top–bottom casing ΔT_case high plus low superheat and/or a drain-level alarm |
| F_I | `fi_instrument` | Instrumentation fault | Failed, drifting or frozen sensor | Physically impossible value, redundant-sensor disagreement, analytical residual |
| F_O | `fo_overspeed` | Overspeed / trip-protection abnormality | Overspeed excursion, trip valve fails to close | N_r > 1.05 N_ref, or a trip command with the valve still open |
| F_N | `fn_normal` | Normal operation | — | All evaluated indicators are normal **and** observation coverage is at least the minimum required |

**Design decisions to justify in the report**

1. F_N is a conclusion that needs positive evidence. When too few observations exist, the system answers `insufficient_evidence` rather than F_N. This is how it avoids treating missing information as proof of absence.
2. F_T and F_D are separated by casing-temperature and drain evidence. Low superheat alone gives F_T, with F_D kept as an abductive alternative.
3. F_V and F_G are separated by whether the valve follows its command, i.e. by the gap between command and response.
4. F_I is reasoned about first. Any symptom that depends only on a suspected sensor is discounted, and the discount is shown in the trace.

---

## 3. Variable dictionary

M = measured, C = calculated indicator, R = reference value, F = flag or discrete observation, I = inferred state.

| Symbol | Prolog atom | Name | Unit | Kind | Normal range (full load) | Diagnostic role |
|---|---|---|---|---|---|---|
| P_in | `p_in` | Inlet (throttle) steam pressure | bar(a) | M | 57–63 | F_T |
| T_in | `t_in` | Inlet steam temperature | °C | M | 470–490 | F_T, F_D |
| P_1 | `p_1` | First-stage (wheel-chamber) pressure | bar(a) | M | load-dependent (r_P1) | F_E, F_V |
| P_ex | `p_ex` | Exhaust (condenser) pressure | kPa(a) | M | 6–10 | F_C |
| T_ex | `t_ex` | Exhaust temperature | °C | M | 36–46 | F_C |
| ṁ_s | `m_s` | Steam mass flow | kg/s | M | 19–25 | most |
| N_r | `n_r` | Rotational speed | rpm | M | 2985–3015 | F_O, F_G |
| ω | — | Angular speed | rad/s | C (eq 5) | ≈ 314.2 | power |
| P_sh | `p_sh` | Measured shaft power | MW | M | load-dependent | F_I (residual) |
| P_o | `p_o` | Lube-oil header pressure (= P_l at header) | bar(g) | M | 1.3–1.7 | F_L |
| T_b | `t_b` | Bearing metal temperature (hottest pad) | °C | M | 70–95 | F_B, F_L |
| T_l,in | `t_l_in` | Oil supply temperature | °C | M | 40–50 | F_L |
| T_l,out | `t_l_out` | Oil drain temperature | °C | M | 55–70 | F_L |
| ΔP_v | `dp_v` | Control-valve pressure drop | bar | M | load-dependent | F_V |
| x_v | `x_v` | Valve command / opening | % | M | 0–100 | F_V, F_G |
| e_g | `e_g` | Governor speed-error signal | % | M | ±0.5 | F_G |
| σ_N | `sigma_n` | Standard deviation of speed over a window | rpm | C | < 5 | F_G (hunting) |
| V_rms | `v_rms` | Bearing-housing vibration velocity (RMS, 10–1000 Hz) | mm/s | M | < 2.3 (zone A) | F_R, F_B |
| V_rms,2 | `v_rms_2` | Redundant vibration probe | mm/s | M | ≈ V_rms | F_I |
| a_rms | `a_rms` | High-frequency acceleration (RMS) | m/s² | M | < 10 | F_B |
| f_v | `f_v` | Dominant vibration frequency, as an order of running speed | × (order) | C | 1X, low amplitude | F_R (1X/2X), F_L (0.42–0.48X) |
| η_t | `eta_t` | Isentropic efficiency (from the performance module) | – | C | 0.82–0.86 | F_E |
| ΔT_case | `dt_case` | Top–bottom casing temperature difference | K | M | < 25 | F_D |
| z_ax | `z_ax` | Rotor axial (thrust) position | mm | M | ±0.25 | F_R, F_E, F_D |
| w_oil | `w_oil` | Water content of lube oil | ppm | M | < 100 | F_S |
| P_gl | `p_gl` | Gland-steam header pressure | kPa(g) | M | 10–30 | F_S |
| trip_cmd | `trip_cmd` | Trip command active | bool | F | false | F_O |
| drain_alarm | `drain_alarm` | Drain-pot high-level alarm | bool | F | false | F_D |
| vacuum_established | `vacuum_established` | Condenser vacuum established (startup permissive) | bool | F | true | d3 |
| frozen_vars | `frozen_vars` | List of variables whose signal variance = 0 over the window (`[]` = none frozen) | list | F | `[]` | F_I |
| regime | `regime` | Operating regime (always stated by `case/3`, never inferred) | atom | F | — | defaults, §4.8 |

**Flags are three-valued.** Every flag is stored as `flag(Case, Name, Value)` with `Value` ∈ {`true`, `false`} (or a list for `frozen_vars`). A flag with no fact is **unknown**, never false. This matters for refutation: `drain_alarm` can be `absent` only when `flag(C, drain_alarm, false)` is recorded.

**Kind of η_t, f_v and σ_N.** These are calculated by upstream pre-processing (performance module, spectrum analyser, speed-window statistics) and enter the case as `obs/3` facts. Inside the expert system they are treated as measured inputs.

Calculated indicators (Prolog `indicator/3`): Π_s, Ẇ_t, Δh_t, ω, τ, ΔT_sh, r_Q, e_N, e_b, e_o, K_v, ΔT_l, P_l,dev, Δη_t, r_P1, r_Pw, d_x, z_x, e_i(F_k), E(F_k), C(F_k).

---

## 4. Thresholds and reference values (`thresholds.pl`)

Each row becomes `threshold(Var, Level, Comparator, Value, Status, SourceKey).`

### 4.0 Status bands (applied to every symptom)

Each symptom has a direction (`high`, `low` or `two_sided`) and four bands. The bands for one variable must not overlap, and between them they must cover the whole real line. `test_symptoms.pl` checks this for every row.

| Band | Condition (shown for direction `high`) | Symptom status |
|---|---|---|
| normal | x ≤ upper edge of the normal range (§3) | `absent` |
| borderline | normal upper edge < x ≤ warn | `borderline` |
| warn | warn < x ≤ severe | `present(warn)` |
| severe | x > severe | `present(severe)` |
| any input missing, or input from a suspect sensor | — | `unknown` |

**Edge convention (all rows).** A limit value belongs to the *less* severe band: the comparison that enters a more severe band is always strict (`gt` for `high`, `lt` for `low`). For direction `low` the table mirrors: absent iff x ≥ lower normal edge; borderline iff warn ≤ x < lower normal edge; warn iff severe ≤ x < warn; severe iff x < severe. A `two_sided` symptom takes the worse of its high-side and low-side status. `test_symptoms.pl` tests every limit at x = limit − δ, limit and limit + δ, with δ = 1e-6 × max(1, |limit|).

Normal edges for the calculated indicators, which have no row in §3: ΔT_sh ≥ 180 K; |r_Q| ≤ 0.05; |e_N| ≤ 0.005; σ_N ≤ 3 rpm; ΔT_l ≤ 20 K; Δη_t ≤ 0.01; |r_P1| ≤ 0.02; |r_Pw| ≤ 0.04; δ_V ≤ 0.15 (all **A**). A borderline band may be empty: for z_ax and w_oil the normal edge equals the warn level. For V_rms the borderline band is 2.3–4.5 mm/s, which matches ISO 20816-3 zone B, so the borderline band lines up with the standard's zones.

Meaning in the reasoning: `borderline` neither confirms nor refutes a fault. It never fires a rule and never refutes a candidate. It adds a small amount of evidence through eq. 51 (d_x is below the alarm level, so e_i < 1), and it appears in the explanation as a "watch" item. When the system concludes F_N, it lists the borderline symptoms as items to monitor.

### 4.1 Thresholds

| Variable | Alarm (level `warn`) | Trip / severe (level `severe`) | Status and basis |
|---|---|---|---|
| V_rms | > 4.5 mm/s (B/C boundary) | > 7.1 mm/s (C/D boundary) | **S**: ISO 20816-3, Group 1, rigid |
| V_rms trip ceiling (**documentation only, no `threshold/6` row**) | — | ≤ 1.25 × zone-C upper limit ≈ 8.9 mm/s | **S**: ISO 20816-3 trip guidance; quoted in the report to justify the 7.1 mm/s severe level |
| N_r (all regimes except `trip_test`) | > 1.05 N_ref (3150 rpm) | > 1.10 N_ref (3300 rpm) | **S**: trip ≥ 110 % of maximum continuous speed (ISO 10437 / API 612). Implemented as a strict comparison under the §4.0 edge convention; the 1 rpm difference is below speed-sensor resolution, and the report says so |
| N_r in regime `trip_test` | — (speed up to the trip setpoint is expected) | > 1.01 N_trip (3333 rpm): trip late or failed | Trip setpoint N_trip = 1.10 N_ref (**A**, at the **S** lower bound). Regime-specific threshold, see §4.4 |
| P_in (two-sided) | < 55 or > 65 bar(a) | < 50 or > 66 bar(a) | **A**, **L** |
| T_in (two-sided) | < 465 or > 495 °C | < 450 or > 505 °C | **A**, **L** |
| P_gl (two-sided) | < 5 or > 40 kPa(g) | < 2 or > 60 kPa(g) | **A** |
| r_P1 low side (erosion) | < −0.05 | < −0.10 | **A**, **L** |
| T_b | > 105 °C | > 115 °C | **A**; back with **L** (babbitt bearing literature or OEM practice) |
| P_o | < 1.0 bar(g) | < 0.7 bar(g) | **A**, **L** |
| T_l,in | > 52 °C | > 60 °C | **A**, **L** |
| ΔT_l | > 25 K | > 30 K | **A** |
| P_ex | > 15 kPa(a) | > 25 kPa(a) | **A**, **L** |
| T_ex | > 55 °C | > 70 °C | **A** |
| ΔT_sh (superheat margin; T_sat(60 bar) ≈ 275.6 °C, rated ΔT_sh ≈ 204 K) | < 150 K (T_in < ≈ 426 °C at 60 bar) | < 100 K | **A**, **L**. Revised from 0.1, where 80 K only triggered below ≈ 355 °C |
| ΔT_case | > 30 K | > 45 K | **A**, **L** (water-induction guidance) |
| \|r_Q\| (valve flow residual) | > 0.10 | > 0.20 | **A** |
| \|e_N\| steady state | > 0.01 | > 0.02 | **A** |
| σ_N (hunting) | > 5 rpm | > 15 rpm | **A** |
| Δη_t (drop from clean baseline) | > 0.02 | > 0.04 | **A**, **L** (fouling and erosion studies) |
| r_P1 (first-stage pressure residual at equal flow) | > +0.05 | > +0.10 | **A**, **L** |
| \|r_Pw\| (power residual, analytical redundancy) | > 0.08 | > 0.15 | **A** |
| \|V_rms − V_rms,2\| / V_rms | > 0.30 | > 0.50 | **A** |
| w_oil | > 100 ppm | > 200 ppm | **A**, **L** (turbine-oil condition-monitoring guidance) |
| z_ax | > 0.25 mm | > 0.40 mm | **A** |
| a_rms | > 10 m/s² | > 20 m/s² | **A** |
| Minimum observation coverage needed to conclude F_N | ≥ 0.80 of the core variable set | — | **A** (design parameter, varied in the sensitivity study) |

Regime-dependent references apply to ṁ_s, P_1, P_sh, ΔP_v and x_v. They are functions of the load fraction λ (eq. 44), given in §4.5.

### 4.2 Fixed reference values (eqs. 18–21, 26, 27, 29)

| Reference | Value | Status |
|---|---|---|
| N_ref | 3000 rpm | A |
| T_b,ref | 85 °C (middle of the normal band) | A |
| P_o,ref = P_l,ref | 1.5 bar(g) | A |
| T_l,in,ref | 45 °C | A |
| ΔT_l,ref | 15 K | A |
| V_ref | 2.3 mm/s (zone A/B boundary, so K_v > 1 means the reading is outside zone A) | S |
| η_t,clean | 0.84 | A |
| (P_1/ṁ_s)_clean | 1.75 bar·s/kg (= 42 bar(a) / 24 kg/s at the design point; the same in every regime, because P_1 is taken as proportional to flow, §4.5) | A, L (Stodola cone law / wheel-chamber pressure ∝ flow) |
| P_sh, rated | 24.28 MW (= 0.97 × 24 × 1042.8 kJ/kg, §5.10) | A (derived) |
| ε (eqs. 29, 31) | 1e-9 | — |

Note for the report: e_b (eq. 19) is a relative deviation on the Celsius scale. It is used only for ranking and display, never compared with other relative deviations as if both were absolute ratios. The report states this so it is not read as a thermodynamic ratio.

### 4.3 Physical ranges (`physical_range(Var, Lo, Hi)`, used for `impossible_value`)

A value outside these bounds cannot be a real process value, so the sensor is suspect (F_I).

| Var | Lo | Hi | Var | Lo | Hi |
|---|---|---|---|---|---|
| p_in (bar a) | 0 | 120 | t_l_out (°C) | 0 | 150 |
| t_in (°C) | 0 | 600 | dp_v (bar) | 0 | 70 |
| p_1 (bar a) | 0 | 80 | x_v (%) | 0 | 100 |
| p_ex (kPa a) | 1 | 110 | e_g (%) | −100 | 100 |
| t_ex (°C) | 0 | 150 | v_rms, v_rms_2 (mm/s) | 0 | 50 |
| m_s (kg/s) | 0 | 40 | a_rms (m/s²) | 0 | 500 |
| n_r (rpm) | 0 | 4000 | f_v (order) | 0 | 20 |
| p_sh (MW) | −1 | 35 | eta_t (–) | 0.30 | 0.95 |
| p_o (bar g) | 0 | 5 | dt_case (K) | −20 | 150 |
| t_b (°C) | 0 | 200 | z_ax (mm) | −3 | 3 |
| t_l_in (°C) | 0 | 120 | w_oil (ppm) | 0 | 20000 |
| p_gl (kPa g) | −50 | 200 | | | |

Cross-variable plausibility check, also part of `impossible_value`: T_l,out ≥ T_l,in − 2 K (an oil drain colder than the oil supply cannot happen).

### 4.4 Overspeed trip test (replaces default d4 from 0.1)

The safety rule stays absolute: an exception may never suppress a `severe` symptom. The trip test is handled instead by a **regime-specific threshold row**, as in §4.1. In regime `trip_test`, speed up to 1.01 N_trip is the expected behaviour of the test, so it is not an exception to an alarm. The result is recorded as `trip_test(pass)` when `flag(C, trip_cmd, true)`, x_v ≤ 2 % and N_r ≤ 1.01 N_trip; otherwise `trip_test(fail)`. A speed above 1.01 N_trip, or `trip_not_effective` in any regime, is `present(severe)` and is diagnosed as F_O. A regime is never inferred: `trip_test` applies only when `case/3` states it explicitly.

### 4.5 Regime references (`reference/3`, eq. 44)

λ = ṁ_s / 24 kg/s. Every reference below is a function of λ, so `reference(Var, Regime, Value)` is computed from the case's λ, not stored per regime. The regime only fixes the λ range used by the generator and the speed.

| Regime | λ range (generator) | λ nominal | N_r (generator) |
|---|---|---|---|
| `full_load` | 0.80–1.05 | 1.00 | 3000 ± 10 rpm |
| `part_load` | 0.40–0.80 | 0.60 | 3000 ± 10 rpm |
| `startup` | 0.03–0.15 | 0.08 | 300–3000 rpm (ramping, unsynchronised) |
| `shutdown` | 0.03–0.15 | 0.08 | 300–3000 rpm (coasting down) |
| `trip_test` | 0.03–0.08 | 0.05 | 3240–3330 rpm at the snapshot (pass cases) |

| Reference | Formula | Status |
|---|---|---|
| ṁ_s,ref | 24 λ kg/s | A |
| P_1,ref | 1.75 ṁ_s bar(a) (= 42 bar(a) at λ = 1) | A, L |
| P_sh,ref | 24.28 λ MW (constant η_t at part load; the report notes that real part-load efficiency is lower) | A |
| ΔP_v,ref | max(1.5, 2.5 + 55 (1 − λ)) bar. Throttle governing: nozzle-box pressure ∝ flow, so the valve drop grows as load falls | A, L |
| x_v,ref | the opening at which the valve characteristic (§4.6) gives zero flow residual: solve C_v,rel(x_v/100) = λ / √(ΔP_v,ref / 2.5) by linear inverse interpolation | A (derived) |

Check values for `test_indicators.pl` (computed in SWI-Prolog from the formulas above):

| λ | ΔP_v,ref (bar) | C_v,rel needed | x_v,ref (%) | P_1,ref (bar a) | P_sh,ref (MW) |
|---|---|---|---|---|---|
| 1.05 | 1.50 | 1.3555 | 95.8 | 44.10 | 25.49 |
| 1.00 | 2.50 | 1.0000 | 80.0 | 42.00 | 24.28 |
| 0.80 | 13.50 | 0.3443 | 36.8 | 33.60 | 19.42 |
| 0.60 | 24.50 | 0.1917 | 22.9 | 25.20 | 14.57 |
| 0.40 | 35.50 | 0.1061 | 13.3 | 16.80 | 9.71 |
| 0.08 | 53.10 | 0.0174 | 2.2 | 3.36 | 1.94 |

### 4.6 Valve characteristic (eq. 13, `valve_cv/2`)

Normalised to C_v,rel = 1 at the design opening (x_v = 80 %, ΔP_v = 2.5 bar, λ = 1). Linear interpolation between rows; flow is zero at zero opening.

| φ_v = x_v/100 | 0.0 | 0.2 | 0.4 | 0.6 | 0.8 | 1.0 |
|---|---|---|---|---|---|---|
| C_v,rel | 0.00 | 0.16 | 0.38 | 0.66 | 1.00 | 1.45 |

Status **A** (a modified equal-percentage shape). Eq. 13 and eq. 15 then become:
- Q_v = C_v,rel(φ_v) · √(ΔP_v / 2.5) (dimensionless, = 1 at the design point)
- Q_ref = λ = ṁ_s / 24 (the measured flow, normalised)
- r_Q = (Q_v − Q_ref) / Q_ref: the flow the valve position and drop predict, compared with the flow actually measured.

At large ΔP_v the real valve is choked and the √ law overstates flow. This is part of the declared proxy limitation (§5.2, eq. 13). It does not bias r_Q in normal cases, because x_v,ref is derived from the same characteristic.

### 4.7 Core variables (`core_variable/1`, eq. 55)

The 23 core variables are: `p_in`, `t_in`, `p_1`, `p_ex`, `t_ex`, `m_s`, `n_r`, `p_sh`, `p_o`, `t_b`, `t_l_in`, `t_l_out`, `dp_v`, `x_v`, `sigma_n`, `v_rms`, `a_rms`, `f_v`, `eta_t`, `dt_case`, `z_ax`, `w_oil`, `p_gl`.

Not core: `v_rms_2` and `e_g` (redundant channels used only for F_I), and all flags. κ counts observed core variables that are not from a suspect sensor. With 23 core variables and `coverage_min` = 0.80, the gate refuses F_N when 5 or more core variables are missing or suspect.

### 4.8 Symptom applicability (`applicable(Symptom, Regime)`)

Some indicators only mean something when the unit is synchronised and steady. In other regimes the symptom is **not evaluated**: `symptom/3` gives no solution for it, and the trace records `step(symptom, not_evaluated(Name, regime(R)))`. This is a test on the stated regime, which is always known, so it is not negation over missing data. A symptom that is not evaluated neither fires a rule nor refutes a fault. κ is unaffected, because κ counts variables, not symptoms.

| Symptom | Evaluated only in | Extra condition | Reason |
|---|---|---|---|
| `speed_offset` | `part_load`, `full_load` | N_r ≤ 1.05 N_ref | During ramps and trip tests the speed is meant to differ from 3000 rpm. Above 1.05 N_ref, the deviation is the `overspeed` symptom, so F_G does not fire alongside every F_O |
| `speed_hunting` | `part_load`, `full_load` | — | σ_N is large during any ramp |
| `power_residual_high` | `part_load`, `full_load` | — | Unsynchronised, the shaft power goes into acceleration and windage, so eq. 47 does not hold |
| `valve_flow_residual_high` | `part_load`, `full_load` | — | Below about 5 % opening the characteristic is too flat to judge |
| `efficiency_drop`, `stage_pressure_residual_high`, `stage_pressure_residual_low` | `part_load`, `full_load` | — | η_t and P_1/ṁ_s references are defined for steady flow only |
| `exhaust_pressure_high` | all | in `startup`, d3 applies | — |
| `overspeed` | all | regime-specific row in `trip_test` (§4.4) | — |
| everything else | all | — | — |

### 4.9 Exact definitions of composite, vibration-order and flag-based symptoms

**Composite (OR) symptoms** — `inlet_out_of_range` (p_in, t_in): status = `present(L)` with L the worse level if any input is present; otherwise `unknown` if any input is unknown; otherwise `borderline` if any input is borderline; otherwise `absent`.

**Vibration order windows** (all **A**): 1X = f_v ∈ [0.90, 1.10]; 2X = f_v ∈ [1.90, 2.10]; sub-synchronous whirl = f_v ∈ [0.42, 0.48].
- `vibration_high_1x_2x`: if f_v is in the 1X or 2X window, its status is the V_rms band status. It is `absent` if V_rms is absent, or if f_v is observed and outside both windows. Otherwise (V_rms missing, or V_rms not absent and f_v missing) it is `unknown`.
- `subsync_whirl`: the same rule with the whirl window.
- A high V_rms at any other order fires neither symptom. The generator never produces this, and the report lists it as outside the knowledge base.

**Flag-based symptoms**

| Symptom | `present` | `absent` | `unknown` |
|---|---|---|---|
| `drain_alarm` | `flag(C, drain_alarm, true)` → `present(warn)` | `flag(C, drain_alarm, false)` | no flag fact |
| `frozen` | `flag(C, frozen_vars, L)` with L ≠ [] → `present(warn)`; each listed variable becomes a suspect sensor (§4.4 of SPEC) | `flag(C, frozen_vars, [])` | no flag fact |
| `trip_not_effective` | `trip_cmd` true and x_v > 2 % → `present(severe)` | `trip_cmd` false, or `trip_cmd` true and x_v ≤ 2 % | `trip_cmd` missing, or `trip_cmd` true and x_v missing |

`impossible_value`, `sensor_disagreement` and `power_residual_high` follow §4.0 and §4.3. `impossible_value` is `absent` only when every core variable that is present lies inside its physical range and the T_l,out ≥ T_l,in − 2 K check passes.

### 4.10 Parameters of the defaults

| Default | Parameter | Value | Status |
|---|---|---|---|
| d2 | First lateral critical-speed band (rigid support, passed through during startup and shutdown) | 1700–2100 rpm | A |
| d3 | Vacuum permissive | `flag(C, vacuum_established, false)` in `startup`; if the flag is missing, the exception does **not** apply (unknown never triggers an exception) | A |

---

## 5. Equations (numbering follows the brief; 44+ are project additions)

Each equation names the predicate that implements it. Equations marked *report-only* are used for interpretation and are not computed.

### 5.1 Thermodynamics
| # | Equation | Predicate |
|---|---|---|
| 1 | Π_s = P_in / P_ex (P_ex converted to bar) | `indicator(C, pressure_ratio, V)` |
| 2 | Ẇ_t = ṁ_s (h_in − h_ex,a) | `indicator(C, internal_power, V)` |
| 3 | η_t = (h_in − h_ex,a) / (h_in − h_ex,s) | used inversely: h_ex,a = h_in − η_t (h_in − h_ex,s) |
| 4, 6 | P_sh = τ ω | `indicator(C, torque, V)` (τ = P_sh / ω) |
| 5 | ω = 2π N_r / 60 | `indicator(C, omega, V)` |
| 7 | Δh_t = h_in − h_ex | `indicator(C, enthalpy_drop, V)` |
| 8 | Q̇ = ṁ c_p (T_out − T_in) | general form, applied to oil in eq. 23 (report) |

### 5.2 Flow and fluid
| # | Equation | Predicate |
|---|---|---|
| 9 | ṁ = ρ A v | report-only (explains flow residual) |
| 10 | Re = ρ v D_h / μ | report-only (oil-film regime) |
| 11 | Ma = v / a | report-only (nozzle choking) |
| 12 | ΔP_v = P_u − P_d | measured `dp_v` |
| 13 | Q_v = C_v √(ΔP_v / SG) | `expected_valve_flow/3` (C_v curve as a function of x_v, table). **Proxy:** this is the form used to size valves for liquids. It is used here only as a normalised characteristic, Q_v/Q_ref = (C_v(φ_v)/C_v,ref)·√(ΔP_v/ΔP_v,ref), with SG held constant, so the units cancel in r_Q (eq. 15). The report says so explicitly and notes that compressible-flow valve sizing (IEC 60534-2-1) is outside the scope of this project |
| 14 | φ_v = x_v / 100 | `indicator(C, valve_fraction, V)` |
| 15 | r_Q = (Q_v − Q_ref) / Q_ref | `indicator(C, valve_flow_residual, V)` |

### 5.3 Rotor, bearing and vibration
| # | Equation | Predicate |
|---|---|---|
| 16 | V_rms = √(1/n Σ v_i²) | report-only: computed by the vibration-monitoring pre-processing outside the expert system; V_rms enters as an observed input (`obs/3`). The generator draws V_rms directly; it does not sample v_i (corrected in v0.4.1, see `docs/EQUATION_AUDIT.md`) |
| 17 | a_rms = √(1/n Σ a_i²) | as eq. 16, for a_rms |
| 18 | e_N = (N_r − N_ref) / N_ref | `indicator(C, speed_error, V)` |
| 19 | e_b = (T_b − T_b,ref) / T_b,ref | `indicator(C, bearing_temp_dev, V)` |
| 20 | e_o = (P_o − P_o,ref) / P_o,ref | `indicator(C, oil_pressure_dev, V)` |
| 21 | K_v = V_rms / V_ref | `indicator(C, vibration_ratio, V)` |

### 5.4 Lubrication and thermal
| # | Equation | Predicate |
|---|---|---|
| 22 | ΔT_l = T_l,out − T_l,in | `indicator(C, oil_temp_rise, V)` |
| 23 | Q̇_l = ṁ_l c_p,l ΔT_l | report and plausibility check |
| 24 | η_HX = (T_l,in − T_cool,out) / (T_l,in − T_cool,in) | report-only (cooler fouling explanation) |
| 25 | R_th = (T_b − T_amb) / Q̇_b | report-only |
| 26 | P_l,dev = \|P_l − P_l,ref\| / P_l,ref | `indicator(C, oil_pressure_abs_dev, V)` |

### 5.5 Normalisation and evidence
| # | Equation | Predicate |
|---|---|---|
| 27 | r_x = (x − x_ref) / x_ref | `rel_dev/3` |
| 28 | z_x = (x − μ_x) / σ_x | `zscore/4` (μ and σ from the development-set normal cases) |
| 29 | d_x = \|x − x_ref\| / max(\|x_ref\|, ε) | `abs_dev/3` |
| 30 | E(F_k) = Σ w_i e_i(F_k) | `evidence/3` |
| 31 | C(F_k) = E(F_k) / (Σ_j E(F_j) + ε) | `confidence/3`. A **heuristic ranking score, not a probability** |

### 5.6 Bayesian and logical diagnosis
| # | Equation | Use |
|---|---|---|
| 32 | P(F_k \| O) = P(O \| F_k) P(F_k) / P(O) | report-only: explains why no probabilities are claimed (no calibrated priors) |
| 33 | chain rule for P(O_1…O_m \| F_k) | report-only: shows the independence assumption that the evidence score avoids |
| 34 | KB ∪ H ⊨ Obs⁺ | `abduce/3` |
| 35 | KB ∪ Obs ∪ Diag ⊭ ⊥ | `consistent_diagnosis/3` |

### 5.7 Abductive and consistency-based definitions
- **Abductive diagnosis** (parsimonious covering): H ⊆ F \ {F_N} is an explanation iff (i) KB ∪ H ⊨ o for every o ∈ Obs⁺ (the abnormal observations), (ii) KB ∪ H ∪ Obs is consistent, i.e. no fault in H predicts a symptom observed to be normal, and (iii) H is **subset-minimal**: no H′ ⊂ H satisfies (i) and (ii). Ranking among minimal sets: cardinality first, then E(H).
- **Consistency-based diagnosis** (Reiter): with system description SD, components COMPS and observations OBS, Δ ⊆ COMPS is a diagnosis iff SD ∪ OBS ∪ {ab(c) | c ∈ Δ} ∪ {¬ab(c) | c ∈ COMPS \ Δ} is consistent. Minimal diagnoses are the minimal hitting sets of the conflict sets.

Symbols: ⊨ entailment, ⊭ non-entailment, ⊥ falsum, ab(c) "component c is abnormal", Obs⁺ the abnormal observations, Obs⁰ the observations within normal range, Obs? the missing ones.

### 5.8 Performance metrics
| # | Equation | Predicate |
|---|---|---|
| 36–39 | Accuracy, Precision, Recall, F1 (per class, one-vs-rest on labels) | `metrics/2` |
| 40 | Coverage = N_answered / N_cases | `coverage/2` (`insufficient_evidence` counts as not answered) |
| 41 | T_mean = (1/N) Σ t_j | `timing/2` (CPU time, median of 50 repeats per case) |
| 42 | ER = N_explained / N_diagnosed | `explanation_rate/2` (explanation passes the completeness check, §7 of SPEC) |
| 43 | PV = N_valid plans / N_plans | `plan_validity/2` |

### 5.9 Project additions
| # | Equation | Meaning |
|---|---|---|
| 44 | λ = ṁ_s / ṁ_s,rated | load fraction used to scale regime references |
| 45 | h_ex,s = h_f(P_ex) + x_s h_fg(P_ex), with x_s = (s_in − s_f) / s_fg | isentropic exhaust enthalpy (`steam_props.pl`) |
| 46 | ΔT_sh = T_in − T_sat(P_in) | superheat margin (F_T, F_D) |
| 47 | r_Pw = (P_sh − η_m Ẇ_t) / (η_m Ẇ_t) | power residual: analytical redundancy for F_I |
| 48 | r_P1 = (P_1 / ṁ_s) / (P_1 / ṁ_s)_clean − 1 | first-stage pressure-to-flow residual (fouling) |
| 49 | Δη_t = η_t,clean − η_t | efficiency degradation |
| 50 | δ_V = \|V_rms − V_rms,2\| / max(V_rms, ε) | redundant-sensor disagreement |
| 51 | e_i = min(1, d_x / d_x,alarm) | evidence normalised to [0, 1] |
| 52 | Hamming loss = (1 / (N K)) Σ_j \|Y_j Δ Ŷ_j\| | multi-label error |
| 53 | Macro-F1 = (1/K) Σ_k F1_k; micro-F1 computed from pooled TP, FP and FN | aggregation |
| 54 | Exact-match accuracy = (1/N) Σ_j [Ŷ_j = Y_j] | multi-fault cases |
| 55 | Obs coverage κ = \|Obs⁰ ∪ Obs⁺\| / \|core variables\| | gate for concluding F_N |

That makes 55 numbered equations. The audit of 2026-12-14 (§5.11) found 43 implemented, of which 32 are distinct engineering or computational applications used in diagnosis, pre-processing, evidence ranking or evaluation.

### 5.10 Nominal design-point check (verify the steam values against an IAPWS-IF97 table before the dataset is locked)
- At 60 bar, 480 °C: h_in ≈ 3374 kJ/kg, s_in ≈ 6.816 kJ/(kg·K). These are interpolated between the 450 °C and 500 °C table entries.
- At 8 kPa: T_sat ≈ 41.5 °C, h_f ≈ 173.8, h_fg ≈ 2403, s_f ≈ 0.5925, s_fg ≈ 7.635.
- x_s ≈ 0.815 → h_ex,s ≈ 2133 kJ/kg → Δh_s ≈ 1241 kJ/kg → with η_t = 0.84, Δh_a ≈ 1043 kJ/kg.
- Ẇ_t = 24 × 1043 ≈ 25.0 MW; P_sh = 0.97 × 25.0 ≈ 24.3 MW; τ = P_sh / ω ≈ 77 kN·m at ω = 314.16 rad/s.
- Dimensional check: kg/s × kJ/kg = kW ✓; W / (rad/s) = N·m ✓.


### 5.11 Equation audit (v0.4.1)

`docs/EQUATION_AUDIT.md` classifies every numbered equation by its use in the implementation and checks units and applicability. Counts: 55 numbered equations; 46 mathematically distinct formulations (eqs. 4 and 6 state the same relation; eqs. 15, 18, 19, 20, 47 and 48 are instances of the relative deviation, eq. 27; eqs. 26 and 50 are instances of the normalised deviation, eq. 29); 32 engineering and computationally meaningful applications. Eq. 36 (per-class accuracy) is implemented in the evaluation since v0.4.1. Eqs. 19, 20 and 26 are ratios on the Celsius or gauge-pressure scale and are display-only; their values depend on the zero of the scale. (the source for the rule base and the causal model)

### 6.1 Mechanism groups (primary evidence)

A fault has one or more **mechanism groups**. A group is a set of symptoms that must **all** be present. **Any one** complete group is enough for the fault's deductive rule. This lets a fault with several physical mechanisms, such as lubrication failing through low pressure *or* through cooler fouling, be diagnosed from whichever mechanism is actually happening. Each group becomes one Horn clause, with RuleId = the mechanism id.

| Fault | Mechanism id | Required symptoms (all present) | Physical reading |
|---|---|---|---|
| F_V | `m_fv_response` | `valve_flow_residual_high` | Valve does not follow its command |
| F_B | `m_fb_thermal` | `bearing_temp_high` | Babbitt overheating |
| F_B | `m_fb_damage` | `hf_accel_high` | Surface damage, fatigue |
| F_L | `m_fl_pressure` | `oil_pressure_low` | Pump, filter or relief-valve fault |
| F_L | `m_fl_cooling` | `oil_temp_high` | Cooler fouling or cooling-water loss |
| F_L | `m_fl_flow` | `oil_temp_rise_high` | Reduced oil flow to the bearing |
| F_S | `m_fs_water` | `water_in_oil_high` | Gland steam leaking into the bearing housing |
| F_S | `m_fs_gland` | `gland_pressure_abnormal` | Gland-steam supply fault |
| F_G | `m_fg_hunting` | `speed_hunting` | Unstable control loop |
| F_G | `m_fg_offset` | `speed_offset` | Set-point or feedback fault |
| F_R | `m_fr_sync` | `vibration_high_1x_2x` | Unbalance (1X), misalignment or crack (2X) |
| F_C | `m_fc_vacuum` | `exhaust_pressure_high` | Loss of condenser vacuum |
| F_E | `m_fe_deposit` | `efficiency_drop`, `stage_pressure_residual_high` | Deposits narrow the nozzle area, so P_1/ṁ rises |
| F_E | `m_fe_erosion` | `efficiency_drop`, `stage_pressure_residual_low` | Erosion widens the nozzle area, so P_1/ṁ falls |
| F_T | `m_ft_superheat` | `low_superheat` | Steam supplied with too little superheat |
| F_T | `m_ft_inlet` | `inlet_out_of_range` | P_in or T_in outside its band |
| F_D | `m_fd_casing` | `casing_dt_high` | Water present in the casing |
| F_D | `m_fd_drain` | `drain_alarm` | Drain blocked or flooded |
| F_I | `m_fi_disagree` | `sensor_disagreement` | Redundant sensors disagree (eq. 50) |
| F_I | `m_fi_power` | `power_residual_high` | Analytical residual (eq. 47) |
| F_I | `m_fi_range` | `impossible_value` | Value outside its physical range (§4.3) |
| F_I | `m_fi_frozen` | `frozen` | Signal stuck |
| F_O | `m_fo_speed` | `overspeed` | Speed past the limit for the regime (§4.1, §4.4) |
| F_O | `m_fo_trip` | `trip_not_effective` | Trip command active but the valve still open (x_v > 2 %, §4.9) |
| F_N | — | no mechanism group; see §6.4 | |

### 6.2 Supporting symptoms and exclusions

`s` = supporting (adds evidence and can be explained by abduction, but cannot fire a rule on its own). `x` = exclusion (a single-fault argument against the fault; see §6.3 for how sets are treated).

| Symptom | FV | FB | FL | FS | FG | FR | FC | FE | FT | FD | FI | FO |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `valve_flow_residual_high` | M | | | | x | | | s | | | | |
| `speed_hunting`, `speed_offset` | s | | | | M | | | | | | | s |
| `bearing_temp_high` | | M | s | | | s | | | | | | |
| `oil_pressure_low` | | x | M | | | | | | | | | |
| `oil_temp_high` | | x | M | | | | | | | | | |
| `oil_temp_rise_high` | | s | M | | | | | | | | | |
| `subsync_whirl` | | s | s | | | | | | | | | |
| `hf_accel_high` | | M | s | | | s | | | | | | |
| `vibration_high_1x_2x` | | s | | s | | M | | | | s | | |
| `water_in_oil_high`, `gland_pressure_abnormal` | | | s | M | | | | | | | | |
| `exhaust_pressure_high` | | | | | | | M | | | | | |
| `exhaust_temp_high` | | | | | | | s | | | | | |
| `efficiency_drop` | s | | | s | | | s | M | s | | | |
| `stage_pressure_residual_high` | x | | | | | | | M | | | | |
| `stage_pressure_residual_low` | | | | | | | | M | | | | |
| `axial_shift` | | s | | | | s | | s | | s | | |
| `low_superheat`, `inlet_out_of_range` | | | | | | | | | M | s | | |
| `casing_dt_high`, `drain_alarm` | | | | | | s | | | x | M | | |
| `overspeed`, `trip_not_effective` | | | | | s | | | | | | | M |
| `sensor_disagreement`, `power_residual_high`, `impossible_value`, `frozen` | | | | | | | | | | | M | |

M = belongs to a mechanism group in §6.1. Both `M` and `s` produce `causes(Fault, Symptom)` facts. `x` produces `excludes(Fault, Symptom)`. Weights: `M` → 1.0, `s` → 0.5.

### 6.3 Semantics (implemented exactly like this)

Let st(s) ∈ {present(L), borderline, absent, unknown} be the status of symptom s.

1. **Deductive rule for a single fault.** `fault_rule(Mech, F, C, Support)` fires iff every symptom in the mechanism group `Mech` of F is `present`, **and** no exclusion symptom of F is `present`. The second check is a positive test on the status value, not negation as failure over missing data. Exclusions whose status is `unknown` or `borderline` do not block the rule, but they are added to `Support` as `unverified_exclusion(S)` and appear in the explanation.
2. **Refutation.** Fault F is refuted iff **every** mechanism group of F contains at least one symptom whose status is `absent`. `unknown` and `borderline` never refute.
3. **Exclusion over a set** (fixes the F_B + F_L, F_V + F_G, F_V + F_E and F_T + F_D cases). A candidate set H is rejected on exclusion grounds iff there are f ∈ H and s with `excludes(f, s)` and st(s) = present, **and** no other g ∈ H \ {f} has `causes(g, s)`. So {F_B, F_L} with low oil pressure is accepted, because F_L explains the symptom that argues against F_B, while {F_B} alone is rejected.
4. **Abductive explanation.** H is an explanation iff (a) every present symptom is caused by some f ∈ H; (b) no f ∈ H is refuted (rule 2); (c) H is not rejected by rule 3; (d) H is subset-minimal among the sets satisfying (a)–(c). The size of H is limited by `max_faults` (default 3).
5. **Borderline** symptoms are not in Obs⁺, are not refuted, and add evidence only (§4.0).

### 6.4 Concluding F_N

The system concludes F_N iff no symptom is `present`, no candidate is produced in any mode, **and** observation coverage κ (eq. 55) ≥ `coverage_min`. Otherwise, when nothing is present but κ is below `coverage_min`, the status is `insufficient_evidence`, and the missing core variables are listed. Borderline symptoms are reported as items to watch.

### 6.5 Where each table is used
- §6.1 → `fault_rule/4` in `rules_deductive.pl`, and `mechanism/3` facts used by refutation
- §6.2 `M`/`s` → `causes/2` in `abduction.pl` and `weight/3` in `evidence.pl`
- §6.2 `x` → `excludes/2` in `consistency.pl` (rule 3)
- §6.3 → the order of tests in `test_rules.pl`, `test_abduction.pl` and `test_consistency.pl`

---

## 7. Coupled variables in the generator

A fault-effect model that scales variables independently breaks the physical relations the system checks, and F_I then fires in cases that are not instrument faults. For example, an F_E case with lower η_t but P_sh still at its reference gives a large power residual (eq. 47). The generator therefore builds every case in this order:

1. **Operating point.** Draw λ and N_r for the regime (§4.5). Set the independent inputs to their references: p_in, t_in, p_ex, eta_t = 0.84, p_o, t_b, t_l_in, ΔT_l = 15 K, v_rms, a_rms, f_v = 1.0, dt_case, z_ax, w_oil, p_gl, sigma_n.
2. **Fault effects on independent inputs.** Apply the chosen mechanism's effects (SPEC §5.2), including any commanded-versus-actual flow split for F_V. The command x_v is set from the commanded λ, and ṁ_s from the actual λ.
3. **Recompute the dependent variables** from the equations:
   - m_s = 24 λ_actual
   - p_1 = 1.75 m_s (1 + r_P1 effect)
   - p_sh = η_m ṁ_s Δh_a(p_in, t_in, p_ex, eta_t) / 1000, only in `part_load` and `full_load`; in the other regimes, draw 0–5 % of rated
   - t_ex = T_sat(p_ex) + 0–2 K
   - t_l_out = t_l_in + ΔT_l
   - dp_v = ΔP_v,ref(λ_actual)
   - e_g = 100 (N_r − N_ref)/N_ref
   - v_rms_2 = v_rms
4. **Noise** (SPEC §5.2 step 3), applied to every observed variable after step 3.
5. **Deliberate breaks**, for `conflicting` and `instrument` cases only, after step 4: overwrite one variable or one redundant channel, so the inconsistency comes from the sensor, not from the plant.
6. **Missingness** last.

`test_generator` (part of `test_end_to_end.pl`) asserts that every generated `fn_normal` case at σ = 0 gives `absent` for `power_residual_high`, `valve_flow_residual_high`, `sensor_disagreement` and `impossible_value`.

---

## 8. Build decisions (v0.4, 2026-12-04)

Points the build needed that v0.3 left open or stated in two conflicting places. Each is a decision for this project and is cited in the code as "dictionary 8.n".

**8.1 Extra statuses.** An exception (§4.10) lowers `present(warn)` to `transient` (d2) or `expected` (d3). Both behave like `borderline` in the reasoning: they never fire a rule, never refute, and are not in Obs⁺. Unlike `borderline`, they add no evidence (e_i = 0), because the default says the reading is explained by the regime.

**8.2 Sensor trust (d5) and the safety rule.** A symptom with an input from a suspect sensor becomes `unknown`, with one exception: a `present(severe)` reading is kept as `present(severe)` and the trace records `severe_kept(d5, …)`. That exception does **not** apply to a physically impossible value (§4.3). An impossible value is not a measurement, so every symptom that uses it is `unknown` whatever its level. The safety rule (SPEC 3.5) is about regime exceptions to a real reading. An instrument fault is still diagnosed, because `impossible_value` is evaluated on the raw value.

**8.3 Which channel is suspect.** frozen → each listed variable; impossible value → that variable; drain colder than supply (T_l,out < T_l,in − 2 K) → both oil temperatures; redundant disagreement (eq. 50, at or above warn) → both v_rms and v_rms_2; power residual (eq. 47, at or above warn, steady regimes) → p_sh, the only channel used by no other symptom. The four sensor-check symptoms (`sensor_disagreement`, `power_residual_high`, `impossible_value`, `frozen`) are always evaluated on raw values. `impossible_value` is `unknown` when no core variable is observed.

**8.4 Name.** SPEC 3.5's `exception/3` is implemented as `default_exception/3`, because `user:exception/3` is a reserved SWI-Prolog hook.

**8.5 d1.** Every reference in `indicators.pl` is already a function of λ (§4.5), so d1 never changes a status. Its exception (`part_load`, `startup`, `shutdown`) is recorded in the trace only.

**8.6 Statuses of the result.** `diagnosed` when at least one candidate survives. `inconsistent_observations` when the consistency mode is on, symptoms are present and every candidate was rejected or none could be formed. `insufficient_evidence` when symptoms are present but no mode produced a candidate (and consistency is off), or when nothing is present and κ < `coverage_min`. `normal` as §6.4. A present symptom is never ignored: when there is no candidate for it, the result is not `normal`.

**8.7 Evidence e_i (eq. 51).** For a banded symptom, d_x = the distance of the value beyond the normal edge and d_x,alarm = the distance from the normal edge to the warn limit (both taken on the side that decided the status), so e_i = min(1, d_x / d_x,alarm). Hence `present(warn)` and `present(severe)` give e_i = 1 and `borderline` gives 0 < e_i ≤ 1. A present flag-based symptom gives 1. A composite takes the e_i of its worst part; an order symptom takes the e_i of V_rms. `absent`, `unknown`, `transient` and `expected` give 0. E(H) = Σ over symptoms s caused by some f ∈ H with e_s > 0 of max_{f∈H} w(f,s)·e_s. C(H) = E(H) / (Σ_candidates E + ε). Weight schemes for the sensitivity study: (primary, supporting) ∈ {(1, 0.5), (1, 1), (1, 0.25)}.

**8.8 Consistency mode.** The system description is the weak "ok" model: for every symptom s, if every component whose fault causes s is ok, s is absent. A present s therefore gives the conflict {component(f) | causes(f, s)}. Diagnoses are the hitting sets of the minimal conflicts, of size ≤ `max_faults`, mapped to fault classes and then filtered by the fault model (a fault set is inconsistent if one of its faults is refuted, rule 6.3-2, or it fails set exclusion, rule 6.3-3). The minimal survivors are the consistency-mode diagnoses. A candidate from another mode is **rejected** if it does not hit every minimal conflict (some present symptom would have all its possible causes ok), if one of its faults is refuted, or if it fails set exclusion. With `multi_fault(off)` the hitting-set test is not applied, because a single fault cannot explain a multi-fault case. Refutation and exclusion still apply.

**8.9 Single-fault mode** (`multi_fault(off)`). `max_faults` = 1. Abduction keeps each singleton {f} that is not refuted, passes exclusion and causes at least one present symptom; it does not require full cover. The answer is the top-ranked candidate, or every candidate tied with it.

**8.10 Abductive search.** `max_faults` = 3. Candidate faults are those causing at least one present symptom. Sets are searched in order of size; subset-minimality is checked against all accepted sets.

**8.11 Planner priority.** Base priority from the most severe status among the present symptoms the fault causes: severe → `p2_urgent_24h`, warn → `p3_planned`, only borderline or unknown support → `p4_next_outage`. Class minimums: F_O at any level → at least `p2`; F_O, F_D and F_L at severe → `p1_immediate` (F_L added: loss of oil pressure is a trip condition, **A**); F_E and F_I → at least `p3` (SPEC 7). The "required level" checked by `plan_valid/2` is this computed level; a plan may be more urgent, never less.

**8.12 Generator effect sizes (§7, SPEC 5.2).** Primary effects are drawn so that the symptom lands in the warn or severe band (roughly half each). Supporting effects, applied with probability 0.6, are drawn in the **borderline** band (between the normal edge and warn), because a supporting symptom is a weaker sign of the fault and must not fire another fault's rule at σ = 0. Supporting effects whose borderline band is empty (w_oil, a_rms) or that are flags are not applied, with one exception, axial shift: it is no fault's primary symptom, so it is applied in the present band (0.27–0.35 mm). Mechanisms whose symptoms are steady-only (F_V, F_G, F_E, `m_fi_power`) are generated in `part_load` or `full_load` only. An effect never overrides a variable already set by a primary effect. *Correction (v0.4.2):* the implemented generator has a second exception that this paragraph did not originally state: the F_D supporting effect on T_in (452–462 °C, `supp(fd_water_induction, obs(t_in, 452, 462))`) lies in the **warn** band of `inlet_out_of_range` (T_in < 465 °C), not in the borderline band. This is a generator-model discrepancy discovered after both data sets were generated, not an intended design decision; see 8.20.

**8.13 Ambiguous cases (Test D).** Six patterns, each injecting one fault's primary symptom and removing the variables or flag that would refute the alternative: F_B vs F_L (T_b high; P_o, T_l,in, T_l,out missing); F_E vs F_T (η drop; P_1, P_in, T_in missing); F_R vs F_D (1X vibration; ΔT_case and the drain flag missing); F_G vs F_V (hunting; x_v missing); F_T vs F_D (low superheat; ΔT_case and the drain flag missing); F_S vs F_L (water in oil; oil pressure and temperatures missing). The label is the fault whose primary symptom was injected. Both classes should appear in the candidate set.

**8.14 Conflicting cases (Test G) and instrument cases (Test H).** Conflicting: a normal or single-fault plant (not F_I), then one deliberate break of a coupled relation: v_rms_2 overwritten, oil drain set colder than the supply, or P_sh offset 10–25 %. The label is the plant label plus `fi_instrument` (`[fi_instrument]` alone for a normal plant). Instrument: a normal plant plus one of frozen, impossible value, disagreement or power residual; label `[fi_instrument]`.

**8.15 Missingness (Test E).** Removed variables are drawn at random from the core set and may include the injected fault's own variable. A case in which the fault becomes unobservable while κ ≥ 0.80 is then concluded `normal` and scored as an error. That is a real limit of any coverage gate, and the report discusses it.

**8.16 d3 covers exhaust temperature too.** T_ex follows T_sat(P_ex) (§7), so before vacuum is established a high exhaust temperature is expected for the same reason as a high exhaust pressure. d3 lowers `present(warn)` of both `exhaust_pressure_high` and `exhaust_temp_high` to `expected`; severe levels are never lowered.

**8.17 Noise scale (changed on the dev set, before locking).** SPEC 5.2 step 3 gives σ as a percentage of the reference value. On the dev set that made noise, not faults, dominate the results: 1 % of N_ref is 30 rpm, which already crosses the 1 % speed-error alarm, and 2 % of T_in is ±9.6 K. In the first dev run, 42 of 108 cases were wrong, most because of false speed, inlet and efficiency symptoms, and 7 of the 10 Test F cases ended `inconsistent_observations`. The noise is therefore scaled to each variable's tolerance: std(V) = (σ / 100) × 10 × H_V, where H_V is the half-width of V's normal band around its reference (the distance from the reference to the nearest normal edge of the symptom the variable drives). σ = 5 % then gives a standard deviation of half the normal half-band (about 1 in 20 readings outside the normal band, warn-level readings rare). σ ∈ {0, 1, 2, 5} keeps its meaning as a relative noise level and is still varied in the sensitivity study.

*Status and interpretation (approved 2026-12-14; deviation D-01 in `docs/SPEC_DEVIATION_REGISTER.md`).* This is a deliberate deviation from SPEC 5.2. Formulation: x̃_V = x_V + Z·s_V, Z ~ N(0, 1) (Box–Muller), s_V = (σ/100)·10·H_V. s_V has the units of V because H_V does; the SPEC model, s_V = (σ/100)·abs(x_V,ref), is also dimensionally consistent but depends on the zero of interval scales (°C, bar(g)) and gives no noise to variables whose reference is zero. Engineering rationale: the noisy and sensitivity tests are meant to perturb every channel by a comparable amount relative to its operating tolerance, so that σ is one stress level for the reasoning; the SPEC model perturbs N_r by twice its normal half-band at σ = 1 % while leaving z_ax, V_rms and σ_N almost noise-free (`docs/NOISE_MODEL_REVIEW.md` §3). The choice is not justified by the better diagnostic scores it produces; the development-set comparison (`docs/NOISE_MODEL_REVIEW.md` §4) is evidence of what each model does, not the reason for the choice. **σ is a synthetic perturbation level relative to operating tolerances. It is not a validated industrial sensor measurement-error percentage**, and neither model has been compared with instrument accuracy specifications or plant data. Results at a given σ must be read as robustness to this synthetic perturbation, not as expected field performance. The factor 10 is a design choice (σ = 5 ↔ s_V = 0.5 H_V). The development and locked data sets are not regenerated.

| V | H_V | V | H_V | V | H_V |
|---|---|---|---|---|---|
| p_in | 3 bar | p_o | 0.2 bar | sigma_n | 2 rpm |
| t_in | 10 K | t_b | 10 K | v_rms, v_rms_2 | 0.5 mm/s |
| p_1 | 2 % of value | t_l_in, t_l_out | 5 K | a_rms | 6 m/s² |
| p_ex | 2 kPa | dp_v, x_v | 5 % of value | f_v | 0.1 order |
| t_ex | 4.5 K | e_g | 0.5 % | eta_t | 0.01 |
| m_s | 2 % of value | dt_case | 15 K | z_ax | 0.2 mm |
| n_r | 15 rpm | w_oil | 60 ppm | p_gl | 10 kPa |
| p_sh | 4 % of value | | | | |

**8.18 Weight of borderline evidence (changed on the dev set).** A borderline symptom adds evidence at most at the supporting weight: w = min(w(f, s), w_supporting). On the dev set, a borderline casing ΔT produced by an F_R case (a supporting effect) gave F_D its primary weight 1.0 and ranked F_D above the true F_R. Borderline is weak evidence (§4.0) and should not count as primary evidence.

**8.19 Safety severity uses primary evidence only (bug found on the dev set).** "A candidate with a severe symptom on F_O, F_D or F_L ranks first" (SPEC 4.5) and the `p1_immediate` minimum (8.11) refer to a severe symptom from one of that fault's mechanism groups (§6.1). The first implementation also counted supporting symptoms, so a severe 1X vibration (primary for F_R, supporting for F_D) ranked F_D above F_R. The base priority in 8.11 still uses every present symptom the fault causes.

**8.20 Generator-model discrepancy: F_D supporting effect on T_in (recorded 2026-12-14, after data generation).** The generator draws the F_D supporting T_in effect at 452–462 °C, which is inside the warn band of `inlet_out_of_range` (warn < 465 °C, severe < 450 °C), whereas 8.12 stated that supporting effects lie in the borderline band. It was found by the multiple-fault failure analysis after `cases_dev.pl` and `cases_locked.pl` were generated, and it was not an intended design decision. Neither the generator nor the data sets were changed (approved decision, 2026-12-14).
- **Affected locked cases:** 11 of the 18 cases labelled F_D without F_T show `inlet_out_of_range` present: `lk_0040`, `lk_0064`, `lk_0124`, `lk_0136`, `lk_0160`, `lk_0172` (Test B), `lk_0189`, `lk_0197`, `lk_0204` (Test C), `lk_0251`, `lk_0256` (Test F). The resulting superheat is borderline in 3 of them and absent in 8, so `low_superheat` is never present.
- **F_T alternatives:** because F_T has `inlet_out_of_range` as a primary symptom, an F_T-containing set appears as a lower-ranked alternative candidate in 5 cases: [F_R, F_T] in `lk_0124`, `lk_0189`, `lk_0197`, `lk_0251`, and [F_L, F_R, F_T] in `lk_0204`. In no case is it concluded or tied with the conclusion.
- **Effect on metrics:** all 11 conclusions are unambiguous (10 single, 1 unambiguous multi), so the ambiguity-aware metrics (ambiguity rate, ambiguous hit rate, strict exact match) are not affected; strict and union-credit exact match agree on all 11. The 8 single-fault cases are correct. The 3 Test C cases are incorrect for the reason in `docs/MULTI_FAULT_FAILURE_ANALYSIS.md` (F_R absorbed by F_D through subset-minimality), not because of the F_T alternative. The relative-confidence values (eq. 31) of the 5 cases with an F_T alternative are lower than they would be without it.
- **Implications for dataset validity:** F_D cases in the locked set carry an extra present symptom that the documented fault-effect model did not intend, so F_D single-fault cases are not pure single-mechanism cases, and the F_T/F_D exclusion is exercised in more cases than documented. Correctness-based results are unaffected for these 11 cases; confidence values and candidate lists are affected. The data sets remain valid for the reported evaluation provided this property is stated.
- **Recommended correction for a future data-set version:** draw the T_in effect in the borderline band (465 ≤ T_in < 470 °C) and regenerate both data sets under a new generator version (e.g. `gen-1.1`) with a new locked-set checksum, keeping `gen-1.0` results as the historical record.

**8.21 Logical sufficiency is not diagnostic completeness.** An abductive explanation H (§5.7, §6.3 rule 4) is *logically sufficient*: KB ∪ H entails every present symptom and is consistent with the observations. Subset-minimality then selects the smallest sufficient sets. A sufficient, minimal set need not be *diagnostically complete*: it need not contain every fault actually present. When one fault's primary symptom is a supporting symptom of another fault in the set, a subset that omits the first fault is still sufficient and is preferred. The 13 strict multiple-fault failures in the locked set are all of this kind (`docs/MULTI_FAULT_FAILURE_ANALYSIS.md` §7). The diagnostic engine is kept unchanged; the property is reported as a limitation of parsimonious covering as specified.

**8.22 Numerical domains of the indicators (Phase 1.1, AUD-06; 2026-12-15).** An indicator is evaluated only inside the domain of its equation; outside it the indicator is *unavailable* (`indicator/3` fails), as for a missing input, and every symptom built on it is `unknown`. No value is substituted. Eq. 1 (pressure ratio) requires P_ex > 0 kPa(a); previously P_ex = 0 raised a division-by-zero error that ended the diagnosis. The other denominators were already guarded (ω > 0 for eq. 6; λ > 0 for eq. 15; ṁ_s > 0 for eq. 48; η_m Ẇ_t > 0 for eq. 47; max(·, ε) for eqs. 29, 50, 51). A physically impossible reading is still reported through `impossible_value` (F_I, §4.3), so an invalid measurement is never silently hidden.

**8.23 Wet-region domain of eq. 45 (Phase 1.1, AUD-08; 2026-12-15).** The isentropic exhaust state is used only when its quality satisfies 0 ≤ x_s ≤ 1, both ends included. Outside that range no value is clamped. `steam_props:exhaust_state/3` distinguishes an **invalid input** (non-numeric value; absolute pressure ≤ 0) from a **valid physical state outside the supported property model** (x_s < 0, compressed liquid; x_s > 1, superheated exhaust; P_ex outside the 5–50 kPa saturation table). In both cases the dependent indicators are unavailable and their symptoms `unknown`. The steam-table values were not changed.

**8.24 Plans for ambiguous conclusions (Phase 1.1, AUD-10; 2026-12-15).** When the conclusion is a group of tied hypotheses (§4.5 item 5), they are alternatives, and their union is not a set of confirmed simultaneous faults. The plan contains `plan_item/6` terms only for faults common to every hypothesis, followed by one `alternative_plan(Hypotheses, Common, Conditional, Discriminating, Safety)`:
- the inspect/confirm actions of the other faults, to be done now, with the missing or untrusted measurements that would resolve the ambiguity (`discriminate/2`);
- their corrective actions, each conditional on its own hypothesis being confirmed (`conditional/2`);
- the safety hold `hold_corrective_until_confirmed`, plus the safety constraints of those actions.

An unambiguous conclusion gets exactly the plan of earlier versions. `plan_check_diagnoses/4` rejects a plan that flattens an ambiguous conclusion. Every plan is advisory decision support, not an authorised maintenance instruction.

**8.25 Structural plan validation (Phase 1.1, AUD-04; 2026-12-15).** `plan_check/4` rejects explicitly:
- a plan that is not a list;
- an item that is not a ground `plan_item/6`;
- duplicate item ids;
- an unknown priority;
- prerequisites that are not a proper list, or that are outside the vocabulary of `prerequisites/2`;
- malformed verification entries.

Previously an unknown priority passed, because the priority lookup failed silently. Validity remains structural (SPEC 7). It is not an engineering approval of the plan.

**8.26 Consistency-based provenance in explanations (Phase 1.1, AUD-09; 2026-12-15).** The trace records the consistency-mode diagnoses as `step(consistency_diagnoses, candidates(Ds))`, and `explanation_complete/1` accepts a fault as derived if it occurs in one of them, as it already did for fired rules and abductive candidates. A fault that occurs only in the conclusion is still not derived.
