# Multiple-fault failure analysis

Technical-validation phase, 2026-12-14 (Task 5). Script: `experiments/multi_fault_analysis.pl` (read-only: it calls the unchanged engine). Outputs: `results/v2/analysis/multi_fault_failures.txt` (full per-case detail) and `multi_fault_failures.csv`. Configuration: full system C5 on the locked set. All cases are synthetic.

No diagnostic rule, threshold, evidence weight or data file was changed. The counterfactual analysis in §3 is an investigation only and is **not** part of the diagnostic engine.

## 1. Cases analysed

Test C has 30 cases: 8 exclusion-crossing pairs (`lk_0175`–`lk_0182`), 16 random pairs (`lk_0183`–`lk_0198`) and 6 triples (`lk_0199`–`lk_0204`).

| Group | Definition | Cases |
|---|---|---|
| 1 | Union-credit (historical) exact-match failures in Test C | 12: `lk_0176`–`lk_0182`, `lk_0189`, `lk_0194`, `lk_0197`, `lk_0203`, `lk_0204` |
| 2 | Correct under union credit but incorrect under strict ambiguity-aware exact match (any test) | 1: `lk_0200` (also in Test C) |

No other locked case is correct under union credit and incorrect under the strict metric (`docs/METRICS_AUDIT.md` §4).

Failure rate by kind: crossing pairs 7/8, random pairs 3/16, triples 2/6 (3/6 with group 2).

## 2. Per-case results

Notation: FB bearing, FL lubrication, FG governor, FV valve, FE fouling, FT steam condition, FD water induction, FR rotor, FO overspeed. "Absorbed by" names the fault in the concluded set whose **supporting** symptom covers the dropped fault's primary symptom (dictionary §6.2). E = evidence (eq. 30, before normalisation).

| Case | Label | Injected mechanisms | Concluded | Present symptoms | Fired rules | Dropped fault | Absorbed by (supporting link) | E(label) / E(concluded) |
|---|---|---|---|---|---|---|---|---|
| lk_0176 | FG+FV | hunting, valve response | [FV] | speed_hunting, valve_flow_residual_high | m_fv_response | FG | FV ← speed_hunting | 2.65 / 2.11 |
| lk_0177 | FE+FV | deposit, valve response | [FE] | axial_shift, efficiency_drop, stage_pressure_residual_high, valve_flow_residual_high | m_fe_deposit | FV | FE ← valve_flow_residual_high | 3.56 / 3.00 |
| lk_0178 | FD+FT | drain, inlet | [FD] | axial_shift, drain_alarm, inlet_out_of_range | m_fd_drain | FT | FD ← inlet_out_of_range | 2.50 / 2.00 |
| lk_0179 | FB+FL | damage, cooling | [FL] | hf_accel_high, oil_temp_high | m_fl_cooling | FB | FL ← hf_accel_high | 2.61 / 1.74 |
| lk_0180 | FG+FV | offset, valve response | [FV] | speed_offset, valve_flow_residual_high | m_fv_response | FG | FV ← speed_offset | 2.42 / 1.92 |
| lk_0181 | FE+FV | deposit, valve response | [FE] | efficiency_drop, stage_pressure_residual_high, valve_flow_residual_high | m_fe_deposit | FV | FE ← valve_flow_residual_high | 3.26 / 2.50 |
| lk_0182 | FD+FT | drain, superheat | [FD] | drain_alarm, inlet_out_of_range, low_superheat | m_fd_drain | FT | FD ← low_superheat, inlet_out_of_range | 3.24 / 2.03 |
| lk_0189 | FD+FR | casing, sync vibration | [FD] | axial_shift, casing_dt_high, inlet_out_of_range, vibration_high_1x_2x | m_fr_sync, m_fd_casing | FR | FD ← vibration_high_1x_2x | 3.41 / 2.50 |
| lk_0194 | FE+FV | erosion, valve response | [FE] | axial_shift, efficiency_drop, stage_pressure_residual_low, valve_flow_residual_high | m_fv_response, m_fe_erosion | FV | FE ← valve_flow_residual_high | 3.95 / 3.00 |
| lk_0197 | FD+FR | casing, sync vibration | [FD] | axial_shift, casing_dt_high, inlet_out_of_range, vibration_high_1x_2x | m_fr_sync, m_fd_casing | FR | FD ← vibration_high_1x_2x | 3.00 / 2.50 |
| lk_0203 | FG+FT+FV | offset, inlet, valve response | [FT, FV] | inlet_out_of_range, speed_offset, valve_flow_residual_high | m_fv_response, m_ft_inlet | FG | FV ← speed_offset | 3.49 / 2.99 |
| lk_0204 | FD+FL+FR | drain, cooling, sync vibration | [FD, FL] | axial_shift, drain_alarm, inlet_out_of_range, oil_temp_high, vibration_high_1x_2x | m_fl_cooling, m_fr_sync, m_fd_drain | FR | FD ← vibration_high_1x_2x | 4.41 / 3.91 |
| lk_0200 (group 2) | FB+FL+FO | damage, flow, speed | tie: [FB, FO] or [FL, FO] | hf_accel_high, oil_temp_rise_high, overspeed | m_fb_damage, m_fl_flow, m_fo_speed | FL or FB | FB ← oil_temp_rise_high; FL ← hf_accel_high (mutual) | 3.00 / 2.50 |

