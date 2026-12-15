:- module(indicators,
          [ indicator/3,
            indicator_inputs/2,
            indicator_eq/2,
            missing_inputs/3,
            reference_at/3,
            cv_rel/2,
            rel_dev/3,
            abs_dev/3,
            zscore/4,
            evidence_norm/3,
            coverage/3
          ]).

/** <module> Diagnostic indicators (equations of ENGINEERING_DICTIONARY.md section 5)

indicator(+Case, ?Name, -Value) succeeds when every input of the indicator is
observed and the equation can be evaluated. It fails otherwise; the symptom
layer then reports the status as unknown using missing_inputs/3. Failure here
never means "normal".

Units follow the dictionary: power in MW, enthalpy in kJ/kg, torque in N m.
*/

:- use_module(case_db).
:- use_module(thresholds).
:- use_module(steam_props).
:- use_module(numeric).
:- use_module(library(lists)).
:- use_module(library(apply)).

v(C, Var, X) :-
    obs(C, Var, X).

%! indicator_inputs(?Name, ?Vars) is nondet.
%  The observed variables an indicator depends on (transitively).
indicator_inputs(pressure_ratio,          [p_in, p_ex]).
indicator_inputs(h_in,                    [p_in, t_in]).
indicator_inputs(s_in,                    [p_in, t_in]).
indicator_inputs(h_ex_s,                  [p_in, t_in, p_ex]).
indicator_inputs(isentropic_drop,         [p_in, t_in, p_ex]).
indicator_inputs(enthalpy_drop,           [p_in, t_in, p_ex, eta_t]).
indicator_inputs(internal_power,          [p_in, t_in, p_ex, eta_t, m_s]).
indicator_inputs(omega,                   [n_r]).
indicator_inputs(torque,                  [p_sh, n_r]).
indicator_inputs(superheat,               [p_in, t_in]).
indicator_inputs(load_fraction,           [m_s]).
indicator_inputs(valve_fraction,          [x_v]).
indicator_inputs(expected_valve_flow,     [x_v, dp_v]).
indicator_inputs(valve_flow_residual,     [x_v, dp_v, m_s]).
indicator_inputs(speed_error,             [n_r]).
indicator_inputs(bearing_temp_dev,        [t_b]).
indicator_inputs(oil_pressure_dev,        [p_o]).
indicator_inputs(vibration_ratio,         [v_rms]).
indicator_inputs(oil_temp_rise,           [t_l_in, t_l_out]).
indicator_inputs(oil_pressure_abs_dev,    [p_o]).
indicator_inputs(efficiency_drop,         [eta_t]).
indicator_inputs(stage_pressure_residual, [p_1, m_s]).
indicator_inputs(power_residual,          [p_in, t_in, p_ex, eta_t, m_s, p_sh]).
indicator_inputs(vib_disagreement,        [v_rms, v_rms_2]).

%! indicator_eq(?Name, ?EqNo) is nondet.
%  Equation number in the dictionary, for the explanation trace.
indicator_eq(pressure_ratio,          1).
indicator_eq(h_in,                    steam_table).
indicator_eq(s_in,                    steam_table).
indicator_eq(h_ex_s,                  45).
indicator_eq(isentropic_drop,         3).
indicator_eq(enthalpy_drop,           7).
indicator_eq(internal_power,          2).
indicator_eq(omega,                   5).
indicator_eq(torque,                  6).
indicator_eq(superheat,               46).
indicator_eq(load_fraction,           44).
indicator_eq(valve_fraction,          14).
indicator_eq(expected_valve_flow,     13).
indicator_eq(valve_flow_residual,     15).
indicator_eq(speed_error,             18).
indicator_eq(bearing_temp_dev,        19).
indicator_eq(oil_pressure_dev,        20).
indicator_eq(vibration_ratio,         21).
indicator_eq(oil_temp_rise,           22).
indicator_eq(oil_pressure_abs_dev,    26).
indicator_eq(efficiency_drop,         49).
indicator_eq(stage_pressure_residual, 48).
indicator_eq(power_residual,          47).
indicator_eq(vib_disagreement,        50).

%! missing_inputs(+Case, +Name, -Missing) is det.
%  The inputs of indicator Name that the case does not observe.
%  Example: with no obs(c, t_in, _), missing_inputs(c, superheat, M) gives M = [t_in].
missing_inputs(C, Name, Missing) :-
    indicator_inputs(Name, Vars),
    exclude(observed(C), Vars, Missing).

