:- module(symptoms,
          [ symptom/3,
            symptom/4,
            symptom_detail/5,
            symptom_name/1,
            symptom_keys/2,
            symptom_table/3,
            tab_status/3,
            tab_detail/3,
            sensor_symptom/1,
            applicable/2,
            not_evaluated/3,
            effective_coverage/5,
            trip_test_outcome/2
          ]).

/** <module> Qualitative symptom layer (SPEC 3.3, dictionary 4.0, 4.8, 4.9)

symptom(Case, Symptom, Status) turns indicators and flags into one of
  present(warn) | present(severe) | borderline | absent | unknown
and, after a d2 or d3 exception (defaults.pl), transient or expected.
transient and expected neither fire a rule nor refute a fault, as borderline.

- unknown: an input is missing, an indicator cannot be evaluated (e.g. outside
  the steam table), or an input comes from a suspect sensor (d5). A
  present(severe) reading from a suspect sensor is kept as present(severe),
  because no exception may suppress a severe symptom (SPEC 3.5); the detail
  records severe_kept(d5, ...). A physically impossible reading is not a
  measurement and is discounted at every level (dictionary 8.2).
- not evaluated: a symptom not applicable in the stated regime (dictionary
  4.8) has no solution here; not_evaluated/3 gives the reason for the trace.

The sensor-check symptoms (sensor_disagreement, power_residual_high,
impossible_value, frozen) read raw values. Discounting them would hide the
evidence that makes the sensor suspect.

Options (a list, [] for the defaults): defaults(on|off), threshold_scale(K).
*/

:- use_module(case_db).
:- use_module(ontology).
:- use_module(thresholds).
:- use_module(indicators).
:- use_module(defaults).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(option)).
:- use_module(library(pairs)).

%  banded(Symptom, Key, Dirs): status is the band of variable or indicator Key.
banded(valve_flow_residual_high,     valve_flow_residual,     [abs_high]).
banded(speed_hunting,                sigma_n,                 [high]).
banded(speed_offset,                 speed_error,             [abs_high]).
banded(bearing_temp_high,            t_b,                     [high]).
banded(oil_pressure_low,             p_o,                     [low]).
banded(oil_temp_high,                t_l_in,                  [high]).
banded(oil_temp_rise_high,           oil_temp_rise,           [high]).
banded(hf_accel_high,                a_rms,                   [high]).
banded(water_in_oil_high,            w_oil,                   [high]).
banded(gland_pressure_abnormal,      p_gl,                    [high, low]).
banded(exhaust_pressure_high,        p_ex,                    [high]).
banded(exhaust_temp_high,            t_ex,                    [high]).
banded(efficiency_drop,              efficiency_drop,         [high]).
banded(stage_pressure_residual_high, stage_pressure_residual, [high]).
banded(stage_pressure_residual_low,  stage_pressure_residual, [low]).
banded(axial_shift,                  z_ax,                    [abs_high]).
banded(low_superheat,                superheat,               [low]).
banded(casing_dt_high,               dt_case,                 [high]).
banded(overspeed,                    n_r,                     [high]).
banded(sensor_disagreement,          vib_disagreement,        [high]).
banded(power_residual_high,          power_residual,          [abs_high]).

%  composite(Symptom, Parts): OR of the bands of Parts (dictionary 4.9).
composite(inlet_out_of_range, [p_in-[high, low], t_in-[high, low]]).

%  order_symptom(Symptom, Windows): V_rms band gated by the vibration order.
order_symptom(vibration_high_1x_2x, [one_x, two_x]).
order_symptom(subsync_whirl,        [subsync]).

%  steady_only(Symptom): evaluated in part_load and full_load only (4.8).
steady_only(speed_offset).
steady_only(speed_hunting).
steady_only(power_residual_high).
steady_only(valve_flow_residual_high).
steady_only(efficiency_drop).
steady_only(stage_pressure_residual_high).
steady_only(stage_pressure_residual_low).

%! symptom_name(?S) is nondet.
%  The 28 symptoms of dictionary 6.2.
symptom_name(S) :- banded(S, _, _).
symptom_name(S) :- composite(S, _).
symptom_name(S) :- order_symptom(S, _).
symptom_name(drain_alarm).
symptom_name(frozen).
symptom_name(trip_not_effective).
symptom_name(impossible_value).

