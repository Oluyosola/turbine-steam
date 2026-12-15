:- module(planner,
          [ action/4,
            prerequisites/2,
            safety_constraint/2,
            make_plan/5,
            make_plan_for_diagnoses/5,
            plan_items/2,
            required_priority/3,
            priority_rank/2,
            plan_check/4,
            plan_check_diagnoses/4,
            plan_valid/2,
            actions_for/2,
            abnormal_keys/2,
            disclaimer/1
          ]).

/** <module> Corrective-maintenance planner (SPEC 7, dictionary 8.11)

plan_item(Id, Fault, Action, Priority, Prerequisites, Verification) terms are
built for the predicted faults of a diagnosis. Every fault class has an
inspect/confirm action and a correct action. Priorities come from the most
severe present symptom the fault causes plus per-class minimums.

The actions are generic decision support for the reference machine. They are
not OEM procedures (see disclaimer/1).

Ambiguous conclusions (Phase 1.1, AUD-10). When the conclusion is a group of
tied alternative hypotheses, their union is not a set of confirmed
simultaneous faults. make_plan_for_diagnoses/5 then gives plan_item/6 terms
only for the faults common to every hypothesis, followed by one

    alternative_plan(Hypotheses, Common, Conditional, Discriminating, Safety)

  Conditional     [conditional(Hypothesis, Items)]: the corrective actions of
                  the faults that only that hypothesis contains; to be done
                  only if that hypothesis is confirmed
  Discriminating  [discriminate(Item, measure(Vars))]: the inspect/confirm
                  actions of those faults, which can be done now, and the
                  missing or untrusted measurements that would resolve the
                  ambiguity
  Safety          safety([hold_corrective_until_confirmed | safety(Action, C)...])

An unambiguous conclusion gives exactly the plan of make_plan/5. Every item is
advisory decision support; nothing here is an authorised maintenance
instruction.
*/

:- use_module(case_db).
:- use_module(thresholds).
:- use_module(symptoms).
:- use_module(signatures).
:- use_module(library(lists)).
:- use_module(library(apply)).

%! disclaimer(-Text) is det.
disclaimer('Decision support only. Execute under the site\'s authorised procedures, permits and OEM instructions.').

%! action(?Fault, ?ActionId, ?Kind, ?Description) is nondet.
%  Kind in {inspect, correct}; at least one of each per fault class.
action(fv_valve, a_fv_stroke_test, inspect,
       'Stroke-test the control valve; compare position feedback with the command; check strainer differential pressure').
action(fv_valve, a_fv_repair, correct,
       'Free or repair the valve stem and actuator, clean the strainer, recalibrate the positioner').
action(fb_bearing, a_fb_confirm, inspect,
       'Confirm bearing metal temperature against the second thermocouple; trend vibration and high-frequency acceleration').
action(fb_bearing, a_fb_replace, correct,
       'Inspect the journal bearing at shutdown; replace damaged pads or re-babbitt').
action(fl_lubrication, a_fl_check, inspect,
       'Check oil header pressure, filter differential pressure and cooler water flow; start the standby pump or change over the filter or cooler').
action(fl_lubrication, a_fl_correct, correct,
       'Repair the pump or relief valve, clean the cooler or filter, take an oil sample').
action(fs_seal, a_fs_check, inspect,
       'Check the gland-steam header regulator and gland exhauster; test the oil for water').
action(fs_seal, a_fs_correct, correct,
       'Adjust or repair the gland-steam regulator; purify the oil; renew gland seals at the next outage').
action(fg_governor, a_fg_check, inspect,
       'Verify the speed pick-ups and controller settings against trends of speed, command and valve position').
action(fg_governor, a_fg_retune, correct,
       'Retune the speed controller or replace the faulty pick-up or module under the control-system procedure').
action(fr_rotor, a_fr_analyse, inspect,
       'Take vibration spectrum and phase readings; review alignment and balance records').
action(fr_rotor, a_fr_correct, correct,
       'Balance or realign the rotor; inspect for rub, bow or crack at shutdown').
