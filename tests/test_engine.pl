:- use_module('../src/case_db').
:- use_module('../src/engine').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_e :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

ded(C, Opts, St, Ds, Rk, T) :-
    diagnose(C, config([deductive], [evidence(off)|Opts]), result(C, St, Ds, Rk, T, _)).

has_step(T, Kind) :-
    memberchk(step(Kind, _), T).

:- begin_tests(engine, [setup(load_handmade_e)]).

test(design_point_normal) :-
    ded(hm_00, [], normal, [[fn_normal]], [_-[fn_normal]], _).

% Missing data never gives normal.
test(all_missing_insufficient) :-
    ded(hm_empty, [], insufficient_evidence, [], [], T),
    memberchk(step(missing, M), T), length(M, 23).

% Coverage gate: 4 missing core variables (kappa 0.83) still normal, 5 (0.78) not.
test(coverage_gate) :-
    make_case(t_eng, full_load, [w_oil=missing, p_gl=missing, z_ax=missing, dt_case=missing], []),
    ded(t_eng, [], normal, _, _, _),
    make_case(t_eng, full_load, [w_oil=missing, p_gl=missing, z_ax=missing, dt_case=missing,
                                 a_rms=missing], []),
    ded(t_eng, [], insufficient_evidence, [], _, T),
    memberchk(step(coverage, kappa(K, _, _)), T), K < 0.8,
    ded(t_eng, [coverage_min(0.75)], normal, _, _, _).

% Suspect sensors count against coverage.
test(coverage_suspect) :-
    make_case(t_eng, full_load, [w_oil=missing, p_gl=missing, z_ax=missing, dt_case=missing], []),
    ded(t_eng, [], normal, _, _, _),
    make_case(t_eng, full_load, [w_oil=missing, p_gl=missing, z_ax=missing, dt_case=missing],
              [frozen_vars=[a_rms]]),
    ded(t_eng, [], St, _, _, _),
    St \== normal.

test(single_fault) :-
    make_case(t_eng, full_load, [t_b=110], []),
    ded(t_eng, [], diagnosed, [[fb_bearing]], [unscored-[fb_bearing]], T),
    memberchk(step(rule_fired, rule(m_fb_thermal, fb_bearing, _)), T),
    memberchk(step(conclusion, conclusion(diagnosed, [[fb_bearing]], ambiguous(false))), T).

test(two_mechanisms_one_candidate) :-
    make_case(t_eng, full_load, [p_o=0.9, t_l_in=55, t_l_out=70], []),
    ded(t_eng, [], diagnosed, [[fl_lubrication]], _, T),
    findall(R, member(step(rule_fired, rule(R, _, _)), T), Rs),
    msort(Rs, [m_fl_cooling, m_fl_pressure]).

% Two faults fire with equal rank: both kept, tie flagged, never one picked silently.
test(tie_flagged) :-
    make_case(t_eng, full_load, [t_b=110, p_ex=18], []),
    ded(t_eng, [], diagnosed, [[fb_bearing], [fc_condenser]], [_, _], T),
    memberchk(step(conclusion, conclusion(_, _, ambiguous(true))), T).

% Safety severity ranks first; single-fault mode then returns the top candidate.
test(safety_first) :-
    make_case(t_eng, full_load, [p_o=0.6, p_ex=18], []),
    ded(t_eng, [], diagnosed, [[fl_lubrication]], [_-[fl_lubrication], _-[fc_condenser]], T),
    memberchk(step(conclusion, conclusion(_, _, ambiguous(false))), T).

% Single-fault mode with a tied top group keeps the whole group and only it.
test(single_fault_mode_tied_top) :-
    make_case(t_eng, full_load, [p_o=0.6, dt_case=50, p_ex=18], []),
    ded(t_eng, [multi_fault(off)], diagnosed, [[fd_water_induction], [fl_lubrication]], [_, _, _-[fc_condenser]], T),
    memberchk(step(conclusion, conclusion(_, _, ambiguous(true))), T).

