:- use_module('../src/case_db').
:- use_module('../src/symptoms').
:- use_module('../src/signatures').
:- use_module('../src/ontology').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_s :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

st(Obs, S, St) :-
    st(full_load, Obs, [], S, St).
st(Regime, Obs, Flags, S, St) :-
    make_case(t_sym, Regime, Obs, Flags),
    symptom(t_sym, S, St).

:- begin_tests(symptoms, [setup(load_handmade_s)]).

test(count) :-
    findall(S, symptom_name(S), Ss), length(Ss, 28), sort(Ss, U), length(U, 28).

% The symptom names and the signature table agree in both directions.
test(signatures_known) :-
    forall(role(_, S, _), symptom_name(S)),
    forall(excludes(_, S), symptom_name(S)),
    forall(( mechanism(_, _, Ss), member(S, Ss) ), symptom_name(S)),
    forall(symptom_name(S), role(_, S, _)).

test(design_point_all_absent) :-
    forall(symptom_name(S), symptom(hm_00, S, absent)).

test(empty_case_never_absent) :-
    forall(symptom(hm_empty, _, St), St == unknown).

% Band edges through the symptom layer (T_b: 95 / 105 / 115).
test(edges_t_b) :-
    st([t_b=95], bearing_temp_high, absent),
    st([t_b=95.0001], bearing_temp_high, borderline),
    st([t_b=105], bearing_temp_high, borderline),
    st([t_b=105.0001], bearing_temp_high, present(warn)),
    st([t_b=115], bearing_temp_high, present(warn)),
    st([t_b=115.0001], bearing_temp_high, present(severe)).

test(threshold_scale) :-
    make_case(t_sym, full_load, [t_b=106], []),
    symptom(t_sym, bearing_temp_high, [], present(warn)),
    symptom(t_sym, bearing_temp_high, [threshold_scale(1.2)], borderline).

% Missing is not false.
test(missing_variable_unknown) :-
    st([t_b=missing], bearing_temp_high, unknown).
test(missing_indicator_input_unknown) :-
    st([m_s=missing], valve_flow_residual_high, unknown),
    st([m_s=missing], stage_pressure_residual_high, unknown).
test(not_computable_unknown) :-                 % 8.5 MPa is outside the steam tables
    make_case(t_sym, full_load, [p_in=85], []),
    symptom_detail(t_sym, low_superheat, [], unknown, detail(_, _, Notes)),
    memberchk(not_computable(superheat), Notes).

test(missing_flags_unknown) :-
    make_case(t_sym, full_load, [], [drain_alarm=missing, frozen_vars=missing, trip_cmd=missing]),
    symptom(t_sym, drain_alarm, unknown),
    symptom(t_sym, frozen, unknown),
    symptom(t_sym, trip_not_effective, unknown).
test(flag_values) :-
    st(full_load, [], [drain_alarm=true], drain_alarm, present(warn)),
    st(full_load, [], [frozen_vars=[a_rms]], frozen, present(warn)).

% Dictionary 4.8: steady-only symptoms are not evaluated outside part and full load.
steady_only_symptom(S) :-
    member(S, [speed_offset, speed_hunting, power_residual_high, valve_flow_residual_high,
               efficiency_drop, stage_pressure_residual_high, stage_pressure_residual_low]).

test(not_evaluated, [nondet, forall(( member(R, [startup, shutdown, trip_test]), steady_only_symptom(S) ))]) :-
    make_case(t_sym, R, [], []),
    \+ symptom(t_sym, S, _),
    not_evaluated(t_sym, S, regime(R)).
test(evaluated_in_steady, [forall(( member(R, [part_load, full_load]), steady_only_symptom(S) ))]) :-
    make_case(t_sym, R, [], []),
    symptom(t_sym, S, _),
    \+ not_evaluated(t_sym, S, _).
test(speed_offset_above_limit, [nondet]) :-
    make_case(t_sym, full_load, [n_r=3200], []),
    \+ symptom(t_sym, speed_offset, _),
    not_evaluated(t_sym, speed_offset, speed_above(_)),
    symptom(t_sym, overspeed, present(warn)).
