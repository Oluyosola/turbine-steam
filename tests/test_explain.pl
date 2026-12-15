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
    delete(T2, step(consistency_diagnoses, _), T3),     % Phase 1.1: also a derivation
    \+ explanation_complete(T3).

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

/*  Phase 1.1, AUD-09: explanation provenance for every supported reasoning-
    mode combination. A diagnosed fault is explained only if a rule fired for
    it, or it belongs to an abductive candidate, or to a consistency-based
    diagnosis. A conclusion alone never makes an explanation complete.
*/

mode_set(Ms) :-
    member(Ms, [[deductive], [abductive], [consistency],
                [deductive, abductive], [deductive, consistency], [abductive, consistency],
                [deductive, abductive, consistency]]).

aud09_case(C) :- member(C, [hm_03, hm_04, hm_05, hm_06, hm_07, hm_09, hm_10]).

:- begin_tests(explain_provenance, [setup(load_handmade_x)]).

% Reproduced audit case: consistency-only diagnosis of hm_05 was incomplete.
test(consistency_only_complete) :-
    diagnose(hm_05, config([consistency], []), result(_, diagnosed, Ds, _, T, _)),
    Ds == [[fl_lubrication]],
    memberchk(step(consistency_diagnoses, candidates([[fl_lubrication]])), T),
    \+ memberchk(step(rule_fired, _), T),
    \+ memberchk(step(abduction, _), T),
    explanation_complete(T).

test(every_mode_combination, [forall(( mode_set(Ms), member(MF, [on, off]), aud09_case(C) ))]) :-
    diagnose(C, config(Ms, [multi_fault(MF)]), result(_, St, _, _, T, _)),
    (   St == diagnosed
    ->  explanation_complete(T)
    ;   true
    ).

% Without the provenance step the same trace is not complete.
test(consistency_provenance_required) :-
    diagnose(hm_05, config([consistency], []), result(_, _, _, _, T, _)),
    delete(T, step(consistency_diagnoses, _), T1),
    \+ explanation_complete(T1).

% A fault in the conclusion but in no derivation is not explained.
test(conclusion_alone_not_complete) :-
    diagnose(hm_05, config([consistency], []), result(_, _, _, _, T, _)),
    delete(T, step(consistency_diagnoses, _), T1),
    append(T1, [step(consistency_diagnoses, candidates([[fc_condenser]]))], T2),
    \+ explanation_complete(T2).

test(consistency_step_printed, [nondet]) :-
    diagnose(hm_05, config([consistency], []), R),
    with_output_to(string(S), print_explanation(R)),
    sub_string(S, _, _, _, "Consistency-based diagnoses").

:- end_tests(explain_provenance).
