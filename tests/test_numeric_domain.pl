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