Missing variables: none in any of the 13 cases. Abductive, consistency-based and rejected candidates, conflicts and the full symptom statuses are in `results/v2/analysis/multi_fault_failures.txt`. Additional observations:

- **Abductive and consistency candidates are identical** in all 13 cases (component-per-fault model, handover §5.6).
- **Deductive mode.** In the four crossing-pair types, the deductive rule of the dropped fault does not fire, because the other fault's primary symptom is an exclusion for it (e.g. `valve_flow_residual_high` excludes FG in `lk_0176`, `lk_0180`). This is the designed single-fault behaviour (dictionary §6.3 rule 1). In `lk_0189`, `lk_0194`, `lk_0197` and `lk_0204` every label fault's rule fires, and consistency rejects the deductive singletons as `unexplained(...)` (e.g. `lk_0189`: [FR] rejected, `inlet_out_of_range` unexplained). In `lk_0203` the FG rule is again blocked by the present valve residual.
- **Ranking.** In `lk_0182`, `lk_0189`, `lk_0197` and `lk_0204`, a larger alternative has a *higher* relative confidence (for example 0.574 for [FR, FT] against 0.426 for [FD] in `lk_0182`) but ranks second, because parsimony (set size) precedes evidence (SPEC 4.5). None of these alternatives is the label.
- **lk_0200.** FB causes `oil_temp_rise_high` (supporting) and FL causes `hf_accel_high` (supporting), so each covers the other's primary symptom. {FB, FO} and {FL, FO} are both minimal, with equal evidence. Both are kept and the case is flagged ambiguous. The triple is never proposed.

## 3. Counterfactual subset-minimality check (investigation only)

For each case, the true label set H* was tested directly against the conditions of dictionary §6.3 rule 4, without minimality:

| Condition | Result in all 13 cases |
|---|---|
| (a) H* covers every present symptom | Yes |
| (b) No fault of H* is refuted | Yes |
| (c) H* passes set-level exclusion | Yes |
| Every fault of H* has a complete mechanism group present | Yes |
| (d) H* is subset-minimal | **No**: an accepted proper subset covers the same symptoms |
| E(H*) > E(concluded set) | Yes, in every case |

So H* would be a valid explanation in every case if minimality were not required, and the evidence score would favour it. It is removed only by condition (d). Even without (d), parsimony ranking (size before evidence) would still place the smaller set first, so changing only one of the two would not recover these cases.

## 4. Root-cause classification

