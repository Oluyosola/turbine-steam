:- use_module('../src/case_db').
:- use_module('../src/indicators').
:- use_module('../src/steam_props').
:- use_module('../src/thresholds').
:- use_module('../src/ontology').
:- use_module(library(plunit)).
:- use_module(library(lists)).

near(X, Y, Tol) :- abs(X - Y) =< Tol.

load_handmade :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

:- begin_tests(steam_props).

test(sat_table_point) :-
    sat_low_pressure(8, T, Hf, Hfg, Sf, Sfg),
    near(T, 41.51, 1e-9), near(Hf, 173.85, 1e-9), near(Hfg, 2403.1, 1e-9),
    near(Sf, 0.5925, 1e-9), near(Sfg, 7.6348, 1e-9).
test(sat_interpolated) :-
    sat_low_pressure(9, T, _, _, _, _),
    near(T, (41.51 + 45.81) / 2, 1e-9).
test(tsat_60bar) :-
    tsat_high_pressure(6.0, T), near(T, 275.59, 1e-9).
test(superheated_table_point) :-
    superheated(6.0, 450, H, S), near(H, 3302.9, 1e-9), near(S, 6.7219, 1e-9).
test(superheated_design_inlet) :-          % dictionary 5.10: h_in ~ 3374, s_in ~ 6.816
    superheated(6.0, 480, H, S),
    near(H, 3302.9 + 0.6 * (3423.1 - 3302.9), 1e-6),
    near(S, 6.7219 + 0.6 * (6.8826 - 6.7219), 1e-6).
test(superheated_bilinear) :-
    superheated(5.5, 450, H, _), near(H, (3317.2 + 3302.9) / 2, 1e-6).
test(outside_table_fails, [fail]) :-
    superheated(9.0, 480, _, _).
test(wet_check) :-
    isentropic_exhaust_enthalpy(6.81832, 8, H, X),
    near(X, (6.81832 - 0.5925) / 7.6348, 1e-9),
    near(H, 173.85 + X * 2403.1, 1e-9).
test(superheated_exhaust_fails, [fail]) :-   % x_s > 1 is outside the wet region
    isentropic_exhaust_enthalpy(9.0, 8, _, _).

:- end_tests(steam_props).

:- begin_tests(design_point, [setup(load_handmade)]).

% Dictionary 5.10 design-point check, recomputed from the table values.
test(inlet_enthalpy) :-
    indicator(hm_00, h_in, H), near(H, 3375.02, 0.01).
test(quality) :-
    indicator(hm_00, s_in, S),
    isentropic_exhaust_enthalpy(S, 8, _, X), near(X, 0.8155, 1e-3).
test(isentropic_drop) :-
    indicator(hm_00, isentropic_drop, D), near(D, 1241.5, 1.0).
test(actual_drop) :-
    indicator(hm_00, enthalpy_drop, D), near(D, 1042.9, 1.0).
test(internal_power) :-                     % ~25.0 MW
    indicator(hm_00, internal_power, W), near(W, 25.03, 0.05).
test(shaft_power_consistent) :-             % 0.97 x W within 0.1 % of 24.28 MW
    indicator(hm_00, power_residual, R), near(R, 0.0, 1e-3).
test(omega) :-
    indicator(hm_00, omega, W), near(W, 100 * pi, 1e-9).
test(torque) :-                             % ~77 kN m
    indicator(hm_00, torque, T), near(T, 24.28e6 / (100 * pi), 1e-6),
    near(T, 77286, 5).
test(pressure_ratio) :-
    indicator(hm_00, pressure_ratio, P), near(P, 750.0, 1e-9).
test(superheat) :-
    indicator(hm_00, superheat, D), near(D, 480 - 275.59, 1e-9).

:- end_tests(design_point).

:- begin_tests(indicators, [setup(load_handmade)]).