% A present symptom that no rule explains is not normal.
test(unexplained_present) :-
    make_case(t_eng, full_load, [t_ex=60], []),
    ded(t_eng, [], insufficient_evidence, [], [], T),
    memberchk(step(unexplained, [exhaust_temp_high]), T),
    diagnose(t_eng, config([deductive, abductive, consistency], []), result(_, inconsistent_observations, [], [], _, [])).

test(no_modes_not_normal) :-
    make_case(t_eng, full_load, [t_b=110], []),
    diagnose(t_eng, config([], []), result(_, insufficient_evidence, [], [], _, [])).

test(plan_only_when_diagnosed) :-
    ded(hm_00, [], normal, _, _, _),
    diagnose(hm_00, config([deductive], []), result(_, _, _, _, _, [])),
    make_case(t_eng, full_load, [t_b=110], []),
    diagnose(t_eng, config([deductive], []), result(_, diagnosed, _, _, _, [_, _])).

% Full system: deductive singletons that leave a symptom unexplained are rejected.
test(full_system_multi_fault) :-
    make_case(t_eng, full_load, [p_o=0.9, p_ex=18], []),
    diagnose(t_eng, config([deductive], [evidence(off)]), result(_, _, [_, _], _, _, _)),
    diagnose(t_eng, config([deductive, abductive], []), result(_, _, D2, _, _, _)),
    D2 == [[fc_condenser], [fl_lubrication]],
    diagnose(t_eng, config([deductive, abductive, consistency], []), result(_, diagnosed, D3, _, T, _)),
    D3 == [[fc_condenser, fl_lubrication]],
    memberchk(step(consistency, consistency(_, rejected(Rs))), T),
    length(Rs, 2).

% Ablation of defaults: d3 during startup.
test(defaults_ablation) :-
    make_case(t_eng, startup, [p_ex=18], [vacuum_established=false]),
    ded(t_eng, [], normal, _, _, T),
    memberchk(step(default, exception(d3, vacuum_not_established)), T),
    ded(t_eng, [defaults(off)], diagnosed, [[fc_condenser]], _, T2),
    memberchk(step(default, off), T2).

test(instrument_fault_and_kept_severe) :-
    make_case(t_eng, full_load, [t_b=120], [frozen_vars=[t_b]]),
    ded(t_eng, [], diagnosed, Ds, _, T),
    msort(Ds, [[fb_bearing], [fi_instrument]]),
    memberchk(step(sensor_check, suspect(t_b, frozen)), T),
    memberchk(step(default, severe_kept(d5, bearing_temp_high)), T).

test(trip_test_trace) :-
    make_case(t_eng, trip_test, [n_r=3300, x_v=1], [trip_cmd=true]),
    ded(t_eng, [], normal, _, _, T),
    memberchk(step(trip_test, pass), T),
    memberchk(step(symptom, not_evaluated(speed_hunting, regime(trip_test))), T).

test(failed_trip_diagnosed) :-
    make_case(t_eng, trip_test, [n_r=3300, x_v=30], [trip_cmd=true]),
    ded(t_eng, [], diagnosed, [[fo_overspeed]], _, T),
    memberchk(step(trip_test, fail), T).

test(trace_steps) :-
    make_case(t_eng, full_load, [t_b=110], []),
    ded(t_eng, [], _, _, _, T),
    forall(member(K, [observations, missing, sensor_check, indicator, symptom, default,
                      rule_fired, coverage, conclusion]),
           has_step(T, K)),
    forall(member(S, T), functor(S, step, 2)).

test(explain_off) :-
    ded(hm_00, [explain(off)], normal, _, _, []).

test(deterministic, [true(N == 1)]) :-
    make_case(t_eng, full_load, [t_b=110, p_ex=18], []),
    aggregate_all(count, diagnose(t_eng, config([deductive], []), _), N).

test(bad_mode, [throws(error(domain_error(diagnosis_mode, magic), _))]) :-
    diagnose(hm_00, config([magic], []), _).
test(bad_option, [throws(error(domain_error(diagnose_option, threshold_scale(-1)), _))]) :-
    diagnose(hm_00, config([deductive], [threshold_scale(-1)]), _).
test(unknown_case, [throws(error(existence_error(case, no_such_case), _))]) :-
    diagnose(no_such_case, config([deductive], []), _).

:- end_tests(engine).