action(fc_condenser, a_fc_check, inspect,
       'Check air ejectors or vacuum pumps and cooling-water flow; run an air in-leakage test').
action(fc_condenser, a_fc_correct, correct,
       'Repair the air leak, restore cooling-water flow or clean the condenser tubes; reduce load meanwhile').
action(fe_fouling, a_fe_test, inspect,
       'Run a performance test; check steam purity (silica, sodium)').
action(fe_fouling, a_fe_clean, correct,
       'Plan an on-line wash or blade cleaning or repair at the next outage').
action(ft_steam_condition, a_ft_boiler, inspect,
       'Notify boiler control; check the superheater and attemperator against inlet pressure and temperature').
action(ft_steam_condition, a_ft_restrict, correct,
       'Restrict or hold load until inlet pressure, temperature and superheat are back in band').
action(fd_water_induction, a_fd_drains, inspect,
       'Open casing and steam-line drains; check drain pots and attemperator spray valves').
action(fd_water_induction, a_fd_hold, correct,
       'Trip or hold the unit while casing temperature difference stays high; do not restart until drains are clear').
action(fi_instrument, a_fi_validate, inspect,
       'Cross-check the suspect sensor against redundant and analytical values; mark it untrusted in the control system').
action(fi_instrument, a_fi_replace, correct,
       'Recalibrate or replace the sensor or transmitter').
action(fo_overspeed, a_fo_trip, correct,
       'Trip the unit or close the stop valves manually; confirm that speed is falling').
action(fo_overspeed, a_fo_test, inspect,
       'Inspect the trip valve and overspeed protection; repeat the trip test before return to service').

%! prerequisites(?ActionId, ?Prerequisites) is nondet.
prerequisites(a_fv_stroke_test, [permit_to_work, operations_approval]).
prerequisites(a_fv_repair,      [permit_to_work, loto(steam_isolation), unit_tripped]).
prerequisites(a_fb_confirm,     [permit_to_work]).
prerequisites(a_fb_replace,     [permit_to_work, loto(steam_isolation), loto(lube_oil_system), unit_tripped]).
prerequisites(a_fl_check,       [permit_to_work, operations_approval]).
prerequisites(a_fl_correct,     [permit_to_work, loto(lube_oil_system), unit_tripped, hot_work_prohibited(lube_system)]).
prerequisites(a_fs_check,       [permit_to_work]).
prerequisites(a_fs_correct,     [permit_to_work, loto(gland_steam)]).
prerequisites(a_fg_check,       [permit_to_work, operations_approval]).
prerequisites(a_fg_retune,      [permit_to_work, operations_approval, control_change_authorised]).
prerequisites(a_fr_analyse,     [permit_to_work]).
prerequisites(a_fr_correct,     [permit_to_work, loto(steam_isolation), unit_tripped]).
prerequisites(a_fc_check,       [permit_to_work]).
prerequisites(a_fc_correct,     [permit_to_work, loto(cooling_water), operations_approval]).
prerequisites(a_fe_test,        [permit_to_work, operations_approval]).
prerequisites(a_fe_clean,       [permit_to_work, loto(steam_isolation), unit_tripped]).
prerequisites(a_ft_boiler,      [operations_approval]).
prerequisites(a_ft_restrict,    [operations_approval]).
prerequisites(a_fd_drains,      [operations_approval]).
prerequisites(a_fd_hold,        [operations_approval]).
prerequisites(a_fi_validate,    [permit_to_work]).
prerequisites(a_fi_replace,     [permit_to_work, instrument_isolation]).
prerequisites(a_fo_trip,        [operations_approval]).
prerequisites(a_fo_test,        [permit_to_work, loto(steam_isolation), unit_tripped]).

%! safety_constraint(?ActionId, ?Constraint) is nondet.
%  Constraint = requires(P): P must be among the action's prerequisites.
safety_constraint(a_fv_repair,    requires(loto(steam_isolation))).
safety_constraint(a_fb_replace,   requires(unit_tripped)).
safety_constraint(a_fl_correct,   requires(hot_work_prohibited(lube_system))).
safety_constraint(a_fl_correct,   requires(unit_tripped)).
safety_constraint(a_fr_correct,   requires(unit_tripped)).
safety_constraint(a_fe_clean,     requires(loto(steam_isolation))).
safety_constraint(a_fg_retune,    requires(control_change_authorised)).
safety_constraint(a_fi_replace,   requires(instrument_isolation)).
safety_constraint(a_fo_test,      requires(unit_tripped)).

