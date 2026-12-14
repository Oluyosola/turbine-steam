# Noise-model review

Technical-validation phase, 2026-12-14 (Task 3). Compares the measurement-noise model specified in `SPEC.md` §5.2 with the tolerance-scaled model implemented in `data/generator.pl` (dictionary 8.17). The decision on which model to adopt is the student's. This document gives the evidence and a recommendation.

**Evidence base:** development-set plants only (`case_plan(dev)`, seed 20261204). No locked-set outcome was used. **Data files:** unchanged. The generator gained an optional noise-model argument used only by this review (`gen_variant/5`). After the change, both the development and the locked set regenerate byte for byte (checked with `generate_to/2` into a scratch directory), and the locked SHA-256 is unchanged.

Code: `experiments/noise_review.pl`. Outputs: `results/v2/noise_review/noise_scale.csv`, `dev_comparison.csv`, `dev_by_test.csv`.

## 1. Definitions

For an observed variable V with noise-free value x_V, nominal (pre-fault reference) value x_V,ref and normal half-band H_V (dictionary 8.17 table), the noisy reading is

  x̃_V = x_V + Z·s_V, with Z ~ N(0, 1) drawn by the Box–Muller method (`generator:gauss/1`).

| | SPEC model (`spec_reference`) | Tolerance model (`tolerance`, implemented) |
|---|---|---|
| Standard deviation | s_V = (σ/100)·abs(x_V,ref) | s_V = (σ/100)·10·H_V |
| Parameter σ | Percentage of the reference value | Relative noise level: σ = 5 gives s_V = 0.5 H_V |
| Source | SPEC 5.2 step 3 | Dictionary 8.17 (dev-stage change, 2026-12-04) |
| Status in this repository | Review only (`gen_variant/5`) | Used for `cases_dev.pl`, `cases_locked.pl` and the sensitivity study |

H_V is the distance from the reference value to the nearest normal edge of the symptom the variable drives. It is absolute for most variables (e.g. N_r 15 rpm, T_b 10 K) and relative for p_1, m_s (2 %), p_sh (4 %), dp_v and x_v (5 %).

## 2. Dimensional consistency

Both models are dimensionally consistent: s_V has the units of V, because x_V,ref and H_V both do. Neither model is scale-invariant for interval-scale variables. Under the SPEC model the noise on a temperature in °C depends on the arbitrary zero of the Celsius scale: 1 % of 480 °C is 4.8 K, but 1 % of 753.15 K would be 7.5 K. The tolerance model avoids this because H_V is a difference.

The SPEC model also degenerates where the reference is zero or small: e_g (reference 0) receives no noise at all, and z_ax (0.05 mm), σ_N (1 rpm), V_rms (1.8 mm/s) and a_rms receive almost none.

## 3. What each model does to the variables (design point, `noise_scale.csv`)

Ratio s_V/H_V and the probability that noise alone moves a reading by more than H_V (two-sided, P(|Z| > H_V/s_V)), at σ = 1 %:

| Variable | SPEC s/H | SPEC P(> H) | Tolerance s/H | Tolerance P(> H) |
|---|---|---|---|---|
| n_r (speed) | 2.00 | **0.62** | 0.10 | < 10⁻⁴ |
| eta_t | 0.84 | **0.23** | 0.10 | < 10⁻⁴ |
| p_1 | 0.50 | 0.046 | 0.10 | < 10⁻⁴ |
| m_s | 0.50 | 0.046 | 0.10 | < 10⁻⁴ |
| t_in | 0.48 | 0.037 | 0.10 | < 10⁻⁴ |
| p_sh | 0.25 | 0.0001 | 0.10 | < 10⁻⁴ |
| p_in, dp_v, x_v | 0.20 | < 10⁻⁴ | 0.10 | < 10⁻⁴ |
| t_b, t_l_in, p_o, t_ex | 0.075–0.12 | < 10⁻⁴ | 0.10 | < 10⁻⁴ |
| v_rms, a_rms, z_ax, w_oil, dt_case, sigma_n | 0.002–0.036 | 0 | 0.10 | < 10⁻⁴ |
| e_g | 0 | 0 | 0.10 | < 10⁻⁴ |

Under the SPEC model the effective noise level differs by a factor of almost 1000 between variables (n_r 2.0 vs z_ax 0.0025 of the band). The tolerance model gives every variable the same noise relative to its own normal band. The table at σ = 2 and 5 is in `noise_scale.csv`; under the SPEC model at σ = 5, n_r noise is 10 times its half-band.

## 4. Effect on diagnosis (development-set plants, full system C5)

| Model | σ (%) | Exact match (union credit) | Strict exact match | Coverage | Macro-F1 | FP | FN | Normal-labelled cases with a false alarm (of 21) | Abstention rate |
|---|---|---|---|---|---|---|---|---|---|
| both | 0 | 0.926 | 0.926 | 0.981 | 0.965 | 1 | 8 | 0 | 0.019 |
| SPEC | 1 | 0.713 | 0.713 | 0.981 | 0.917 | 25 | 11 | 4 | 0.019 |
| SPEC | 2 | 0.463 | 0.463 | 0.917 | 0.813 | 49 | 24 | 9 | 0.083 |
| SPEC | 5 | 0.120 | 0.120 | 0.648 | 0.490 | 86 | 67 | 10 | 0.352 |
| tolerance | 1 | 0.907 | 0.907 | 0.981 | 0.956 | 3 | 8 | 0 | 0.019 |
| tolerance | 2 | 0.898 | 0.898 | 0.981 | 0.952 | 4 | 8 | 0 | 0.019 |
| tolerance | 5 | 0.722 | 0.713 | 0.991 | 0.869 | 28 | 14 | 4 | 0.009 |

