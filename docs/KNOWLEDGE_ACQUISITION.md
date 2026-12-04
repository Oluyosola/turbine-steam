# Knowledge acquisition

How the knowledge in the system was obtained, represented and checked.

## Sources

| Kind | What | Where it is recorded |
|---|---|---|
| Standards (S) | Vibration zones (ISO 20816-3), trip speed (API 612 / ISO 10437) | `ENGINEERING_DICTIONARY.md` §4.1, `thresholds.pl` (status `s`) |
| Literature (L) | Water induction, oil condition, deposits, first-stage pressure, oil whirl, steam properties | dictionary §4.1 (status `l` where planned, `a` until the source is read); shortlist in `docs/literature/` |
| Engineering assumptions (A) | Reference machine (§1), most alarm and trip limits, the valve characteristic, the defaults' parameters | dictionary §1, §4; every row of `thresholds.pl` carries its status |
| Physics | Thermodynamic and flow equations (eqs. 1–15, 44–51), IAPWS-IF97 table values | dictionary §5; `indicators.pl`, `steam_props.pl` |
| Diagnostic theory | Deductive rules, parsimonious covering, consistency-based diagnosis, defaults | SPEC §4, dictionary §5.7, §6.3 |

No value comes from a real plant. The report must keep A values labelled as assumptions.

## Elicitation and structuring

1. **Fault taxonomy** (dictionary §2): 12 fault classes plus normal operation, each tied to one component, with typical mechanisms and the evidence that discriminates it.
2. **Variables and indicators** (§3, §5): which measurements exist on a condensing industrial turbine, and which derived indicators turn them into deviations (relative deviations, residuals, the analytical-redundancy checks).
3. **Bands** (§4.0): every indicator has a normal edge, a warn limit and a severe limit. The band between normal and warn (`borderline`) gives watch items without raising an alarm.
4. **Mechanism groups** (§6.1): each fault is diagnosed by any one complete group of primary symptoms. One group means one Horn clause, so the rule base reads directly from the table (`docs/RULES.md`).
5. **Supporting symptoms and exclusions** (§6.2): the M / s / x matrix gives the causal model (abduction, consistency, evidence) and the arguments against a fault.
6. **Context** (§4.8, §4.10): regime applicability, and defaults with exceptions for start-up, shutdown and the trip test, under the safety rule that a severe symptom is never suppressed.
7. **Maintenance knowledge** (`planner.pl`): for each class, an inspect/confirm and a correct action, with prerequisites (permits, isolations), safety constraints and verification readings.

## Verification and validation

- **Consistency of the knowledge base**: tests check that the symptom names, the signature table and the rule clauses agree (`test_rules:clauses_match_mechanisms`, `test_symptoms:signatures_known`), that every limit row is ordered and the bands meet without gaps (`test_thresholds`), and that every class has a mechanism and two actions.
- **Worked cases**: 12 handmade cases (`data/cases_handmade.pl`) cover normal operation, the defaults, single faults, an exclusion conflict, two simultaneous faults, missing data, conflicting sensors and ambiguity. Each has an expected answer in `test_end_to_end.pl`.
- **Development set**: 108 generated cases were used to find errors in the knowledge and the data design before locking. Changes found this way are in dictionary §8.17–8.19, with the evidence for each.
- **Locked test set**: 300 cases, generated once and checksummed. Results are in `results/`; changes after locking are in `docs/CHANGELOG.md`.

## Known limits of the knowledge

- Several symptoms are shared between faults (for example a hot bearing for F_B, F_L and F_R). With subset-minimal abduction, a single fault that causes all the symptoms of a pair is preferred to the pair. Pairs are recovered only when a symptom that only one of them explains is present (Test C).
- The valve-flow model (eq. 13) is a normalised liquid-sizing proxy, not compressible-flow sizing.
- A vibration at an order outside the 1X, 2X and whirl windows is outside the knowledge base (dictionary §4.9).
- Missing data can hide a fault while coverage stays above the gate (dictionary 8.15).