%! symptom_keys(?Symptom, ?KeyDirs) is nondet.
%  The variables or indicators a banded, composite or order symptom is judged
%  on, as Key-Dirs pairs. Used by evidence.pl and planner.pl.
%  Example: symptom_keys(gland_pressure_abnormal, K) gives K = [p_gl-[high, low]].
symptom_keys(S, [Key-Dirs]) :- banded(S, Key, Dirs).
symptom_keys(S, Parts)      :- composite(S, Parts).
symptom_keys(S, [v_rms-[high]]) :- order_symptom(S, _).

%! sensor_symptom(?S) is nondet.
%  Symptoms that test the sensors themselves and are never discounted.
sensor_symptom(sensor_disagreement).
sensor_symptom(power_residual_high).
sensor_symptom(impossible_value).
sensor_symptom(frozen).

%! applicable(?Symptom, +Regime) is nondet.
%  Symptom is evaluated in Regime (dictionary 4.8). Steady-only symptoms need
%  part_load or full_load; every other symptom applies in any stated regime.
applicable(S, R) :-
    steady_only(S),
    steady_regime(R).
applicable(S, R) :-
    symptom_name(S),
    \+ steady_only(S),                 % closed relation
    atom(R).

%  Case-dependent extra condition: speed_offset only up to 1.05 N_ref.
%  A missing N_r leaves the symptom evaluated (it is then unknown).
speed_offset_limit(L) :-
    ref(n_ref, N),
    L is 1.05 * N.

extra_condition_fails(C, speed_offset, speed_above(L)) :-
    obs(C, n_r, N),
    speed_offset_limit(L),
    N > L.

%! not_evaluated(+Case, ?Symptom, -Reason) is nondet.
%  Symptom is not evaluated for Case: Reason = regime(R), or speed_above(L)
%  for speed_offset above 1.05 N_ref.
%  Example: a startup case gives not_evaluated(C, speed_hunting, regime(startup)).
not_evaluated(C, S, regime(R)) :-
    regime_of(C, R),
    symptom_name(S),
    \+ applicable(S, R).               % applicable/2 is a closed table
not_evaluated(C, S, Reason) :-
    regime_of(C, R),
    symptom_name(S),
    applicable(S, R),
    extra_condition_fails(C, S, Reason).

evaluated(C, S, R) :-
    applicable(S, R),
    \+ extra_condition_fails(C, S, _). % decided by recorded observations only

%! symptom(+Case, ?Symptom, -Status) is nondet.
%  symptom/4 with the default options.
%  Example: symptom(hm_00, bearing_temp_high, S) gives S = absent.
symptom(C, S, St) :-
    symptom(C, S, [], St).

%! symptom(+Case, ?Symptom, +Opts, -Status) is nondet.
%  Status of Symptom for Case under Opts. No solution for a symptom that is
%  not evaluated in the case's regime.
symptom(C, S, Opts, St) :-
    symptom_detail(C, S, Opts, St, _).

%! symptom_detail(+Case, ?Symptom, +Opts, -Status, -Detail) is nondet.
%  As symptom/4, with Detail = detail(Value, Threshold, Notes):
%  Value      the number compared, flag(Name, V), or none if unknown;
%  Threshold  threshold(Key, Level, Limit, Source) from thresholds:band/7,
%             flag(Name), physical_range, or none;
%  Notes      missing(Vars), not_computable(Key), discounted(d5, Suspects),
%             severe_kept(d5, Suspects), exception(Id, Reason), severe_kept(Id, Reason).
symptom_detail(C, S, Opts, St, D) :-
    (   nonvar(S)
    ->  once(symptom_detail_(C, S, Opts, St0, D0)),   % CUT: green — at most one status per case and symptom (test_cuts.pl)
        St = St0, D = D0
    ;   symptom_detail_(C, S, Opts, St, D)
    ).

symptom_detail_(C, S, Opts, St, detail(V, T, Notes)) :-
    regime_of(C, R),
    symptom_name(S),
    evaluated(C, S, R),
    raw_status(C, S, R, Opts, St0, detail(V, T, N0)),
    apply_exceptions(C, S, Opts, St0, St, N1),
    append(N0, N1, Notes).

trust(S, raw)     :- sensor_symptom(S).
trust(S, trusted) :- \+ sensor_symptom(S).

%! raw_status(+C, +S, +R, +Opts, -Status, -Detail) is semidet.
%  Status before d2 and d3.
raw_status(C, S, R, Opts, St, D) :-
    banded(S, Key, Dirs),
    trust(S, Trust),
    key_status(C, Key, Dirs, R, Opts, Trust, St, D).