test(load_fraction) :-    indicator(hm_00, load_fraction, L), near(L, 1.0, 1e-12).
test(valve_fraction) :-   indicator(hm_00, valve_fraction, F), near(F, 0.8, 1e-12).
test(expected_flow) :-    indicator(hm_00, expected_valve_flow, Q), near(Q, 1.0, 1e-12).
test(valve_residual) :-   indicator(hm_00, valve_flow_residual, R), near(R, 0.0, 1e-12).
test(speed_error) :-      indicator(hm_00, speed_error, E), near(E, 0.0, 1e-12).
test(bearing_dev) :-      indicator(hm_00, bearing_temp_dev, E), near(E, 0.0, 1e-12).
test(oil_dev) :-          indicator(hm_00, oil_pressure_dev, E), near(E, 0.0, 1e-12).
test(vibration_ratio) :-  indicator(hm_00, vibration_ratio, K), near(K, 1.8 / 2.3, 1e-12).
test(oil_rise) :-         indicator(hm_00, oil_temp_rise, D), near(D, 15, 1e-12).
test(oil_abs_dev) :-      indicator(hm_00, oil_pressure_abs_dev, D), near(D, 0.0, 1e-12).
test(eff_drop) :-         indicator(hm_00, efficiency_drop, D), near(D, 0.0, 1e-12).
test(stage_residual) :-   indicator(hm_00, stage_pressure_residual, R), near(R, 0.0, 1e-12).
test(vib_disagreement) :- indicator(hm_00, vib_disagreement, D), near(D, 0.0, 1e-12).

test(rel_dev) :-   rel_dev(110, 100, R), near(R, 0.1, 1e-12).
test(abs_dev) :-   abs_dev(90, 100, D), near(D, 0.1, 1e-12).
test(abs_dev_zero_ref) :- abs_dev(1.0e-9, 0, D), near(D, 1.0, 1e-9).
test(zscore) :-    zscore(12, 10, 2, Z), near(Z, 1.0, 1e-12).
test(zscore_bad_sigma, [fail]) :- zscore(12, 10, 0, _).
test(evidence_capped) :- evidence_norm(3.0, 1.0, E), near(E, 1.0, 1e-12).
test(evidence_partial) :- evidence_norm(0.25, 1.0, E), near(E, 0.25, 1e-12).

% Missing inputs make the indicator fail, and missing_inputs/3 names them.
test(missing_fails, [fail]) :- indicator(hm_empty, superheat, _).
test(missing_named) :-
    missing_inputs(hm_empty, power_residual, M),
    M == [p_in, t_in, p_ex, eta_t, m_s, p_sh].
test(coverage_full) :-
    coverage(hm_00, K, M), near(K, 1.0, 1e-12), M == [].
test(coverage_empty) :-
    coverage(hm_empty, K, M), near(K, 0.0, 1e-12), length(M, 23).

% Every indicator has its inputs and equation number declared.
test(inputs_declared) :-
    forall(indicator_eq(N, _), indicator_inputs(N, _)),
    forall(indicator_inputs(N, _), indicator_eq(N, _)).

:- end_tests(indicators).

:- begin_tests(references).

% Check table of dictionary 4.5 (values computed independently in Prolog).
ref_row(1.05, 1.50, 95.8, 44.10, 25.49).
ref_row(1.00, 2.50, 80.0, 42.00, 24.28).
ref_row(0.80, 13.50, 36.8, 33.60, 19.42).
ref_row(0.60, 24.50, 22.9, 25.20, 14.57).
ref_row(0.40, 35.50, 13.3, 16.80, 9.71).
ref_row(0.08, 53.10, 2.2, 3.36, 1.94).

test(check_table, [forall(ref_row(L, Dp, Xv, P1, Psh))]) :-
    reference_at(L, dp_v, Dp1), near(Dp1, Dp, 0.005),
    reference_at(L, x_v, Xv1),  near(Xv1, Xv, 0.05),
    reference_at(L, p_1, P11),  near(P11, P1, 0.005),
    reference_at(L, p_sh, Ps1), near(Ps1, Psh, 0.005).
% At the reference opening, the valve characteristic predicts the measured flow.
test(zero_residual_at_reference, [forall(member(L, [1.05, 1.0, 0.8, 0.6, 0.4, 0.08]))]) :-
    reference_at(L, x_v, Xv), reference_at(L, dp_v, Dp),
    cv_rel(Xv / 100, Cv),
    Q is Cv * sqrt(Dp / 2.5),
    near(Q, L, 1e-9).
test(cv_monotone) :-
    findall(C, valve_cv(_, C), Cs), msort(Cs, Cs).

:- end_tests(references).