%! priority_rank(?Priority, ?Rank) is nondet.
%  1 is the most urgent.
priority_rank(p1_immediate,   1).
priority_rank(p2_urgent_24h,  2).
priority_rank(p3_planned,     3).
priority_rank(p4_next_outage, 4).

%! required_priority(+Table, +Fault, -Priority) is det.
%  Dictionary 8.11: base level from the worst present symptom Fault causes,
%  then the class minimums.
required_priority(Table, F, P) :-
    worst_level(Table, F, Level),
    base_rank(Level, R0),
    (   role(F, S, primary), tab_status(Table, S, present(severe))   % dictionary 8.19
    ->  PLevel = severe
    ;   PLevel = other
    ),
    class_min(F, PLevel, Rmin),
    R is min(R0, Rmin),
    priority_rank(P, R).

worst_level(Table, F, Level) :-
    (   causes(F, S), tab_status(Table, S, present(severe))
    ->  Level = severe
    ;   causes(F, S), tab_status(Table, S, present(warn))
    ->  Level = warn
    ;   Level = other
    ).

base_rank(severe, 2).
base_rank(warn,   3).
base_rank(other,  4).

class_min(F, Level, R) :-
    (   Level == severe, memberchk(F, [fo_overspeed, fd_water_induction, fl_lubrication])
    ->  R = 1
    ;   F == fo_overspeed
    ->  R = 2
    ;   memberchk(F, [fe_fouling, fi_instrument])
    ->  R = 3
    ;   R = 4
    ).

%! make_plan(+Case, +Table, +Faults, +Basis, -Plan) is det.
%  A plan_item/6 for every action of every fault in Faults. Basis is a list of
%  Fault-Why (rule ids or abduction) and is not part of the item; the engine
%  writes it to the trace. Items are ordered by priority, then fault.
make_plan(C, Table, Faults, _Basis, Plan) :-
    regime_of(C, R),
    findall(Rank-plan_item(F, A, P, Pre, Ver),
            ( member(F, Faults),
              required_priority(Table, F, P),
              priority_rank(P, Rank),
              verification(Table, R, F, Ver),
              action(F, A, _, _),
              prerequisites(A, Pre)
            ),
            Keyed),
    keysort(Keyed, Sorted),
    number_items(Sorted, 1, Plan).

%! make_plan_for_diagnoses(+Case, +Table, +Diagnoses, +Basis, -Plan) is det.
%  The plan for a conclusion. One fault set (or none): make_plan/5 on its
%  faults. Several tied hypotheses: the alternative plan described in the
%  module comment (Phase 1.1, AUD-10).
make_plan_for_diagnoses(C, Table, Diagnoses, Basis, Plan) :-
    (   Diagnoses = [_, _|_]
    ->  alternative_plan(C, Table, Diagnoses, Basis, Plan)
    ;   append(Diagnoses, F0), sort(F0, Faults),
        make_plan(C, Table, Faults, Basis, Plan)
    ).

