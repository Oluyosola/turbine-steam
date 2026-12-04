# User guide

How to enter observations, run the diagnosis, and read the explanations, scores and plans.

## Starting

```sh
swipl src/main.pl
```

This loads the system and every case file in `data/`. The queries below are typed at the `?-` prompt.

## Entering a case

A case is a set of facts (see `data/schema.md`). Put them in a file and load it, or assert them directly:

```prolog
?- load_cases('my_cases.pl').
```

Example file:

```prolog
case(my_01, full_load, [single]).
obs(my_01, t_b, 112).          % bearing metal temperature, degC
obs(my_01, p_o, 0.85).         % lube-oil header pressure, bar(g)
% ... one obs/3 per measured variable ...
flag(my_01, trip_cmd, false).
flag(my_01, drain_alarm, false).
flag(my_01, frozen_vars, []).
label(my_01, [fl_lubrication]).   % only needed for evaluation
expected_actions(my_01, []).
provenance(my_01, handmade('my example')).
```

Rules for entering data:
- Always state the regime. It is never inferred, and the defaults depend on it.
- Leave a variable out if it was not measured. Never enter 0 or −1 for "missing". A missing variable is `unknown`, never normal.
- Leave a flag out if its state is not known. A missing `drain_alarm` is `unknown`, not `false`.
- Units are those of `ENGINEERING_DICTIONARY.md` §3 (bar(a), kPa(a), degC, rpm, mm/s, and so on).

## Example queries

1. Full diagnosis, explanation and plan in one go (normal operation, part load):
   ```prolog
   ?- run_case(hm_01).
   ```
   The conclusion is normal operation, and the bearing temperature (98 °C) is listed as a **watch item**: borderline, not an alarm.

2. Short result with the ranking:
   ```prolog
   ?- diagnose(hm_05).
   Case hm_05: diagnosed
     conclusion: [[fl_lubrication]]
     ranked (relative confidence, not a probability):
       1.000  [fl_lubrication]
   ```

3. Bearing versus lubrication, explained step by step:
   ```prolog
   ?- explain(hm_05).
   ```
   The bearing is hot (112 °C), but the oil pressure is low (0.85 bar(g)). Low oil pressure is an *exclusion* for a bearing fault on its own (dictionary §6.2), so rule `m_fb_thermal` does not fire; rule `m_fl_pressure` fires for lubrication, which also explains the hot bearing.

4. The maintenance plan:
   ```prolog
   ?- plan(hm_05).
   ```
   Each item has a priority (`p1_immediate` … `p4_next_outage`), prerequisites (permits, isolations) and the readings that verify the repair. Every plan ends with the decision-support disclaimer.

5. One mode at a time (the ablation switch). Two simultaneous faults, deductive rules only:
   ```prolog
   ?- diagnose(hm_07, config([deductive], []), R).
   ```
   Each rule proposes one fault, so the deductive mode gives single-fault candidates. Add abduction and the consistency check:
   ```prolog
   ?- diagnose(hm_07, config([deductive, abductive, consistency], []), R).
   ```
   The joint set `[fc_condenser, fl_lubrication]` is the only candidate that explains every abnormal reading. The single faults are rejected in the trace (`step(consistency, …rejected…)`).

6. Missing data:
   ```prolog
   ?- run_case(hm_08).
   ```
   Six core variables are missing, so observation coverage κ = 0.74 is below 0.80. The answer is `insufficient_evidence`, not normal.

7. Conflicting sensors:
   ```prolog
   ?- run_case(hm_09).
   ```
   The two vibration probes disagree (eq. 50), so both are discounted and an instrumentation fault is diagnosed.

8. Start-up through the critical speed before vacuum (defaults):
   ```prolog
   ?- explain(hm_02).
   ```
   The vibration is `transient` (default d2) and the high exhaust pressure and temperature are `expected` (default d3). A **severe** level would never be lowered.

9. The SLD resolution trace of a rule:
   ```prolog
   ?- solve_traced(fault_rule(R, F, hm_05, S), 20, T), print_trace(T).
   ```

10. Options: `diagnose(C, config(Modes, Options), R)` with Modes ⊆ [`deductive`, `abductive`, `consistency`] and Options among `evidence(on|off)`, `defaults(on|off)`, `explain(on|off)`, `multi_fault(on|off)`, `threshold_scale(K)`, `coverage_min(Kappa)`, `max_faults(N)`, `weights(Primary, Supporting)`.

## Reading the result

`result(Case, Status, Diagnoses, Ranked, Trace, Plan)`:

| Status | Meaning |
|---|---|
| `diagnosed` | `Diagnoses` holds the conclusion: one fault set, or several tied ones (the explanation then says "ambiguous" and keeps them all) |
| `normal` | Nothing abnormal and enough variables observed (κ ≥ 0.80) |
| `insufficient_evidence` | Too few observations to say "normal", or an abnormal reading that no mode can attribute |
| `inconsistent_observations` | Abnormal readings that no fault set consistent with the other readings explains. Check the instruments |

Symptom statuses in the explanation: `present(warn)`, `present(severe)`, `borderline` (a watch item, never fires a rule), `absent`, `unknown` (missing or untrusted input), `transient` and `expected` (explained by the regime through a default), and *not evaluated* (does not apply in this regime).

**Scores.** The numbers in `Ranked` are **relative confidence**: a heuristic evidence score (eq. 31), normalised over the candidates of this case. They are **not probabilities**. They only order candidates that a logic mode has already derived.

**Plans.** Decision support only. Execute under the site's authorised procedures, permits and OEM instructions.
