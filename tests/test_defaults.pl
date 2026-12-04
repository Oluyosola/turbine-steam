:- use_module('../src/case_db').
:- use_module('../src/symptoms').
:- use_module('../src/defaults').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_d :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

:- begin_tests(defaults, [setup(load_handmade_d)]).

test(design_point_no_exception) :-
    forall(default_rule(Id, _), normally(Id, hm_00)),
    \+ default_exception(_, hm_00, _).

% d2: critical-speed band during startup and shutdown.
test(d2_transient, [forall(member(R, [startup, shutdown]))]) :-
    make_case(t_def, R, [n_r=1800, v_rms=5, v_rms_2=5, f_v=1.0], []),
    symptom_detail(t_def, vibration_high_1x_2x, [], transient, detail(_, _, Notes)),
    memberchk(exception(d2, critical_speed_band(1800)), Notes).
test(d2_whirl_transient) :-
    make_case(t_def, startup, [n_r=2000, v_rms=5, v_rms_2=5, f_v=0.45], []),
    symptom(t_def, subsync_whirl, transient).
test(d2_never_suppresses_severe) :-
    make_case(t_def, startup, [n_r=1800, v_rms=8, v_rms_2=8, f_v=1.0], []),
    symptom_detail(t_def, vibration_high_1x_2x, [], present(severe), detail(_, _, Notes)),
    memberchk(severe_kept(d2, _), Notes).
test(d2_speed_missing_no_exception) :-
    make_case(t_def, startup, [n_r=missing, v_rms=5, v_rms_2=5, f_v=1.0], []),
    \+ default_exception(d2, t_def, _),
    symptom(t_def, vibration_high_1x_2x, present(warn)).
test(d2_outside_band) :-
    make_case(t_def, startup, [n_r=2500, v_rms=5, v_rms_2=5, f_v=1.0], []),
    symptom(t_def, vibration_high_1x_2x, present(warn)).
test(d2_wrong_regime) :-
    make_case(t_def, full_load, [n_r=1800, v_rms=5, v_rms_2=5, f_v=1.0], []),
    \+ default_exception(d2, t_def, _),
    symptom(t_def, vibration_high_1x_2x, present(warn)).
test(d2_defaults_off) :-
    make_case(t_def, startup, [n_r=1800, v_rms=5, v_rms_2=5, f_v=1.0], []),
    symptom(t_def, vibration_high_1x_2x, [defaults(off)], present(warn)).
test(d2_suspect_speed_no_exception) :-
    make_case(t_def, startup, [n_r=1800, v_rms=5, v_rms_2=5, f_v=1.0], [frozen_vars=[n_r]]),
    \+ default_exception(d2, t_def, _),
    symptom(t_def, vibration_high_1x_2x, present(warn)).

% d3: vacuum permissive during startup.
test(d3_expected) :-
    make_case(t_def, startup, [p_ex=18], [vacuum_established=false]),
    symptom(t_def, exhaust_pressure_high, expected).
test(d3_never_suppresses_severe) :-
    make_case(t_def, startup, [p_ex=30], [vacuum_established=false]),
    symptom(t_def, exhaust_pressure_high, present(severe)).
test(d3_flag_missing) :-
    make_case(t_def, startup, [p_ex=18], []),
    \+ default_exception(d3, t_def, _),
    symptom(t_def, exhaust_pressure_high, present(warn)).
test(d3_flag_true) :-
    make_case(t_def, startup, [p_ex=18], [vacuum_established=true]),
    symptom(t_def, exhaust_pressure_high, present(warn)).
test(d3_wrong_regime) :-
    make_case(t_def, part_load, [p_ex=18], [vacuum_established=false]),
    symptom(t_def, exhaust_pressure_high, present(warn)).

% d1 is reported only (references are always load-scaled).
test(d1) :-
    make_case(t_def, part_load, [], []),
    default_exception(d1, t_def, scaled_reference(part_load)),
    make_case(t_def, full_load, [], []),
    normally(d1, t_def).

% An unrecognised regime never triggers an exception.
test(unrecognised_regime_no_exception) :-
    make_case(t_def, unknown, [n_r=1800, p_ex=18, v_rms=5, v_rms_2=5], [vacuum_established=false]),
    \+ default_exception(_, t_def, _).

% Safety rule, checked on the predicate that does all the lowering: for every
% governed symptom, with its exception established, severe stays severe.
safety_case(d2, startup, [n_r=1800], []).
safety_case(d3, startup, [], [vacuum_established=false]).