Every case is re-generated at the stated σ (Test F is not held at 5 %), so the σ = 0 row differs from the development-set results (`results/v2/dev/`, exact match 0.889), which mix σ ∈ {0, 1, 2, 5}. The σ = 0 rows of the two models are identical, as they must be.

By test at σ = 1 % (`dev_by_test.csv`): under the SPEC model, normal operation (A) falls to 0.70, single faults (B) to 0.81 and ambiguous cases (D) to 0.50; under the tolerance model A stays 1.00 and B 0.98. At σ = 5 % the SPEC model gives 0 on A, G and H.

Under the SPEC model the inconsistent-observations rate reaches 35 % at σ = 5 %, because noise breaks the coupled relations the consistency check relies on (for example, the power residual and the speed symptoms). At σ = 1 % the speed channel alone (62 % of readings outside its band) produces speed-offset symptoms and false governor (F_G) diagnoses.

## 5. Engineering rationale, advantages and limitations

| | SPEC model | Tolerance model |
|---|---|---|
| Rationale | Simple; a common way to express noise | Noise relative to each variable's acceptance band; σ means the same for every channel |
| Advantages | Literal to the SPEC; easy to state | Comparable noise across channels; σ varies the stress on the reasoning uniformly; avoids the Celsius-zero and zero-reference problems |
| Limitations | Not a sensor model: 1 % of speed (30 rpm) is far beyond any speed pickup's error, while variables near zero get almost no noise. Depends on the zero of interval scales. At σ ≥ 1 % the results measure noise artefacts more than reasoning | Also not a sensor model: real accuracy depends on the instrument, not on the alarm band. The factor 10 is a design choice (σ = 5 ↔ s = 0.5 H). Deviates from SPEC 5.2, so it must be declared |
| Physical realism at σ = 1–2 % | Unrealistic for speed and efficiency; realistic or optimistic for some others | Plausible order of magnitude for most channels (e.g. T_b 1–2 K, P_o 0.02–0.04 bar, N_r 1.5–3 rpm) |

Neither model has been validated against instrument specifications or plant data. A third option, noise from instrument accuracy classes (for example a percentage of span per transmitter type, or the manufacturer's accuracy for speed pickups), would be the most defensible physically, but needs sources that the literature review has not yet provided.

## 6. Implications

**For the locked dataset.** `cases_locked.pl` was generated with the tolerance model (σ ∈ {0, 1, 2} by case, σ = 5 for Test F). Adopting the SPEC model would require regenerating the locked set (and the development set), re-tuning nothing, rerunning every experiment, and recording the change in `CHANGELOG.md`. The current locked-set results would then be superseded. Under the SPEC model at σ ∈ {0, 1, 2}, the development-set evidence above suggests the evaluation would be dominated by noise-induced speed, efficiency and inlet symptoms.

**For the sensitivity experiments.** `results/sensitivity.csv` and `results/v2/sensitivity.csv` vary σ under the tolerance model; their σ axis means "fraction of the normal half-band", not "percentage of the reference value". The report must state this. A SPEC-model sensitivity axis would show a much steeper decline (on the development plants, macro-F1 0.965 → 0.490 from σ 0 to 5).

**For the report.** Whatever model is adopted, the report must define σ precisely, give the formula, and say that noise is synthetic and not derived from instrument specifications.

## 7. Recommendation

**Keep the tolerance-scaled model for the locked evaluation**, and declare it explicitly as a deviation from SPEC 5.2, with the formula, the H_V table and the development-set evidence above. Reasons:
1. The purpose of the noisy and sensitivity tests is to stress the *reasoning* with comparable perturbations. The SPEC model perturbs a few channels far beyond plausible sensor error and leaves others noise-free, so its results mostly measure the choice of reference values.
2. It is dimensionally cleaner (no dependence on the Celsius zero, no degenerate zero-reference channels).
3. Keeping it preserves the locked set and all results.

Additionally, report the SPEC-model development-set comparison (§4) as a robustness or stress result, so the reader can see the effect of the literal specification. Do not present either model as a sensor-accuracy model.

**Decision (approved 2026-12-14):** the tolerance-scaled model is retained and documented as deviation D-01 (`docs/SPEC_DEVIATION_REGISTER.md`; dictionary 8.17). It is adopted for the reasons in §5 and §7 (comparable perturbation relative to operating tolerances, dimensional behaviour, preservation of the locked set), not because of the higher scores it gives. σ denotes a synthetic perturbation relative to operating tolerances, not a validated industrial sensor measurement-error percentage, and results at a given σ express robustness to that perturbation, not field performance. The development and locked data sets are not regenerated.