| Category | Cases | Finding |
|---|---|---|
| **Algorithmic limitation** (subset-minimality, and parsimony before evidence) | All 13 | Primary cause in every case |
| **Knowledge-base structure** (supporting causation that overlaps another fault's primary symptom) | All 13 | Necessary condition: minimality removes a fault only when another fault in the set lists its primary symptom as supporting. The links involved: FV→speed symptoms, FE→valve residual, FD→inlet/superheat/1X vibration, FL→hf acceleration, FB→oil temperature rise |
| Knowledge-base exclusion | None | Set-level exclusion never rejected H* |
| **Insufficient observability** | None | No missing variable; every injected mechanism produced its present symptoms |
| **Synthetic dataset limitation** | Contributory in 4 (`lk_0182`, `lk_0189`, `lk_0197`, `lk_0204`); see §5 | F_D's supporting inlet-temperature effect is generated in the *warn* band, which makes `inlet_out_of_range` present and adds the spurious alternative [FR, FT] or [FL, FR, FT]. It does not cause the failures, which happen through `vibration_high_1x_2x` |
| Recovery by chance | `lk_0175` (crossing pair, correct) | The pair survived only because FB's supporting axial-shift effect (probability 0.6) was applied, and FL cannot explain axial shift |

Conclusion: the Test C failures are a **property of the reasoning design** (parsimonious covering with supporting causes), not of noise, missing data or rule errors. They are expected under the semantics fixed in dictionary §6.3 and were anticipated in the handover. The exclusion-crossing pairs fail most often (7/8) because their defining feature — one fault's symptom is evidence against the other as a single fault — is exactly a symptom that the other fault also lists as supporting.

## 5. Synthetic-data finding: F_D supporting effect in the warn band

Dictionary 8.12 states that supporting effects are drawn in the **borderline** band. The generator line `supp(fd_water_induction, obs(t_in, 452, 462))` draws T_in at 452–462 °C, which is inside the **warn** band of `inlet_out_of_range` (T_in < 465 °C; severe < 450 °C). The resulting superheat (≈ 176–186 K) is borderline or absent, as intended. Every other supporting effect is inside its borderline band, except axial shift, which 8.12 documents as an exception.

Effect on the locked set: 11 of the 18 cases labelled F_D without F_T have `inlet_out_of_range` present (`lk_0040`, `lk_0064`, `lk_0124`, `lk_0136`, `lk_0160`, `lk_0172`, `lk_0189`, `lk_0197`, `lk_0204`, `lk_0251`, `lk_0256`). F_D covers that symptom (supporting), so the single-fault F_D cases remain correct (F_D recall 1.000). In multi-fault cases it adds an F_T alternative.

This is a discrepancy between the documentation and the generator. Correcting it in the data would require regenerating the locked set, which is outside this phase's authority. Options for the student's decision:
1. Correct dictionary 8.12 to describe what the generator does (the 452–462 °C range was chosen to exercise the F_T/F_D exclusion) and report it as a dataset property. No data change.
2. Change the range to the borderline band (465–470 °C) and regenerate the development and locked sets, with a full rerun and CHANGELOG entry.

Recommendation: option 1 for this project. The effect is documented, does not cause a single-fault error, and regenerating would discard the locked set.

## 6. What could address the limitation (future work, not implemented)

These are recommendations, not changes. Any of them changes the reasoning semantics, so it would need a new development-set study and a new locked set.

- **Primary-cover minimality.** Require each fault in an explanation to cover at least one present symptom as a *primary* symptom, and apply minimality only among such sets. In every failure above, the dropped fault's primary mechanism was fully present.
- **Evidence-aware parsimony.** Rank by evidence before size when a larger set has strictly higher evidence and every fault in it has a complete primary mechanism.
- **Cost-based or probabilistic abduction** (e.g. weighted abduction or a Bayesian network) instead of subset-minimality, which would need calibrated priors (framework eqs. 32–33).
- **Knowledge-base review** of the supporting links in §4, so that supporting causation is reserved for genuinely secondary effects.

## 7. The 13 strict failures: logical sufficiency versus diagnostic completeness (Phase 1 closure, 2026-12-14)

Under the approved primary metric (strict exact match, `docs/METRICS_AUDIT.md` §7), Test C has **13 failures** among its 30 cases (strict exact match 0.567): the 12 union-credit failures of group 1 and `lk_0200` of group 2.

| Case | Label | Concluded | Outcome type | Kind |
|---|---|---|---|---|
| lk_0176 | {FG, FV} | {FV} | single | Crossing pair |
| lk_0177 | {FE, FV} | {FE} | single | Crossing pair |
| lk_0178 | {FD, FT} | {FD} | single | Crossing pair |
| lk_0179 | {FB, FL} | {FL} | single | Crossing pair |
| lk_0180 | {FG, FV} | {FV} | single | Crossing pair |
| lk_0181 | {FE, FV} | {FE} | single | Crossing pair |
| lk_0182 | {FD, FT} | {FD} | single | Crossing pair |
| lk_0189 | {FD, FR} | {FD} | single | Random pair |
| lk_0194 | {FE, FV} | {FE} | single | Random pair |
| lk_0197 | {FD, FR} | {FD} | single | Random pair |
| lk_0203 | {FG, FT, FV} | {FT, FV} | unambiguous_multi | Triple |
| lk_0204 | {FD, FL, FR} | {FD, FL} | unambiguous_multi | Triple |
| lk_0200 | {FB, FL, FO} | {FB, FO} or {FL, FO} (tie) | alt_multi | Triple |

**Logical sufficiency.** Every concluded set above is a valid abductive explanation in the sense of dictionary §5.7 and §6.3 rule 4: together with the knowledge base it entails every present symptom (KB ∪ H ⊨ Obs⁺), it contradicts no observation (no fault is refuted, set exclusion holds), and it is subset-minimal. The system's answers are therefore *logically correct* with respect to its own specification of an explanation.

**Diagnostic completeness.** None of them is *complete*: each omits at least one fault that was injected and whose primary mechanism is fully present in the observations (§3). Subset-minimality is a parsimony criterion. It prefers the smallest sufficient set, and it removes a true fault whenever another fault in the set lists that fault's primary symptom as a supporting symptom (§4). Sufficiency guarantees that the conclusion explains the data; it does not guarantee that the conclusion contains every fault present.

**Consequence for interpreting the results.** The multiple-fault results measure how often the parsimonious explanation coincides with the full fault set. They do not indicate a logical error in the reasoning. A failure here means "a sufficient explanation with fewer faults exists", which is the behaviour subset-minimal abduction is defined to have. This is recorded in dictionary 8.21 as a limitation of parsimonious covering as specified.

**Engine and data unchanged.** As approved, the diagnostic engine is preserved. No rule, threshold, weight or ranking was adjusted with these locked cases, and the options in §6 remain future work that would require a new development-set study and a new locked set.

Relation to the F_D discrepancy (dictionary 8.20): `lk_0189`, `lk_0197` and `lk_0204` are among the 11 cases in which the F_D supporting T_in effect makes `inlet_out_of_range` present. In these cases it adds the lower-ranked F_T alternative; the failure itself comes from F_R being absorbed by F_D through `vibration_high_1x_2x`.