raw_status(C, S, R, Opts, St, D) :-
    composite(S, Parts),
    findall(St1-D1,
            ( member(Key-Dirs, Parts),
              key_status(C, Key, Dirs, R, Opts, trusted, St1, D1)
            ),
            Subs),
    combine_or(Subs, St, D).
raw_status(C, S, R, Opts, St, D) :-
    order_symptom(S, Windows),
    key_status(C, v_rms, [high], R, Opts, trusted, Vst, Vd),
    trusted_value(C, f_v, Opts, Fv),
    order_status(Windows, Vst, Vd, Fv, St, D).
raw_status(C, drain_alarm, _, _, St, detail(V, flag(drain_alarm), [])) :-
    flag_status(C, drain_alarm, St, V).
raw_status(C, frozen, _, _, St, detail(V, flag(frozen_vars), [])) :-
    flag_status(C, frozen_vars, St, V).
raw_status(C, trip_not_effective, _, Opts, St, D) :-
    trip_status(C, Opts, St, D).
raw_status(C, impossible_value, _, Opts, St, D) :-
    impossible_status(C, Opts, St, D).

%! key_status(+C, +Key, +Dirs, +R, +Opts, +Trust, -Status, -Detail) is det.
%  Band status of one variable or indicator, with the missing-input and d5 rules.
key_status(C, Key, Dirs, R, Opts, Trust, St, D) :-
    key_inputs(Key, Vars),
    missing(C, Vars, Missing),
    (   Missing \== []
    ->  St = unknown,
        D = detail(none, none, [missing(Missing)])
    ;   key_value(C, Key, X)
    ->  option(threshold_scale(K), Opts, 1.0),
        band(Key, Dirs, R, X, K, St0, Thr),
        discount(C, Trust, Vars, Opts, St0, St, Notes),
        D = detail(X, Thr, Notes)
    ;   St = unknown,
        D = detail(none, none, [not_computable(Key)])
    ).

key_inputs(Key, [Key]) :-
    variable(Key, _, _, _, _).
key_inputs(Key, Vars) :-
    indicator_inputs(Key, Vars).

key_value(C, Key, X) :-
    variable(Key, _, _, _, _),
    obs(C, Key, X).
key_value(C, Key, X) :-
    indicator_inputs(Key, _),
    indicator(C, Key, X).

missing(C, Vars, Missing) :-
    exclude(observed(C), Vars, Missing).

observed(C, V) :-
    obs(C, V, _).

%! discount(+C, +Trust, +Vars, +Opts, +St0, -St, -Notes) is det.
%  Default d5.
discount(_, raw, _, _, St, St, []).
discount(C, trusted, Vars, Opts, St0, St, Notes) :-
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
trusted_value(C, Var, Opts, V) :-
    (   obs(C, Var, X),
        suspects(C, [Var], Opts, [])
    ->  V = value(X)
    ;   V = none
    ).

%! combine_or(+Subs, -Status, -Detail) is det.
%  Dictionary 4.9, composite symptoms.
combine_or(Subs, St, D) :-
    (   member(present(_)-_, Subs)
    ->  worst_sub(Subs, St, D)
    ;   memberchk(unknown-D, Subs)
    ->  St = unknown
    ;   memberchk(borderline-D, Subs)
    ->  St = borderline
    ;   Subs = [absent-D|_],
        St = absent
    ).

worst_sub(Subs, St, D) :-
    findall(Rk-(S-Dt), ( member(S-Dt, Subs), status_rank(S, Rk) ), Ranked),
    max_member(_-(St-D), Ranked).

%! order_status(+Windows, +Vst, +Vd, +Fv, -Status, -Detail) is semidet.
%  Dictionary 4.9.
order_status(Windows, Vst, detail(X, T, N), value(F), Vst, detail(X, T, [order(F)|N])) :-
    in_window(Windows, F).
order_status(Windows, absent, D, Fv, absent, D) :-
    \+ ( Fv = value(F), in_window(Windows, F) ).
order_status(Windows, Vst, detail(X, T, N), value(F), absent, detail(X, T, [order_outside(F)|N])) :-
    Vst \== absent,
    \+ in_window(Windows, F).
order_status(_, Vst, detail(X, T, N), none, unknown, detail(X, T, [missing_or_suspect(f_v)|N])) :-
    Vst \== absent.