alternative_plan(C, Table, Hyps0, Basis, Plan) :-
    maplist(sort, Hyps0, Hyps),
    common_faults(Hyps, Common),
    make_plan(C, Table, Common, Basis, Direct),
    length(Direct, K),
    regime_of(C, R),
    findall(F, ( member(H, Hyps), member(F, H), \+ memberchk(F, Common) ), E0),
    sort(E0, Extra),
    findall(Rank-disc(F, A, P, Pre, Ver, Vars),
            ( member(F, Extra),
              required_priority(Table, F, P), priority_rank(P, Rank),
              verification(Table, R, F, Ver),
              action(F, A, inspect, _), prerequisites(A, Pre),
              resolving_measurements(Table, F, Vars) ),
            DK),
    keysort(DK, DS),
    K1 is K + 1,
    number_discriminating(DS, K1, Disc, K2),
    findall(conditional(H, Items),
            ( member(H, Hyps),
              findall(Rank-plan_item(F, A, P, Pre, Ver),
                      ( member(F, H), \+ memberchk(F, Common),
                        required_priority(Table, F, P), priority_rank(P, Rank),
                        verification(Table, R, F, Ver),
                        action(F, A, correct, _), prerequisites(A, Pre) ),
                      CK),
              keysort(CK, CS),
              Items = CS ),
            Cond0),
    number_conditionals(Cond0, K2, Cond, _),
    findall(safety(A, Con),
            ( ( member(conditional(_, Is), Cond), member(plan_item(_, _, A, _, _, _), Is)
              ; member(discriminate(plan_item(_, _, A, _, _, _), _), Disc) ),
              safety_constraint(A, Con) ),
            SC0),
    sort(SC0, SC),
    append(Direct, [alternative_plan(Hyps, Common, Cond, Disc,
                                     safety([hold_corrective_until_confirmed|SC]))], Plan).

common_faults([H|Hs], Common) :-
    foldl([X, A0, A]>>intersection(A0, X, A), Hs, H, Common).

number_discriminating([], N, [], N).
number_discriminating([_-disc(F, A, P, Pre, Ver, Vars)|T], N, [discriminate(plan_item(Id, F, A, P, Pre, Ver), measure(Vars))|Ds], N2) :-
    format(atom(Id), 'pi_~w', [N]),
    N1 is N + 1,
    number_discriminating(T, N1, Ds, N2).

number_conditionals([], N, [], N).
number_conditionals([conditional(H, Keyed)|T], N, [conditional(H, Items)|Cs], N2) :-
    number_items_from(Keyed, N, Items, N1),
    number_conditionals(T, N1, Cs, N2).

number_items_from([], N, [], N).
number_items_from([_-plan_item(F, A, P, Pre, Ver)|T], N, [plan_item(Id, F, A, P, Pre, Ver)|Is], N2) :-
    format(atom(Id), 'pi_~w', [N]),
    N1 is N + 1,
    number_items_from(T, N1, Is, N2).

%  resolving_measurements(+Table, +Fault, -Vars): the missing or untrusted
%  inputs of the fault's mechanism-group symptoms whose status is unknown.
resolving_measurements(Table, F, Vars) :-
    findall(V,
            ( mechanism(_, F, Ss), member(S, Ss),
              tab_status(Table, S, unknown),
              tab_detail(Table, S, detail(_, _, Notes)),
              (   member(missing(Ms), Notes), member(V, Ms)
              ;   member(discounted(_, Pairs), Notes), member(V-_, Pairs)
              ) ),
            V0),
    sort(V0, Vars).

%! plan_items(+Plan, -Items) is det.
%  Every plan_item/6 of Plan, including those inside an alternative_plan.
plan_items(Plan, Items) :-
    findall(I,
            ( member(E, Plan),
              (   E = plan_item(_, _, _, _, _, _), I = E
              ;   E = alternative_plan(_, _, Cond, Disc, _),
                  (   member(conditional(_, Is), Cond), member(I, Is)
                  ;   member(discriminate(I, _), Disc)
                  )
              ) ),
            Items).

number_items([], _, []).
number_items([_-plan_item(F, A, P, Pre, Ver)|T], N, [plan_item(Id, F, A, P, Pre, Ver)|Is]) :-
    format(atom(Id), 'pi_~w', [N]),
    N1 is N + 1,
    number_items(T, N1, Is).

%  verification(+Table, +Regime, +Fault, -Verifs): verify(Key, Condition) for
%  each present symptom the fault causes, from the normal edge of its key.
verification(Table, R, F, Verifs) :-
    findall(V,
            ( causes(F, S),
              tab_status(Table, S, present(_)),
              tab_detail(Table, S, D),
              symptom_verify(S, D, R, V)
            ),
            V0),
    sort(V0, Verifs).

symptom_verify(drain_alarm, _, _, verify(drain_alarm, eq(false))).
symptom_verify(frozen, detail(flag(frozen_vars, Vars), _, _), _, verify(V, varying)) :-
    member(V, Vars).
