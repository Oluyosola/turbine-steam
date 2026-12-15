:- use_module('../src/case_db').
:- use_module('../src/indicators').
:- use_module('../src/symptoms').
:- use_module('../src/engine').
:- use_module('../src/explain').
:- use_module('../src/ontology').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

/*  Phase 1.1, AUD-06: invalid or out-of-domain numerical measurements must
    not terminate the diagnosis, and must not be replaced by invented values.
*/

load_handmade_n :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

runs_cleanly(C) :-
    full_config(Full),
    forall(member(Cfg, [Full,
                        config([deductive], []),
                        config([abductive], []),
                        config([consistency], []),
                        config([deductive, abductive, consistency], [multi_fault(off)]),
                        config([deductive, abductive, consistency], [defaults(off), evidence(off)])]),
           ( diagnose(C, Cfg, R),
             with_output_to(string(_), print_explanation(R)) )).

:- begin_tests(numeric_domain, [setup(load_handmade_n)]).

% The reproduced audit case: P_ex = 0 raised evaluation_error(zero_divisor).
test(zero_exhaust_pressure_no_exception) :-
    make_case(t_nd, full_load, [p_ex=0], []),
    runs_cleanly(t_nd).

test(zero_exhaust_pressure_indicator_unavailable, [fail]) :-
    make_case(t_nd, full_load, [p_ex=0], []),
    indicator(t_nd, pressure_ratio, _).

test(negative_exhaust_pressure_indicator_unavailable, [fail]) :-
    make_case(t_nd, full_load, [p_ex= -3], []),
    indicator(t_nd, pressure_ratio, _).

% The invalid reading is reported as an instrument fault, not hidden.
test(zero_exhaust_pressure_is_instrument_evidence) :-
    make_case(t_nd, full_load, [p_ex=0], []),
    symptom(t_nd, impossible_value, present(_)),
    full_config(Cfg), diagnose(t_nd, Cfg, result(_, diagnosed, Ds, _, T, _)),
    Ds == [[fi_instrument]],
    \+ memberchk(step(indicator, indicator(pressure_ratio, _, _)), T),
    explanation_complete(T).

% Every symptom that depends on P_ex is unknown, never absent or invented.
test(zero_exhaust_pressure_dependent_symptoms_unknown) :-
    make_case(t_nd, full_load, [p_ex=0], []),
    symptom(t_nd, exhaust_pressure_high, unknown),
    symptom(t_nd, power_residual_high, unknown).

test(positive_exhaust_pressure_unchanged) :-
    indicator(hm_00, pressure_ratio, V), V =:= 750.

% Fuzz regression: every variable at domain-edge values in three regimes;
% no configuration may raise an exception and the explanation must print.
edge_value(0). edge_value(0.0). edge_value(-1). edge_value(-1000).
edge_value(1.0e9). edge_value(1.0e-12).

test(edge_values_never_raise, [forall(( member(R, [full_load, startup, trip_test]),
                                        variable(V, _, _, _, _), edge_value(X) ))]) :-
    make_case(t_nd, R, [V=X], []),
    catch(runs_cleanly(t_nd), E, ( print_message(error, E), fail )).

:- end_tests(numeric_domain).

:- use_module('../src/steam_props').

/*  Phase 1.1, AUD-08: wet-region vapour quality must satisfy 0 =< x =< 1.
    Values outside are not clamped. Invalid inputs are distinguished from
    physically possible states outside the supported property model.
*/

sat8(Sf, Sfg) :- sat_low_pressure(8, _, _, _, Sf, Sfg).

:- begin_tests(steam_domain).

% Reproduced audit case: s_in below s_f gave x = -0.038 and an enthalpy.
test(negative_quality_rejected, [fail]) :-
    isentropic_exhaust_enthalpy(0.3, 8, _, _).
test(negative_quality_classified) :-
    exhaust_state(0.3, 8, S), S == outside_model(compressed_liquid).
test(zero_quality_accepted) :-
    sat8(Sf, _),
    isentropic_exhaust_enthalpy(Sf, 8, H, X),
    X =:= 0, abs(H - 173.85) < 1e-9.
test(unit_quality_accepted) :-                 % s_in = s_g, up to float rounding of (s_g - s_f)/s_fg
    sat8(Sf, Sfg), Sg is Sf + Sfg,
    exhaust_state(Sg, 8, wet(H, X)),
    abs(X - 1) < 1e-12, abs(H - (173.85 + 2403.1)) < 1e-6.
test(above_unit_quality_rejected, [fail]) :-
    sat8(Sf, Sfg), S is Sf + Sfg * 1.01,
    isentropic_exhaust_enthalpy(S, 8, _, _).
test(above_unit_quality_classified) :-
    exhaust_state(9.0, 8, S), S == outside_model(superheated_vapour).
test(pressure_outside_table) :-
    exhaust_state(6.8, 60, S), S == outside_model(pressure_outside_table),
    \+ isentropic_exhaust_enthalpy(6.8, 60, _, _).
test(invalid_inputs) :-
    exhaust_state(6.8, 0, S1), S1 == invalid(non_positive_pressure),
    exhaust_state(6.8, -2, S2), S2 == invalid(non_positive_pressure),
    exhaust_state(abc, 8, S3), S3 == invalid(non_numeric),
    exhaust_state(6.8, _, S4), S4 == invalid(non_numeric).
% No clamping: a wet result is exactly eq. 45 with the computed x.
test(no_clamping) :-
    exhaust_state(6.8183, 8, wet(H, X)),
    sat8(Sf, Sfg), X =:= (6.8183 - Sf) / Sfg,
    H =:= 173.85 + X * 2403.1.
test(design_point_unchanged) :-
    exhaust_state(6.81832, 8, wet(_, X)), abs(X - 0.8155) < 1e-3.

:- end_tests(steam_domain).

:- begin_tests(steam_domain_in_diagnosis, [setup(load_handmade_n)]).

% A state outside the property model leaves the dependent indicators
% unavailable and their symptoms unknown; the diagnosis still completes.
test(outside_model_makes_power_residual_unknown) :-
    make_case(t_sd, full_load, [p_ex=60], []),         % above the 50 kPa table
    \+ indicator(t_sd, h_ex_s, _),
    symptom(t_sd, power_residual_high, unknown),
    runs_cleanly(t_sd).

:- end_tests(steam_domain_in_diagnosis).
