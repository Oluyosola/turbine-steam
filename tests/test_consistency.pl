:- use_module('../src/case_db').
:- use_module('../src/symptoms').
:- use_module('../src/consistency').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_k :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

:- begin_tests(consistency, [setup(load_handmade_k)]).

test(ok_model) :-
    expected(lube_system, ok, oil_pressure_low, absent),
    \+ expected(condenser, ok, oil_pressure_low, absent).

test(conflicts_detected) :-
    symptom_table(hm_07, [], T), conflicts(T, Cs),
    Cs == [[condenser], [lube_system]].
test(conflicts_minimal) :-
    make_case(t_con, full_load, [t_b=110, p_o=0.9], []),
    symptom_table(t_con, [], T), conflicts(T, Cs),
    Cs == [[lube_system]].
test(no_conflict_when_normal) :-
    symptom_table(hm_00, [], T), conflicts(T, []).

% Minimal hitting sets on a three-conflict example.
test(hitting_sets_three_conflicts) :-
    minimal_hitting_sets([[a,b],[b,c],[c,d]], 3, H),
    H == [[a,c],[b,c],[b,d]].
test(hitting_sets_bounded) :-
    minimal_hitting_sets([[a],[b],[c]], 2, H), H == [].

test(diagnoses_multi) :-
    symptom_table(hm_07, [], T), consistent_diagnoses(T, [], D),
    D == [[fc_condenser, fl_lubrication]].

% Rejection of inconsistent candidates.
test(reject_unexplained, [nondet]) :-
    symptom_table(hm_07, [], T),
    reject(T, [], [fl_lubrication], unexplained(exhaust_pressure_high)),
    \+ reject(T, [], [fc_condenser, fl_lubrication], _).
test(reject_refuted, [nondet]) :-
    symptom_table(hm_00, [], T),
    reject(T, [], [fb_bearing], refuted(fb_bearing)).
test(reject_excluded_single_fault_mode, [nondet]) :-
    symptom_table(hm_05, [], T),
    reject(T, [multi_fault(off)], [fb_bearing], excluded(fb_bearing, oil_pressure_low)),
    \+ reject(T, [multi_fault(off)], [fl_lubrication], _).

:- end_tests(consistency).