symptom_verify(trip_not_effective, _, _, verify(x_v, le(L))) :-
    ref(x_v_trip_closed, L).
symptom_verify(impossible_value, detail(Bad, _, _), _, verify(V, between(Lo, Hi))) :-
    member(V-_, Bad),
    physical_range(V, Lo, Hi).
symptom_verify(S, detail(_, threshold(Key, _, _, _), _), R, verify(Key, Cond)) :-
    symptom_keys(S, Parts),
    memberchk(Key-Dirs, Parts),
    normal_condition(Key, Dirs, R, Cond).

normal_condition(Key, Dirs, R, Cond) :-
    findall(Dir-N,
            ( limit(Key, Sel, Dir, N, _, _, _, _),
              memberchk(Dir, Dirs),
              regime_selected(Sel, R)
            ),
            Edges),
    edge_condition(Edges, Cond).

edge_condition([high-N], le(N)).
edge_condition([abs_high-N], abs_le(N)).
edge_condition([low-N], ge(N)).
edge_condition([high-H, low-L], between(L, H)).
edge_condition([low-L, high-H], between(L, H)).

%! abnormal_keys(+Table, -Keys) is det.
%  The variables, indicators and flags behind the present symptoms of Table.
abnormal_keys(Table, Keys) :-
    findall(K,
            ( tab_status(Table, S, present(_)),
              tab_detail(Table, S, D),
              abnormal_key(S, D, K)
            ),
            K0),
    sort(K0, Keys).

abnormal_key(drain_alarm, _, drain_alarm).
abnormal_key(frozen, detail(flag(frozen_vars, Vars), _, _), V) :- member(V, Vars).
abnormal_key(trip_not_effective, _, x_v).
abnormal_key(impossible_value, detail(Bad, _, _), V) :- member(V-_, Bad).
abnormal_key(S, detail(_, threshold(Key, _, _, _), _), Key) :-
    \+ memberchk(S, [drain_alarm, frozen, trip_not_effective, impossible_value]).

%! actions_for(+Faults, -ActionIds) is det.
%  Every action of the given faults, sorted (used for expected_actions/2).
actions_for(Faults, Ids) :-
    findall(A, ( member(F, Faults), action(F, A, _, _) ), A0),
    sort(A0, Ids).

%! plan_check(+Table, +Faults, +Plan, -Violations) is det.
%  SPEC 7 validity conditions against a diagnosis whose predicted faults are
%  Faults. Violations = [] iff the plan is valid. Violation terms:
%  empty_plan, not_diagnosed(Id, F), unknown_action(Id, A), priority_too_low(Id, P, Req),
%  no_prerequisites(Id), unverifiable(Id), safety(Id, Constraint),
%  too_few_actions(F).
%  Structural violations (Phase 1.1, AUD-04), so that a malformed plan cannot
%  pass because a lookup silently fails: malformed_plan (not a proper list),
%  malformed_item(Item) (not a ground plan_item/6), duplicate_item_id(Id),
%  unknown_priority(Id, P), invalid_prerequisites(Id) (not a proper list),
%  unknown_prerequisite(Id, P) (not in the prerequisite vocabulary of
%  prerequisites/2), malformed_verification(Id, Entry).
%  This is structural validation only, not an engineering approval of the plan.
%  A plan for tied hypotheses (alternative_plan/5, AUD-10) is checked item by
%  item including its nested items, and also by alternative_violation/3:
%  unconditional_alternative(Id, F) (a top-level item for a fault that not
%  every hypothesis contains), conditional_not_corrective(Id),
%  discriminating_not_inspect(Id), misplaced_conditional(Id, F) and
%  malformed_alternative_plan.
plan_check(Table, Faults, Plan, Violations) :-
    abnormal_keys(Table, Keys),
    (   is_list(Plan)
    ->  plan_items(Plan, All),
        include(well_formed_item, All, Items),
        findall(V, plan_violation(Table, Faults, Keys, Items, V), V1),
        findall(V, structural_violation(Plan, All, V), V2),
        findall(V, alternative_violation(Faults, Plan, V), V3),
        append([V1, V2, V3], V0)
    ;   V0 = [malformed_plan]
    ),
    sort(V0, Violations).

