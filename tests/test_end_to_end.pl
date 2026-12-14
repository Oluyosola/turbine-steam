:- use_module('../src/case_db').
:- use_module('../src/engine').
:- use_module('../src/planner').
:- use_module('../src/explain').
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_z :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

%  expect(Case, Status, Diagnoses): the full system's answer for each handmade case.
expect(hm_00,    normal,                [[fn_normal]]).
expect(hm_empty, insufficient_evidence, []).
expect(hm_01,    normal,                [[fn_normal]]).
expect(hm_02,    normal,                [[fn_normal]]).
expect(hm_03,    diagnosed,             [[fc_condenser]]).
expect(hm_04,    diagnosed,             [[fo_overspeed]]).
expect(hm_05,    diagnosed,             [[fl_lubrication]]).
expect(hm_06,    diagnosed,             [[fd_water_induction]]).
expect(hm_07,    diagnosed,             [[fc_condenser, fl_lubrication]]).
expect(hm_08,    insufficient_evidence, []).
expect(hm_09,    diagnosed,             [[fi_instrument]]).
expect(hm_10,    diagnosed,             [[fb_bearing]]).
% Demonstration cases added 2026-12-14, one per class without a worked example.
expect(hm_11,    diagnosed,             [[fv_valve]]).
expect(hm_12,    diagnosed,             [[fs_seal]]).
expect(hm_13,    diagnosed,             [[fg_governor]]).
expect(hm_14,    diagnosed,             [[fr_rotor]]).
expect(hm_15,    diagnosed,             [[fe_fouling]]).
expect(hm_16,    diagnosed,             [[ft_steam_condition]]).

:- begin_tests(end_to_end, [setup(load_handmade_z)]).

test(every_handmade_case_listed) :-
    forall(( case(C, _, _), sub_atom(C, 0, _, _, hm_) ), expect(C, _, _)).

test(handmade, [forall(expect(C, St, Ds))]) :-
    full_config(Cfg),
    diagnose(C, Cfg, R),
    R = result(C, St1, Ds1, _, T, Plan),
    St1 == St, Ds1 == Ds,
    explanation_complete(T),
    (   St == diagnosed
    ->  predicted_faults(R, Pred),
        label(C, L), Pred == L,
        plan_valid(C, Plan)
    ;   Plan == []
    ).

% The ambiguous worked example keeps the alternative in the ranking.
test(ambiguous_alternative_kept) :-
    full_config(Cfg), diagnose(hm_10, Cfg, result(_, _, _, Rk, _, _)),
    memberchk(_-[fl_lubrication], Rk).

% Deductive only versus abduction on the multi-fault example (SPEC 11).
test(multi_fault_modes) :-
    diagnose(hm_07, config([deductive], [evidence(off), explain(off)]), result(_, _, D1, _, _, _)),
    D1 == [[fc_condenser], [fl_lubrication]],
    diagnose(hm_07, config([deductive, abductive, consistency], [explain(off)]), result(_, _, D3, _, _, _)),
    D3 == [[fc_condenser, fl_lubrication]].

:- end_tests(end_to_end).

:- use_module('../data/generator').
:- use_module('../src/symptoms').
:- use_module('../src/ontology').

gen_ids(Prefix, Specs, Ids) :-
    findall(Id-S-I, ( nth1(I, Specs, S), format(atom(Id), '~w_~w', [Prefix, I]) ), Ids).

drop_generated(Prefix) :-
    forall(( case(C, _, _), sub_atom(C, 0, _, _, Prefix) ),
           ( retractall(case_db:case(C, _, _)), retractall(case_db:obs(C, _, _)),
             retractall(case_db:flag(C, _, _)), retractall(case_db:label(C, _)),
             retractall(case_db:expected_actions(C, _)), retractall(case_db:meta(C, _, _)),
             retractall(case_db:provenance(C, _)) )).

:- begin_tests(generator, [setup(load_handmade_z)]).

% Dictionary 7: at sigma = 0 the coupled variables are consistent in normal cases.
test(normal_cases_consistent_at_zero_noise) :-
    case_plan(locked, Plan),
    include([spec(a, _)]>>true, Plan, Normals),
    drop_generated(tg_),
    forall(nth1(I, Normals, Spec),
           ( format(atom(Id), 'tg_~w', [I]), gen_variant(Id, Spec-I, 91517, 0) )),
    forall(( case(C, R, _), sub_atom(C, 0, _, _, tg_) ),
           ( forall(member(S, [sensor_disagreement, impossible_value]), symptom(C, S, absent)),
             (   steady_regime(R)
             ->  symptom(C, power_residual_high, absent),
                 symptom(C, valve_flow_residual_high, absent)
             ;   true
             ),
             full_config(Cfg), diagnose(C, Cfg, result(_, normal, _, _, _, _)) )),
    drop_generated(tg_).

% Single plant faults at sigma = 0 never raise a false instrument fault.
test(no_false_instrument_fault_at_zero_noise) :-
    case_plan(locked, Plan),
    findall(S-I, ( nth1(I, Plan, S), S = spec(b, single(F)), F \== fi_instrument ), Singles),
    drop_generated(tg_),
    forall(member(S-I, Singles),
           ( format(atom(Id), 'tg_~w', [I]), gen_variant(Id, S-I, 91517, 0) )),
    forall(( case(C, _, _), sub_atom(C, 0, _, _, tg_) ),
           ( symptom(C, sensor_disagreement, absent),
             symptom(C, impossible_value, absent),
             \+ symptom(C, power_residual_high, present(_)) )),
    drop_generated(tg_).

test(reproducible, [nondet]) :-
    case_plan(dev, Plan), nth1(17, Plan, Spec),
    gen_case(x1, Spec, 20261204, 17, F1),
    gen_case(x1, Spec, 20261204, 17, F2),
    F1 == F2.

test(locked_distribution) :-
    case_plan(locked, Plan), length(Plan, 300),
    forall(member(T-N, [a-30, b-144, c-30, d-20, e-24, f-24, g-16, h-12]),
           ( include([spec(T1, _)]>>(T1 == T), Plan, L), length(L, N) )),
    forall(( member(P, [[fb_bearing, fl_lubrication], [fg_governor, fv_valve],
                        [fe_fouling, fv_valve], [fd_water_induction, ft_steam_condition]]) ),
           memberchk(spec(c, multi(crossing(P))), Plan)).

test(dev_file_well_formed, [condition(exists_file('data/cases_dev.pl'))]) :-
    clear_cases, load_cases('data/cases_dev.pl'),
    forall(case(C, _, _),
           ( label(C, L), msort(L, L),
             expected_actions(C, A),
             ( L == [fn_normal] -> A == [] ; actions_for(L, A) ),
             provenance(C, synthetic(20261204, _)),
             meta(C, missing(_), noise(_)) )),
    load_handmade_z.

:- end_tests(generator).

:- begin_tests(demonstration_cases, [setup(load_handmade_z)]).

% Every fault class and normal operation has at least one handmade case whose
% full-system conclusion is that class alone.
test(every_class_has_a_worked_example, [forall(fault_class(F, _, _))]) :-
    once(( expect(C, St, [[F]]), memberchk(St, [diagnosed, normal]), label(C, [F]) )).

% The demonstration cases are not in the evaluation sets.
test(demonstration_cases_separate) :-
    forall(member(C, [hm_11, hm_12, hm_13, hm_14, hm_15, hm_16]),
           ( provenance(C, handmade(_)), \+ meta(C, _, _) )).

:- end_tests(demonstration_cases).