in_window(Windows, F) :-
    member(W, Windows),
    order_window(W, Lo, Hi),
    F >= Lo, F =< Hi.

%  flag_status(+C, +Flag, -Status, -Value): drain_alarm and frozen_vars (4.9).
flag_status(C, Flag, St, flag(Flag, V)) :-
    (   flag(C, Flag, V0)
    ->  V = V0,
        flag_value_status(V, St)
    ;   V = missing,
        St = unknown
    ).

flag_value_status(true,  present(warn)).
flag_value_status(false, absent).
flag_value_status([],    absent).
flag_value_status([_|_], present(warn)).

%  trip_status(+C, +Opts, -Status, -Detail): trip_not_effective (4.9).
trip_status(C, Opts, St, D) :-
    (   flag(C, trip_cmd, false)
    ->  St = absent,
        D = detail(flag(trip_cmd, false), flag(trip_cmd), [])
    ;   flag(C, trip_cmd, true)
    ->  ref(x_v_trip_closed, Lim),
        (   obs(C, x_v, X)
        ->  (   X > Lim -> St0 = present(severe), L = severe
            ;   St0 = absent, L = normal
            ),
            discount(C, trusted, [x_v], Opts, St0, St, Notes),
            D = detail(X, threshold(x_v, L, Lim, trip_valve_closed), Notes)
        ;   St = unknown,
            D = detail(none, none, [missing([x_v])])
        )
    ;   St = unknown,
        D = detail(none, none, [missing([trip_cmd])])
    ).

%  impossible_status(+C, +Opts, -Status, -Detail): impossible_value (4.3, 4.9).
%  unknown when no core variable is observed, so an empty case cannot pass the check.
impossible_status(C, Opts, St, detail(Bad, physical_range, [])) :-
    findall(V-R,
            ( suspect_sensor(C, V, Opts, R),
              memberchk(R, [impossible(_, _), implausible(_)])
            ),
            Bad0),
    sort(Bad0, Bad),
    (   Bad \== []
    ->  St = present(warn)
    ;   core_variable(V), obs(C, V, _)
    ->  St = absent
    ;   St = unknown
    ).

%! effective_coverage(+Case, +Opts, -Kappa, -Missing, -Suspect) is det.
%  Eq. 55 with suspect sensors discounted (dictionary 4.7): the fraction of
%  core variables that are observed and not suspect. Missing and Suspect list
%  the core variables left out. With defaults(off), Suspect = [].
%  Example: effective_coverage(hm_00, [], K, M, S) gives K = 1, M = [], S = [].
effective_coverage(C, Opts, Kappa, Missing, Suspect) :-
    findall(V, core_variable(V), Core),
    exclude(observed(C), Core, Missing),
    subtract(Core, Missing, Seen),
    suspects(C, Seen, Opts, Pairs),
    pairs_keys(Pairs, Keys),
    sort(Keys, Suspect),
    length(Core, N), length(Missing, M), length(Suspect, S),
    Kappa is (N - M - S) / N.

%! trip_test_outcome(+Case, -Outcome) is semidet.
%  For a case whose stated regime is trip_test: pass iff trip_cmd is true,
%  x_v =< 2 % and N_r =< 1.01 N_trip (dictionary 4.4); fail otherwise,
%  including when any of these is not recorded. Fails for other regimes.
trip_test_outcome(C, Outcome) :-
    regime_of(C, trip_test),
    (   flag(C, trip_cmd, true),
        obs(C, x_v, X), ref(x_v_trip_closed, XL), X =< XL,
        obs(C, n_r, N), ref(n_trip, NT), N =< 1.01 * NT
    ->  Outcome = pass
    ;   Outcome = fail
    ).

%! symptom_table(+Case, +Opts, -Table) is det.
%  Every evaluated symptom of Case, computed once: a list of
%  s(Symptom, Status, Detail). The abductive, consistency, evidence and
%  planning code read statuses from this table.
symptom_table(C, Opts, Table) :-
    findall(s(S, St, D), symptom_detail(C, S, Opts, St, D), Table).

%! tab_status(+Table, ?Symptom, ?Status) is nondet.
%  Status of Symptom in a table from symptom_table/3. No solution for a
%  symptom that was not evaluated.
tab_status(Table, S, St) :-
    member(s(S, St, _), Table).

%! tab_detail(+Table, ?Symptom, ?Detail) is nondet.
tab_detail(Table, S, D) :-
    member(s(S, _, D), Table).
