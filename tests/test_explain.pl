:- use_module('../src/case_db').
:- use_module('../src/engine').
:- use_module('../src/explain').
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_x :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

handmade(C) :-
    case(C, _, _), sub_atom(C, 0, _, _, hm_).

full(C, R) :-
    full_config(Cfg), diagnose(C, Cfg, R).

:- begin_tests(explain, [setup(load_handmade_x)]).

test(complete_for_every_handmade_case, [forall(handmade(C))]) :-
    full(C, result(_, _, _, _, T, _)),
    explanation_complete(T).

test(required_steps_diagnosed) :-
    full(hm_05, result(_, diagnosed, _, _, T, _)),
    forall(member(K, [observations, missing, sensor_check, indicator, symptom, default,
                      rule_fired, abduction, consistency, evidence, coverage, conclusion, plan]),
           memberchk(step(K, _), T)).

test(incomplete_without_conclusion) :-
    full(hm_05, result(_, _, _, _, T, _)),
    exclude(==(step(conclusion, _)), T, _),
    delete(T, step(conclusion, _), T1),
    \+ explanation_complete(T1).
test(incomplete_without_plan) :-
    full(hm_05, result(_, _, _, _, T, _)),
    delete(T, step(plan, _), T1),
    \+ explanation_complete(T1).
test(incomplete_without_derivation) :-
    full(hm_05, result(_, _, _, _, T, _)),
    delete(T, step(rule_fired, _), T1),
    delete(T1, step(abduction, _), T2),
    \+ explanation_complete(T2).

test(printed_text, [nondet]) :-
    full(hm_05, R),
    with_output_to(string(S), print_explanation(R)),
    sub_string(S, _, _, _, "Rule m_fl_pressure fired"),
    sub_string(S, _, _, _, "not a probability"),
    sub_string(S, _, _, _, "Decision support only").
test(printed_normal_watch, [nondet]) :-
    full(hm_01, R),
    with_output_to(string(S), print_explanation(R)),
    sub_string(S, _, _, _, "Watch items"),
    sub_string(S, _, _, _, "normal operation").
test(printed_insufficient, [nondet]) :-
    full(hm_08, R),
    with_output_to(string(S), print_explanation(R)),
    sub_string(S, _, _, _, "never as normal").

:- end_tests(explain).