%! plan_check_diagnoses(+Table, +Diagnoses, +Plan, -Violations) is det.
%  plan_check/4 against a conclusion. In addition, a conclusion with several
%  tied hypotheses must be planned as alternatives: ambiguity_flattened if the
%  plan has no alternative_plan, hypotheses_mismatch if its hypotheses differ
%  from Diagnoses (Phase 1.1, AUD-10).
plan_check_diagnoses(Table, Diagnoses, Plan, Violations) :-
    append(Diagnoses, F0), sort(F0, Faults),
    plan_check(Table, Faults, Plan, V1),
    findall(V, ambiguity_violation(Diagnoses, Plan, V), V2),
    append(V1, V2, V0),
    sort(V0, Violations).

ambiguity_violation([_, _|_], Plan, ambiguity_flattened) :-
    is_list(Plan),
    \+ memberchk(alternative_plan(_, _, _, _, _), Plan).
ambiguity_violation(Ds, Plan, hypotheses_mismatch) :-
    is_list(Plan),
    memberchk(alternative_plan(Hyps, _, _, _, _), Plan),
    maplist(sort, Ds, D1), sort(D1, D2),
    sort(Hyps, H2),
    D2 \== H2.

alternative_violation(_, Plan, malformed_alternative_plan) :-
    member(E, Plan),
    E = alternative_plan(_, _, _, _, _),
    \+ well_formed_alternative(E).
alternative_violation(_, Plan, unconditional_alternative(Id, F)) :-
    memberchk(alternative_plan(_, Common, _, _, _), Plan),
    member(plan_item(Id, F, _, _, _, _), Plan),
    \+ memberchk(F, Common).
alternative_violation(_, Plan, conditional_not_corrective(Id)) :-
    memberchk(alternative_plan(_, _, Cond, _, _), Plan),
    member(conditional(_, Is), Cond), member(plan_item(Id, F, A, _, _, _), Is),
    \+ action(F, A, correct, _).
alternative_violation(_, Plan, misplaced_conditional(Id, F)) :-
    memberchk(alternative_plan(_, Common, Cond, _, _), Plan),
    member(conditional(H, Is), Cond), member(plan_item(Id, F, _, _, _, _), Is),
    (   \+ memberchk(F, H) ; memberchk(F, Common) ).
alternative_violation(_, Plan, discriminating_not_inspect(Id)) :-
    memberchk(alternative_plan(_, _, _, Disc, _), Plan),
    member(discriminate(plan_item(Id, F, A, _, _, _), _), Disc),
    \+ action(F, A, inspect, _).

well_formed_alternative(alternative_plan(Hyps, Common, Cond, Disc, safety(SL))) :-
    is_list(Hyps), Hyps = [_, _|_], maplist(is_list, Hyps),
    is_list(Common), is_list(Cond), is_list(Disc), is_list(SL),
    forall(member(X, Cond), X = conditional(_, Is)), forall(member(conditional(_, Is), Cond), is_list(Is)),
    forall(member(X, Disc), X = discriminate(_, measure(Vs))), forall(member(discriminate(_, measure(Vs)), Disc), is_list(Vs)),
    memberchk(hold_corrective_until_confirmed, SL).

%  well_formed_item(+Item): a ground plan_item/6 whose prerequisites and
%  verifications are lists. Only such items are checked by plan_violation/5;
%  every other item is reported by structural_violation/2.
well_formed_item(Item) :-
    Item = plan_item(_, _, _, _, Pre, Ver),
    ground(Item),
    is_list(Pre),
    is_list(Ver).

%! structural_violation(+Plan, +AllItems, -Violation) is nondet.
%  AllItems = plan_items/2 of Plan (top-level and nested plan_item/6 terms).
%  Violations of the form of the plan (Phase 1.1, AUD-04); see plan_check/4.
structural_violation(Plan, _, malformed_item(Item)) :-
    member(Item, Plan),
    \+ ( Item = plan_item(_, _, _, _, _, _), ground(Item) ),
    \+ Item = alternative_plan(_, _, _, _, _).