test(speed_offset_missing_speed) :-
    st([n_r=missing], speed_offset, unknown).
test(speed_offset_present) :-
    st([n_r=3040], speed_offset, present(warn)).

% An unrecognised regime: steady-only symptoms are not evaluated, the rest are.
test(unrecognised_regime) :-
    make_case(t_sym, commissioning, [n_r=3200], []),
    symptom(t_sym, overspeed, present(warn)),
    \+ symptom(t_sym, speed_hunting, _).

% Composite OR (dictionary 4.9).
test(composite) :-
    st([p_in=54], inlet_out_of_range, present(warn)),
    st([p_in=64], inlet_out_of_range, borderline),
    st([p_in=missing], inlet_out_of_range, unknown),
    st([p_in=missing, t_in=440], inlet_out_of_range, present(severe)),
    st([p_in=54, t_in=440], inlet_out_of_range, present(severe)).

% Vibration order windows (dictionary 4.9).
test(order_1x) :-
    st([v_rms=5, v_rms_2=5, f_v=1.0], vibration_high_1x_2x, present(warn)),
    st([v_rms=5, v_rms_2=5, f_v=1.0], subsync_whirl, absent).
test(order_2x) :-
    st([v_rms=8, v_rms_2=8, f_v=2.0], vibration_high_1x_2x, present(severe)).
test(order_whirl) :-
    st([v_rms=5, v_rms_2=5, f_v=0.45], subsync_whirl, present(warn)),
    st([v_rms=5, v_rms_2=5, f_v=0.45], vibration_high_1x_2x, absent).
test(order_other) :-
    st([v_rms=5, v_rms_2=5, f_v=3.0], vibration_high_1x_2x, absent),
    st([v_rms=5, v_rms_2=5, f_v=3.0], subsync_whirl, absent).
test(order_missing) :-
    st([v_rms=5, v_rms_2=5, f_v=missing], vibration_high_1x_2x, unknown),
    st([f_v=missing], vibration_high_1x_2x, absent),
    st([v_rms=missing], vibration_high_1x_2x, unknown).

% r_P1 high and low are separate symptoms.
test(stage_residual_sides) :-
    st([p_1=39.06], stage_pressure_residual_low, present(warn)),
    st([p_1=39.06], stage_pressure_residual_high, absent),
    st([p_1=44.94], stage_pressure_residual_high, present(warn)),
    st([p_1=44.94], stage_pressure_residual_low, absent).

test(gland_two_sided) :-
    st([p_gl=45], gland_pressure_abnormal, present(warn)),
    st([p_gl=3], gland_pressure_abnormal, present(warn)),
    st([p_gl=1], gland_pressure_abnormal, present(severe)).

test(trip_not_effective) :-
    st(full_load, [x_v=80], [trip_cmd=true], trip_not_effective, present(severe)),
    st(full_load, [x_v=1], [trip_cmd=true], trip_not_effective, absent),
    st(full_load, [x_v=80], [trip_cmd=false], trip_not_effective, absent),
    st(full_load, [x_v=missing], [trip_cmd=true], trip_not_effective, unknown).

test(impossible_value) :-
    st([f_v=25], impossible_value, present(warn)),
    st([t_l_out=40], impossible_value, present(warn)),
    st([t_l_out=43.5], impossible_value, absent).
test(impossible_value_empty_unknown) :-
    symptom(hm_empty, impossible_value, unknown).

test(coverage_missing) :-
    make_case(t_sym, full_load, [w_oil=missing, p_gl=missing], []),
    effective_coverage(t_sym, [], K, M, S),
    K =:= 21 / 23, M == [w_oil, p_gl], S == [].
test(coverage_suspect) :-
    make_case(t_sym, full_load, [], [frozen_vars=[t_b, a_rms]]),
    effective_coverage(t_sym, [], K, [], S),
    K =:= 21 / 23, S == [a_rms, t_b],
    effective_coverage(t_sym, [defaults(off)], K1, [], []),
    K1 =:= 1.

:- end_tests(symptoms).