test(safety_rule, [nondet, forall(governs(Id, S, Low))]) :-
    safety_case(Id, R, Obs, Flags),
    make_case(t_def, R, Obs, Flags),
    default_exception(Id, t_def, _),
    apply_exceptions(t_def, S, [], present(severe), St1, _), St1 == present(severe),
    apply_exceptions(t_def, S, [], present(warn), St2, _), St2 == Low,
    apply_exceptions(t_def, S, [], borderline, St3, _), St3 == borderline,
    apply_exceptions(t_def, S, [], absent, St4, _), St4 == absent.

% d5: sensor trust.
test(d5_frozen_warn_discounted) :-
    make_case(t_def, full_load, [t_b=110], [frozen_vars=[t_b]]),
    symptom_detail(t_def, bearing_temp_high, [], unknown, detail(_, _, Notes)),
    memberchk(discounted(d5, [t_b-frozen]), Notes),
    symptom(t_def, frozen, present(warn)).
test(d5_frozen_severe_kept) :-
    make_case(t_def, full_load, [t_b=120], [frozen_vars=[t_b]]),
    symptom_detail(t_def, bearing_temp_high, [], present(severe), detail(_, _, Notes)),
    memberchk(severe_kept(d5, _), Notes).
test(d5_defaults_off) :-
    make_case(t_def, full_load, [t_b=110], [frozen_vars=[t_b]]),
    symptom(t_def, bearing_temp_high, [defaults(off)], present(warn)).
test(d5_absent_reading_also_discounted) :-
    make_case(t_def, full_load, [], [frozen_vars=[t_b]]),
    symptom(t_def, bearing_temp_high, unknown).
test(d5_disagreement, [nondet]) :-
    make_case(t_def, full_load, [v_rms=5, v_rms_2=2, f_v=1.0], []),
    suspect_sensor(t_def, v_rms, disagreement(_)),
    symptom(t_def, sensor_disagreement, present(severe)),
    symptom(t_def, vibration_high_1x_2x, unknown).
test(d5_impossible, [nondet]) :-
    make_case(t_def, full_load, [f_v=25, v_rms=5, v_rms_2=5], []),
    suspect_sensor(t_def, f_v, impossible(25, 0-20)),
    symptom(t_def, impossible_value, present(warn)),
    symptom(t_def, vibration_high_1x_2x, unknown).
% Dictionary 8.2: an impossible value is not a measurement, even past the severe limit.
test(d5_impossible_discounted_at_any_level) :-
    make_case(t_def, full_load, [t_b=250], []),
    symptom(t_def, impossible_value, present(warn)),
    symptom(t_def, bearing_temp_high, unknown).
test(d5_implausible_oil, [nondet]) :-
    make_case(t_def, full_load, [t_l_out=40], []),
    suspect_sensor(t_def, t_l_out, implausible(_)),
    symptom(t_def, oil_temp_rise_high, unknown).
test(d5_power_residual) :-
    make_case(t_def, full_load, [p_sh=21], []),
    suspect_sensor(t_def, p_sh, power_residual(_)),
    symptom(t_def, power_residual_high, present(warn)).
test(d5_power_residual_steady_only) :-
    make_case(t_def, startup, [p_sh=21], []),
    \+ suspect_sensor(t_def, p_sh, _),
    \+ symptom(t_def, power_residual_high, _).

% Overspeed trip test (dictionary 4.4): pass, late trip, failed trip.
test(trip_test_pass) :-
    make_case(t_def, trip_test, [n_r=3300, x_v=1], [trip_cmd=true]),
    trip_test_outcome(t_def, pass),
    symptom(t_def, overspeed, absent),
    symptom(t_def, trip_not_effective, absent).
test(trip_test_late) :-
    make_case(t_def, trip_test, [n_r=3340, x_v=1], [trip_cmd=true]),
    trip_test_outcome(t_def, fail),
    symptom(t_def, overspeed, present(severe)).
test(trip_test_failed_trip) :-
    make_case(t_def, trip_test, [n_r=3300, x_v=30], [trip_cmd=true]),
    trip_test_outcome(t_def, fail),
    symptom(t_def, trip_not_effective, present(severe)).
test(trip_test_flag_missing) :-
    make_case(t_def, trip_test, [n_r=3300, x_v=1], [trip_cmd=missing]),
    trip_test_outcome(t_def, fail),
    symptom(t_def, trip_not_effective, unknown).
test(trip_test_only_stated) :-
    make_case(t_def, full_load, [n_r=3300, x_v=1], [trip_cmd=true]),
    \+ trip_test_outcome(t_def, _),
    symptom(t_def, overspeed, present(warn)).

:- end_tests(defaults).
