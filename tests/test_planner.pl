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

/*  Phase 1.1, AUD-04: a plan that is malformed in any checked way is
    rejected explicitly; no lookup may fail silently into "valid".
*/

hm05_plan(T, Pred, Plan) :-
    full_config(Cfg), diagnose(hm_05, Cfg, R),
    R = result(_, _, _, _, _, Plan),
    predicted_faults(R, Pred),
    symptom_table(hm_05, [], T).

:- begin_tests(planner_structure, [setup(load_handmade_p)]).

% Reproduced audit case: an unknown priority passed with no violation.
test(unknown_priority_rejected, [nondet]) :-
    hm05_plan(T, Pred, [plan_item(I, F, A, _, Pre, V)|Rest]),
    plan_check(T, Pred, [plan_item(I, F, A, p9_whenever, Pre, V)|Rest], Vs),
    memberchk(unknown_priority(I, p9_whenever), Vs).
test(numeric_priority_rejected, [nondet]) :-
    hm05_plan(T, Pred, [plan_item(I, F, A, _, Pre, V)|Rest]),
    plan_check(T, Pred, [plan_item(I, F, A, 1, Pre, V)|Rest], Vs),
    memberchk(unknown_priority(I, 1), Vs).
test(malformed_item_rejected, [nondet]) :-
    hm05_plan(T, Pred, Plan),
    plan_check(T, Pred, [foo(bar)|Plan], Vs),
    memberchk(malformed_item(foo(bar)), Vs).
test(wrong_arity_item_rejected, [nondet]) :-
    hm05_plan(T, Pred, Plan),
    plan_check(T, Pred, [plan_item(px, fl_lubrication, a_fl_check)|Plan], Vs),
    memberchk(malformed_item(plan_item(px, fl_lubrication, a_fl_check)), Vs).
test(non_ground_item_rejected, [nondet]) :-
    hm05_plan(T, Pred, [plan_item(I, _, A, P, Pre, V)|Rest]),
    plan_check(T, Pred, [plan_item(I, _F, A, P, Pre, V)|Rest], Vs),
    memberchk(malformed_item(_), Vs).
test(plan_not_a_list_rejected) :-
    symptom_table(hm_05, [], T),
    plan_check(T, [fl_lubrication], not_a_plan, Vs),
    Vs == [malformed_plan].
test(prerequisites_not_a_list_rejected, [nondet]) :-
    hm05_plan(T, Pred, [plan_item(I, F, A, P, _, V)|Rest]),
    plan_check(T, Pred, [plan_item(I, F, A, P, permit_to_work, V)|Rest], Vs),
    memberchk(invalid_prerequisites(I), Vs).
test(unknown_prerequisite_rejected, [nondet]) :-
    hm05_plan(T, Pred, [plan_item(I, F, A, P, Pre, V)|Rest]),
    plan_check(T, Pred, [plan_item(I, F, A, P, [ask_a_friend|Pre], V)|Rest], Vs),
    memberchk(unknown_prerequisite(I, ask_a_friend), Vs).
test(malformed_verification_rejected, [nondet]) :-
    hm05_plan(T, Pred, [plan_item(I, F, A, P, Pre, V)|Rest]),
    plan_check(T, Pred, [plan_item(I, F, A, P, Pre, [check_it|V])|Rest], Vs),
    memberchk(malformed_verification(I, check_it), Vs).
test(duplicate_id_rejected, [nondet]) :-
    hm05_plan(T, Pred, [Item|Rest]),
    plan_check(T, Pred, [Item, Item|Rest], Vs),
    Item = plan_item(I, _, _, _, _, _),
    memberchk(duplicate_item_id(I), Vs).
test(unknown_action_rejected, [nondet]) :-
    hm05_plan(T, Pred, [plan_item(I, F, _, P, Pre, V)|Rest]),
    plan_check(T, Pred, [plan_item(I, F, a_pray, P, Pre, V)|Rest], Vs),
    memberchk(unknown_action(I, a_pray), Vs).
% Every generated plan of the handmade cases stays valid.
test(generated_plans_still_valid, [forall(( case(C, _, _), sub_atom(C, 0, _, _, hm_) ))]) :-
    full_config(Cfg), diagnose(C, Cfg, R),
    R = result(_, St, _, _, _, Plan),
    (   St == diagnosed
    ->  predicted_faults(R, Pred), symptom_table(C, [], T),
        plan_check(T, Pred, Plan, Vs), Vs == []
    ;   Plan == []
    ).

:- end_tests(planner_structure).