observed(C, Var) :-
    v(C, Var, _).

%! indicator(+Case, ?Name, -Value) is nondet.
%  Value of a diagnostic indicator for Case. See the module comment.

% Eq. 1: pressure ratio, P_ex converted from kPa to bar. Defined only for an
% absolute exhaust pressure above zero; otherwise the indicator is unavailable
% (fails), as for every other indicator outside its domain. No value is
% substituted (Phase 1.1, AUD-06).
indicator(C, pressure_ratio, V) :-
    v(C, p_in, Pin), v(C, p_ex, Pex),
    Pex > 0,
    V is Pin / (Pex / 100).
% Inlet state from the superheated table (P in MPa = bar / 10).
indicator(C, h_in, H) :-
    v(C, p_in, Pin), v(C, t_in, Tin),
    P is Pin / 10,
    superheated(P, Tin, H, _).
indicator(C, s_in, S) :-
    v(C, p_in, Pin), v(C, t_in, Tin),
    P is Pin / 10,
    superheated(P, Tin, _, S).
% Eq. 45: isentropic exhaust enthalpy.
indicator(C, h_ex_s, H) :-
    indicator(C, s_in, S),
    v(C, p_ex, Pex),
    isentropic_exhaust_enthalpy(S, Pex, H, _).
% Denominator of eq. 3: isentropic enthalpy drop.
indicator(C, isentropic_drop, D) :-
    indicator(C, h_in, Hin),
    indicator(C, h_ex_s, Hs),
    D is Hin - Hs.
% Eq. 7 with eq. 3 used inversely: actual drop = eta_t (h_in - h_ex,s).
indicator(C, enthalpy_drop, D) :-
    indicator(C, isentropic_drop, Ds),
    v(C, eta_t, Eta),
    D is Eta * Ds.
% Eq. 2: internal power in MW (kg/s x kJ/kg = kW).
indicator(C, internal_power, W) :-
    v(C, m_s, M),
    indicator(C, enthalpy_drop, D),
    W is M * D / 1000.
% Eq. 5: angular speed in rad/s.
indicator(C, omega, W) :-
    v(C, n_r, N),
    W is 2 * pi * N / 60.
% Eqs. 4 and 6: torque in N m from measured shaft power. Fails at zero speed.
indicator(C, torque, T) :-
    v(C, p_sh, P),
    indicator(C, omega, W),
    W > 0,
    T is P * 1.0e6 / W.
% Eq. 46: superheat margin in K.
indicator(C, superheat, D) :-
    v(C, p_in, Pin), v(C, t_in, Tin),
    P is Pin / 10,
    tsat_high_pressure(P, Tsat),
    D is Tin - Tsat.
% Eq. 44: load fraction.
indicator(C, load_fraction, L) :-
    v(C, m_s, M),
    ref(m_s_rated, R),
    L is M / R.
% Eq. 14: valve fraction.
indicator(C, valve_fraction, F) :-
    v(C, x_v, X),
    F is X / 100.
% Eq. 13 (normalised proxy, dictionary 4.6).
indicator(C, expected_valve_flow, Q) :-
    indicator(C, valve_fraction, Phi),
    v(C, dp_v, Dp),
    Dp >= 0,
    cv_rel(Phi, Cv),
    ref(dp_v_design, Dp0),
    Q is Cv * sqrt(Dp / Dp0).
% Eq. 15: valve flow residual against the measured, normalised flow.
indicator(C, valve_flow_residual, R) :-
    indicator(C, expected_valve_flow, Q),
    indicator(C, load_fraction, L),
    L > 0,
    R is (Q - L) / L.
% Eq. 18: speed error.
indicator(C, speed_error, E) :-
    v(C, n_r, N),
    ref(n_ref, Nref),
    rel_dev(N, Nref, E).
% Eq. 19: bearing temperature deviation (Celsius scale, ranking only).
indicator(C, bearing_temp_dev, E) :-
    v(C, t_b, T),
    ref(t_b_ref, Tr),
    rel_dev(T, Tr, E).
% Eq. 20: oil pressure deviation.
indicator(C, oil_pressure_dev, E) :-
    v(C, p_o, P),
    ref(p_o_ref, Pr),
    rel_dev(P, Pr, E).
% Eq. 21: vibration ratio.
indicator(C, vibration_ratio, K) :-
    v(C, v_rms, V),
    ref(v_ref, Vr),
    K is V / Vr.
