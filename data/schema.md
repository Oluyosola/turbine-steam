# Case data schema

Mirrors SPEC §5.1. A case file contains only these facts (`case_db:load_cases/1` rejects anything else).

| Field | Fact | Notes |
|---|---|---|
| Case id and regime | `case(Id, Regime, Tags)` | `Id` = `dev_0001`, `lk_0001` or `hm_01`. `Regime` ∈ {`startup`, `part_load`, `full_load`, `shutdown`, `trip_test`}, always stated, never inferred. `Tags` ⊆ [`normal`, `single`, `multi`, `ambiguous`, `incomplete`, `noisy`, `conflicting`, `instrument`] |
| Observed variable | `obs(Id, Var, Value)` | One fact per observed variable, in the units of dictionary §3. **No fact means missing**; no sentinel values |
| Flag | `flag(Id, Name, Value)` | `trip_cmd`, `drain_alarm`, `vacuum_established` (`true`/`false`) and `frozen_vars` (a list). **No fact means unknown**, never false |
| Ground truth | `label(Id, Faults)` | Sorted list of fault classes, `[fn_normal]` for normal operation |
| Expected actions | `expected_actions(Id, ActionIds)` | Every action of the label's faults (`planner:actions_for/2`); `[]` for normal |
| Missingness and noise | `meta(Id, missing(Vars), noise(SigmaPct))` | Variables removed in Test E; noise level σ (dictionary 8.17) |
| Mechanisms | `meta(Id, mechanisms(Ms), test(T))` | Mechanism group injected for each fault (dictionary §6.1); test category `'A'`–`'H'` |
| Generation spec | `meta(Id, spec(Kind), break(B))` | The generator's case specification and any deliberate sensor break |
| Provenance | `provenance(Id, synthetic(Seed, 'gen-1.0'))` or `provenance(Id, handmade(Description))` | Every generated case is labelled synthetic |

Files: `cases_handmade.pl` (12 worked examples), `cases_dev.pl` (108 cases, seed 20261204, used for tuning), `cases_locked.pl` (300 cases, seed 91517, read-only, SHA-256 in `VERSION`). Both generated files come from `generator.pl`.
