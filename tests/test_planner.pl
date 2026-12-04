:- use_module('../src/case_db').
:- use_module('../src/symptoms').
:- use_module('../src/engine').
:- use_module('../src/planner').
:- use_module('../src/ontology').
:- use_module('../src/signatures').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_p :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

%  One triggering case per fault class (from test_rules.pl's trigger/4).
fault_case(F, R, Obs, Flags) :-
    fault(F),
    once(( mechanism(M, F, _), trigger(M, R, Obs, Flags) )).

planned(F, Table, Pred, Plan) :-
    fault_case(F, R, Obs, Flags),
    make_case(t_pl, R, Obs, Flags),
    full_config(Cfg),
    diagnose(t_pl, Cfg, Res),
    Res = result(_, diagnosed, _, _, _, Plan),
    predicted_faults(Res, Pred),
    symptom_table(t_pl, [], Table).

replace_item(Old, New, Plan, Plan1) :-
    append(A, [Old|B], Plan), append(A, [New|B], Plan1).

:- begin_tests(planner, [setup(load_handmade_p)]).

test(two_actions_per_class, [forall(fault(F))]) :-
    action(F, _, inspect, _), action(F, _, correct, _).
test(prerequisites_for_every_action, [forall(action(_, A, _, _))]) :-
    prerequisites(A, [_|_]).

test(valid_for_each_class, [forall(fault(F))]) :-
    planned(F, Table, Pred, Plan),
    memberchk(F, Pred),
    plan_check(Table, Pred, Plan, []),
    plan_valid(t_pl, Plan).

test(priority_fo_severe) :-
    full_config(Cfg), diagnose(hm_04, Cfg, result(_, _, _, _, _, Plan)),
    forall(member(plan_item(_, fo_overspeed, _, P, _, _), Plan), P == p1_immediate).
test(priority_fl_severe) :-
    make_case(t_pl, full_load, [p_o=0.5], []),
    symptom_table(t_pl, [], T), required_priority(T, fl_lubrication, p1_immediate).
test(priority_fl_warn) :-
    symptom_table(hm_05, [], T), required_priority(T, fl_lubrication, p3_planned).
test(priority_fe_minimum) :-
    make_case(t_pl, full_load, [eta_t=0.81, p_1=44.94], []),
    symptom_table(t_pl, [], T), required_priority(T, fe_fouling, p3_planned).

% Deliberately broken plans are invalid.
broken(hm_05, Table, Pred, Plan) :-
    full_config(Cfg), diagnose(hm_05, Cfg, Res),
    Res = result(_, _, _, _, _, Plan),
    predicted_faults(Res, Pred),
    symptom_table(hm_05, [], Table).

test(broken_priority) :-
    broken(hm_05, T, Pred, [plan_item(I, F, A, _, Pre, V)|Rest]),
    T1 = T,
    plan_check(T1, Pred, [plan_item(I, F, A, p4_next_outage, Pre, V)|Rest], Vs),
    memberchk(priority_too_low(I, _, _), Vs).
test(broken_wrong_fault) :-
    broken(hm_05, T, Pred, Plan),
    plan_check(T, Pred, [plan_item(px, fb_bearing, a_fb_confirm, p3_planned, [permit_to_work], [verify(t_b, le(95))])|Plan], Vs),
    memberchk(not_diagnosed(px, fb_bearing), Vs).
test(broken_no_prerequisites) :-
    broken(hm_05, T, Pred, [plan_item(I, F, A, P, _, V)|Rest]),
    plan_check(T, Pred, [plan_item(I, F, A, P, [], V)|Rest], Vs),
    memberchk(no_prerequisites(I), Vs).
test(broken_verification) :-
    broken(hm_05, T, Pred, [plan_item(I, F, A, P, Pre, _)|Rest]),
    plan_check(T, Pred, [plan_item(I, F, A, P, Pre, [verify(w_oil, le(100))])|Rest], Vs),
    memberchk(unverifiable(I), Vs).
test(broken_safety, [nondet]) :-
    broken(hm_05, T, Pred, Plan),
    member(plan_item(I, F, a_fl_correct, P, Pre, V), Plan),
    delete(Pre, unit_tripped, Pre1),
    replace_item(plan_item(I, F, a_fl_correct, P, Pre, V),
                 plan_item(I, F, a_fl_correct, P, Pre1, V), Plan, Plan1),
    plan_check(T, Pred, Plan1, Vs),
    memberchk(safety(I, requires(unit_tripped)), Vs).
test(broken_missing_action) :-
    broken(hm_05, T, Pred, Plan),
    exclude([plan_item(_, _, A, _, _, _)]>>(A == a_fl_correct), Plan, Plan1),
    plan_check(T, Pred, Plan1, Vs),
    memberchk(too_few_actions(fl_lubrication), Vs).
test(broken_empty) :-
    broken(hm_05, T, Pred, _),
    plan_check(T, Pred, [], Vs), memberchk(empty_plan, Vs).

test(expected_actions_match_handmade, [forall(( expected_actions(C, E), E \== [] ))]) :-
    full_config(Cfg), diagnose(C, Cfg, result(_, _, _, _, _, Plan)),
    findall(A, member(plan_item(_, _, A, _, _, _), Plan), As0), sort(As0, As),
    As == E.

:- end_tests(planner).