% Eq. 22: oil temperature rise.
indicator(C, oil_temp_rise, D) :-
    v(C, t_l_in, Ti), v(C, t_l_out, To),
    D is To - Ti.
% Eq. 26: absolute oil pressure deviation.
indicator(C, oil_pressure_abs_dev, D) :-
    v(C, p_o, P),
    ref(p_o_ref, Pr),
    abs_dev(P, Pr, D).
% Eq. 49: efficiency degradation.
indicator(C, efficiency_drop, D) :-
    v(C, eta_t, Eta),
    ref(eta_clean, E0),
    D is E0 - Eta.
% Eq. 48: first-stage pressure-to-flow residual.
indicator(C, stage_pressure_residual, R) :-
    v(C, p_1, P1), v(C, m_s, M),
    M > 0,
    ref(p1_per_flow_clean, K),
    R is (P1 / M) / K - 1.
% Eq. 47: power residual (analytical redundancy).
indicator(C, power_residual, R) :-
    v(C, p_sh, Psh),
    indicator(C, internal_power, W),
    ref(eta_m, Em),
    Pexp is Em * W,
    Pexp > 0,
    R is (Psh - Pexp) / Pexp.
% Eq. 50: redundant vibration-probe disagreement.
indicator(C, vib_disagreement, D) :-
    v(C, v_rms, V1), v(C, v_rms_2, V2),
    ref(epsilon, Eps),
    D is abs(V1 - V2) / max(V1, Eps).

%! cv_rel(+Phi, -CvRel) is semidet.
%  Valve characteristic, linear between the rows of valve_cv/2.
%  Example: cv_rel(0.8, C) gives C = 1.0.
cv_rel(Phi, Cv) :-
    findall(P-C, valve_cv(P, C), Pairs),
    interp_pairs(Pairs, Phi, Cv).

%! reference_at(+Lambda, ?Var, -Value) is nondet.
%  Regime references as functions of the load fraction (dictionary 4.5).
%  Example: reference_at(1.0, x_v, X) gives X = 80.0.
reference_at(L, m_s, V) :-
    ref(m_s_rated, R),
    V is R * L.
reference_at(L, p_1, V) :-
    reference_at(L, m_s, M),
    ref(p1_per_flow_clean, K),
    V is K * M.
reference_at(L, p_sh, V) :-
    ref(p_sh_rated, P),
    V is P * L.
reference_at(L, dp_v, V) :-
    ref(dp_v_design, D0), ref(dp_v_slope, K), ref(dp_v_min, Dmin),
    V is max(Dmin, D0 + K * (1 - L)).
reference_at(L, x_v, V) :-
    reference_at(L, dp_v, Dp),
    ref(dp_v_design, D0),
    Need is L / sqrt(Dp / D0),
    findall(P-C, valve_cv(P, C), Pairs),
    inverse_interp_pairs(Pairs, Need, Phi),
    V is 100 * Phi.

%! rel_dev(+X, +Xref, -R) is det.
%  Eq. 27: relative deviation (X - Xref) / Xref.
rel_dev(X, Xref, R) :-
    R is (X - Xref) / Xref.

%! abs_dev(+X, +Xref, -D) is det.
%  Eq. 29: |X - Xref| / max(|Xref|, epsilon).
abs_dev(X, Xref, D) :-
    ref(epsilon, Eps),
    D is abs(X - Xref) / max(abs(Xref), Eps).

%! zscore(+X, +Mu, +Sigma, -Z) is semidet.
%  Eq. 28. Fails if Sigma is not positive.
zscore(X, Mu, Sigma, Z) :-
    Sigma > 0,
    Z is (X - Mu) / Sigma.

%! evidence_norm(+D, +Dalarm, -E) is det.
%  Eq. 51: e = min(1, d / d_alarm), with d and d_alarm non-negative.
%  Example: evidence_norm(0.5, 1.0, E) gives E = 0.5.
evidence_norm(D, Dalarm, E) :-
    ref(epsilon, Eps),
    E is min(1.0, D / max(Dalarm, Eps)).

%! coverage(+Case, -Kappa, -Missing) is det.
%  Eq. 55: fraction of core variables observed, and the list of missing ones.
%  Suspect-sensor discounting is applied by the symptom layer.
coverage(C, Kappa, Missing) :-
    findall(V, core_variable(V), Core),
    exclude(observed(C), Core, Missing),
    length(Core, N),
    length(Missing, M),
    Kappa is (N - M) / N.