structural_violation(_, All, malformed_item(Item)) :-       % nested items
    member(Item, All),
    \+ ground(Item).
structural_violation(_, Plan, duplicate_item_id(Id)) :-
    findall(Id0, member(plan_item(Id0, _, _, _, _, _), Plan), Ids),
    msort(Ids, Sorted),
    append(_, [Id, Id|_], Sorted).
structural_violation(_, Plan, unknown_priority(Id, P)) :-
    member(plan_item(Id, _, _, P, _, _), Plan),
    ground(P),
    \+ priority_rank(P, _).
structural_violation(_, Plan, invalid_prerequisites(Id)) :-
    member(plan_item(Id, _, _, _, Pre, _), Plan),
    \+ ( is_list(Pre), ground(Pre) ).
structural_violation(_, Plan, unknown_prerequisite(Id, P)) :-
    member(plan_item(Id, _, _, _, Pre, _), Plan),
    is_list(Pre),
    member(P, Pre),
    ground(P),
    \+ known_prerequisite(P).
structural_violation(_, Plan, malformed_verification(Id, E)) :-
    member(plan_item(Id, _, _, _, _, Ver), Plan),
    (   is_list(Ver)
    ->  member(E, Ver),
        \+ ( E = verify(K, C), ground(K), ground(C) )
    ;   E = Ver
    ).

%  The prerequisite vocabulary: every term used in prerequisites/2 (only used under \+).
known_prerequisite(P) :-
    prerequisites(_, Ps),
    memberchk(P, Ps).

%! plan_violation(+Table, +Faults, +AbnormalKeys, +Plan, -Violation) is nondet.
%  One violation of the SPEC 7 validity conditions; see plan_check/4.
plan_violation(_, Faults, _, [], empty_plan) :-
    Faults \== [].
plan_violation(_, Faults, _, Plan, not_diagnosed(Id, F)) :-
    member(plan_item(Id, F, _, _, _, _), Plan),
    \+ memberchk(F, Faults).
plan_violation(_, _, _, Plan, unknown_action(Id, A)) :-
    member(plan_item(Id, F, A, _, _, _), Plan),
    \+ action(F, A, _, _).
plan_violation(Table, Faults, _, Plan, priority_too_low(Id, P, Req)) :-
    member(plan_item(Id, F, _, P, _, _), Plan),
    memberchk(F, Faults),
    required_priority(Table, F, Req),
    priority_rank(P, R), priority_rank(Req, RR),
    R > RR.
plan_violation(_, _, _, Plan, no_prerequisites(Id)) :-
    member(plan_item(Id, _, _, _, [], _), Plan).
plan_violation(_, _, Keys, Plan, unverifiable(Id)) :-
    member(plan_item(Id, _, _, _, _, Ver), Plan),
    \+ ( member(verify(K, _), Ver), memberchk(K, Keys) ).
plan_violation(_, _, _, Plan, safety(Id, Con)) :-
    member(plan_item(Id, _, A, _, Pre, _), Plan),
    safety_constraint(A, Con),
    Con = requires(P),
    \+ memberchk(P, Pre).
plan_violation(_, Faults, _, Plan, too_few_actions(F)) :-
    member(F, Faults),
    findall(K, ( member(plan_item(_, F, A, _, _, _), Plan), action(F, A, K, _) ), Ks),
    \+ ( memberchk(inspect, Ks), memberchk(correct, Ks) ).

%! plan_valid(+CaseId, +Plan) is semidet.
%  Plan is valid for the case's diagnosis under the full configuration (C5).
%  Calls engine:diagnose/3 at run time (engine.pl must be loaded).
plan_valid(C, Plan) :-
    engine:diagnose(C, config([deductive, abductive, consistency], [explain(off)]), R),
    R = result(C, _, _, _, _, _),
    R = result(C, _, Diagnoses, _, _, _),
    symptom_table(C, [], Table),
    plan_check_diagnoses(Table, Diagnoses, Plan, []).
