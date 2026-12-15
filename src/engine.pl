:- module(engine,
          [ diagnose/3,
            default_options/1,
            full_config/1,
            predicted_faults/2
          ]).

/** <module> Inference engine: diagnose/3 (SPEC 4, dictionary 8.6-8.10)

Runs the instrumentation check, the symptom layer, the selected logic modes,
consistency rejection, ranking and planning, and records the trace of SPEC 6.

Result = result(CaseId, Status, Diagnoses, Ranked, Trace, Plan):
  Status     diagnosed | normal | insufficient_evidence | inconsistent_observations
  Diagnoses  the conclusion: the top-ranked fault set, or every set tied with
             it (the case is then flagged ambiguous); [[fn_normal]] for normal;
             [] when nothing is concluded
  Ranked     every surviving candidate as Score-FaultSet, best first. Score is
             the relative confidence C (eq. 31), or unscored with evidence(off)
  Trace      list of step/2 terms; [] with explain(off)
  Plan       plan_item/6 terms for the predicted faults; [] unless diagnosed.
             For tied hypotheses: items for the common faults plus one
             alternative_plan/5 term (planner.pl, Phase 1.1, AUD-10)

Steps that SPEC 6 writes with more than two arguments are wrapped so every
step is step/2: step(consistency, consistency(conflicts(Cs), rejected(Rs))),
step(consistency_diagnoses, candidates(Ds)) (the consistency-mode diagnoses, Phase 1.1),
step(evidence, evidence(scores(Ss), note(heuristic))),
step(conclusion, conclusion(Status, FaultSets, ambiguous(Bool))).
*/

:- use_module(case_db).
:- use_module(ontology).
:- use_module(thresholds).
:- use_module(indicators).
:- use_module(symptoms).
:- use_module(defaults).
:- use_module(signatures).
:- use_module(rules_deductive).
:- use_module(abduction).
:- use_module(consistency).
:- use_module(evidence).
:- use_module(planner).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(option)).
:- use_module(library(pairs)).

%! default_options(-Opts) is det.
%  Values used for any option that Config does not set.
default_options([ evidence(on), defaults(on), explain(on), multi_fault(on),
                  threshold_scale(1.0), coverage_min(Kmin), max_faults(3),
                  weights(1.0, 0.5) ]) :-
    ref(coverage_min, Kmin).

%! full_config(-Config) is det.
%  The full system (configuration C5).
full_config(config([deductive, abductive, consistency], [])).

%! predicted_faults(+Result, -Faults) is det.
%  The faults the result commits to: the union of the Diagnoses sets.
%  [fn_normal] for normal, [] when nothing is concluded.
predicted_faults(result(_, _, Diagnoses, _, _, _), Faults) :-
    append(Diagnoses, F0),
    sort(F0, Faults).

%! diagnose(+CaseId, +Config, -Result) is det.
%  Config = config(Modes, Options), SPEC 4.1. Options also accept
%  max_faults(K) and weights(Primary, Supporting).
%  Example: diagnose(hm_00, config([deductive], []), R) gives
%  R = result(hm_00, normal, [[fn_normal]], [1.0-[fn_normal]], _, []).
diagnose(C, config(Modes, Opts0), Result) :-
    check_config(Modes, Opts0),
    (   case(C, _, _) -> true ; existence_error(case, C) ),
    default_options(Defs),
    merge_options(Opts0, Defs, Opts),
    symptom_table(C, Opts, Table),
    present_set(Table, Present),
    run_modes(C, Modes, Opts, Table, Fired, Abd, Cons),
    candidates(Opts, Fired, Abd, Cons, Cands0),
    rejections(Modes, Table, Opts, Cands0, Rejected),
    pairs_keys(Rejected, RejSets),
    subtract(Cands0, RejSets, Cands),
    symptom_evidence(C, Table, Opts, Ev),
    rank(Table, Opts, Ev, Cands, Ranked0, Top),
    effective_coverage(C, Opts, Kappa, Missing, Suspect),
    option(coverage_min(Kmin), Opts),
    conclude(Modes, Ranked0, Top, Present, Kappa, Kmin, Status, Diagnoses, Ranked),
    R0 = result(C, Status, Diagnoses, Ranked, [], []),
    predicted_faults(R0, Pred),
    basis(Pred, Fired, Abd, Cons, Basis),
    (   Status == diagnosed
    ->  make_plan_for_diagnoses(C, Table, Diagnoses, Basis, Plan)   % Phase 1.1, AUD-10
    ;   Plan = []
    ),
    (   option(explain(on), Opts)
    ->  build_trace(t(C, Modes, Opts, Table, Fired, Abd, Cons, Rejected, Ranked,
                      Present, Kappa, Kmin, Missing, Suspect, Status, Diagnoses,
                      Plan, Basis),
                    Trace)
    ;   Trace = []
    ),
    Result = result(C, Status, Diagnoses, Ranked, Trace, Plan).

%  ---------------------------------------------------------------- config

check_config(Modes, Opts) :-
    must_be(list, Modes),
    must_be(list, Opts),
    forall(member(M, Modes), check_mode(M)),
    forall(member(O, Opts), check_option(O)).

check_mode(M) :-
    must_be(atom, M),
    (   memberchk(M, [deductive, abductive, consistency])
    ->  true
    ;   domain_error(diagnosis_mode, M)
    ).

check_option(O) :-
    (   option_domain(O)
    ->  true
    ;   domain_error(diagnose_option, O)
    ).

option_domain(evidence(V))    :- memberchk(V, [on, off]).
option_domain(defaults(V))    :- memberchk(V, [on, off]).
option_domain(explain(V))     :- memberchk(V, [on, off]).
option_domain(multi_fault(V)) :- memberchk(V, [on, off]).
option_domain(threshold_scale(K)) :- number(K), K > 0.
option_domain(coverage_min(K))    :- number(K), K >= 0, K =< 1.
option_domain(max_faults(K))      :- integer(K), K >= 1.
option_domain(weights(P, S))      :- number(P), number(S), P >= 0, S >= 0.

%  ---------------------------------------------------------------- modes

%! run_modes(+Case, +Modes, +Opts, +Table, -Fired, -Abd, -Cons) is det.
%  Runs the selected modes: Fired = Fault-RuleId-Support for each deductive
%  rule that fires; Abd = abductive explanations; Cons = cons(Conflicts,
%  Diagnoses) or none.
run_modes(C, Modes, Opts, Table, Fired, Abd, Cons) :-
    (   memberchk(deductive, Modes)
    ->  findall(F-R-S, fault_rule(R, F, C, Opts, S), Fired)
    ;   Fired = []
    ),
    (   memberchk(abductive, Modes)
    ->  abduce(Table, Opts, Abd)
    ;   Abd = []
    ),
    (   memberchk(consistency, Modes)
    ->  conflicts(Table, Conflicts),
        consistent_diagnoses(Table, Opts, Ds),
        Cons = cons(Conflicts, Ds)
    ;   Cons = none
    ).

%! candidates(+Opts, +Fired, +Abd, +Cons, -Cands) is det.
%  The union of all modes.
candidates(Opts, Fired, Abd, Cons, Cands) :-
    findall([F], member(F-_-_, Fired), Ded),
    (   Cons = cons(_, Ds) -> true ; Ds = [] ),
    append([Ded, Abd, Ds], All0),
    maplist(sort, All0, All),
    (   option(multi_fault(off), Opts)
    ->  include(singleton, All, All1)
    ;   All1 = All
    ),
    sort(All1, Cands).

singleton([_]).

%! rejections(+Modes, +Table, +Opts, +Cands, -Rejected) is det.
%  FaultSet-Reason for
%  each candidate the consistency mode finds inconsistent (first reason).
rejections(Modes, Table, Opts, Cands, Rejected) :-
    (   memberchk(consistency, Modes)
    ->  findall(H-Reason,
                ( member(H, Cands), once(reject(Table, Opts, H, Reason)) ),
                Rejected)
    ;   Rejected = []
    ).

%  ---------------------------------------------------------------- ranking

%! rank(+Table, +Opts, +Ev, +Cands, -Ranked, -Top) is det.
%  SPEC 4.5. Keys: safety
%  (0 first), size, then -C; ties keep alphabetical order and form Top.
rank(Table, Opts, Ev, Cands, Ranked, Top) :-
    (   option(evidence(on), Opts)
    ->  findall(S, tab_status(Table, S, borderline), Bl),
        confidence(Ev, Bl, Cands, Opts, Scored)
    ;   findall(unscored-H, member(H, Cands), Scored)
    ),
    map_list_to_pairs(rank_key(Table), Scored, Keyed),
    keysort(Keyed, Sorted),
    pairs_values(Sorted, Ranked),
    (   Sorted = [K0-_|_]
    ->  findall(H, ( member(K-(_-H), Sorted), same_key(K, K0) ), Top)
    ;   Top = []
    ).

rank_key(Table, Score-H, key(Safety, Size, Neg)) :-
    (   safety_severe(Table, H) -> Safety = 0 ; Safety = 1 ),
    length(H, Size),
    (   number(Score) -> Neg is -Score ; Neg = 0 ).

same_key(key(S, N, A), key(S, N, B)) :-
    abs(A - B) < 1.0e-9.

safety_severe(Table, H) :-
    member(F, H),
    safety_class(F),
    role(F, S, primary),                 % dictionary 8.19
    tab_status(Table, S, present(severe)).

%! conclude(+Modes, +Ranked0, +Top, +Present, +Kappa, +Kmin, -Status, -Diagnoses, -Ranked) is det.
%  Dictionary 6.4 and 8.6.
conclude(Modes, Ranked0, Top, Present, Kappa, Kmin, Status, Diagnoses, Ranked) :-
    (   Ranked0 = [_|_]
    ->  Status = diagnosed, Diagnoses = Top, Ranked = Ranked0
    ;   Present = [_|_], memberchk(consistency, Modes)
    ->  Status = inconsistent_observations, Diagnoses = [], Ranked = []
    ;   Present = [_|_]
    ->  Status = insufficient_evidence, Diagnoses = [], Ranked = []
    ;   Kappa >= Kmin
    ->  Status = normal, Diagnoses = [[fn_normal]], Ranked = [1.0-[fn_normal]]
    ;   Status = insufficient_evidence, Diagnoses = [], Ranked = []
    ).

%! basis(+Pred, +Fired, +Abd, +Cons, -Basis) is det.
%  Fault-Why for the plan trace.
basis(Pred, Fired, Abd, Cons, Basis) :-
    findall(F-Why,
            ( member(F, Pred),
              F \== fn_normal,
              findall(rule(R), member(F-R-_, Fired), Rs),
              (   member(H, Abd), memberchk(F, H) -> As = [abduction] ; As = [] ),
              (   Cons = cons(_, Ds), member(H2, Ds), memberchk(F, H2)
              ->  Cs = [consistency] ; Cs = [] ),
              append([Rs, As, Cs], Why)
            ),
            Basis).

%  ---------------------------------------------------------------- trace

%! build_trace(+State, -Trace) is det.
%  The step/2 terms of SPEC 6 from the state of one diagnose/3 call.
build_trace(t(C, Modes, Opts, Table, Fired, Abd, Cons, Rejected, Ranked,
              Present, Kappa, Kmin, Missing, Suspect, Status, Diagnoses,
              Plan, Basis),
            Trace) :-
    findall(V=X, obs(C, V, X), Obs),
    sensor_steps(C, Opts, SensorSteps),
    findall(step(indicator, indicator(N, X, eq(E))),
            ( indicator_eq(N, E), indicator(C, N, X) ),
            IndSteps),
    findall(step(symptom, symptom(S, St, T)),
            member(s(S, St, detail(_, T, _)), Table),
            SymSteps),
    findall(step(symptom, not_evaluated(S, R)),
            not_evaluated(C, S, R),
            NotEvalSteps),
    default_steps(C, Opts, Table, DefSteps),
    trip_steps(C, TripSteps),
    findall(step(rule_fired, rule(R, F, S)), member(F-R-S, Fired), RuleSteps),
    (   memberchk(abductive, Modes)
    ->  AbdSteps = [step(abduction, candidates(Abd))]
    ;   AbdSteps = []
    ),
    (   Cons = cons(Conflicts, ConsDs)
    ->  ConsSteps = [step(consistency, consistency(conflicts(Conflicts), rejected(Rejected))),
                     step(consistency_diagnoses, candidates(ConsDs))]   % Phase 1.1, AUD-09
    ;   ConsSteps = []
    ),
    (   option(evidence(on), Opts), Ranked = [_|_], Status == diagnosed
    ->  EvSteps = [step(evidence, evidence(scores(Ranked), note(heuristic)))]
    ;   EvSteps = []
    ),
    unexplained_steps(Present, Diagnoses, UnexSteps),
    findall(S, tab_status(Table, S, borderline), Watch),
    (   Diagnoses = [_, _|_] -> Amb = true ; Amb = false ),
    plan_items(Plan, PlanItems),
    findall(Id, member(plan_item(Id, _, _, _, _, _), PlanItems), PlanIds),
    (   Status == diagnosed
    ->  PlanSteps = [step(plan, PlanIds), step(plan_basis, Basis)]
    ;   PlanSteps = []
    ),
    append([ [ step(observations, Obs),
               step(missing, Missing) ],
             SensorSteps, IndSteps, SymSteps, NotEvalSteps, DefSteps, TripSteps,
             RuleSteps, AbdSteps, ConsSteps, EvSteps, UnexSteps,
             [ step(coverage, kappa(Kappa, Kmin, suspect(Suspect))),
               step(watch, Watch),
               step(conclusion, conclusion(Status, Diagnoses, ambiguous(Amb))) ],
             PlanSteps
           ], Trace).

sensor_steps(C, Opts, Steps) :-
    findall(step(sensor_check, suspect(V, R)), suspect_sensor(C, V, Opts, R), Steps0),
    (   Steps0 == []
    ->  Steps = [step(sensor_check, none)]
    ;   Steps = Steps0
    ).

default_steps(C, Opts, Table, Steps) :-
    (   defaults_on(Opts)
    ->  findall(Step,
                ( default_rule(Id, _),
                  (   default_exception(Id, C, R)
                  *-> Step = step(default, exception(Id, R))
                  ;   Step = step(default, applied(Id))
                  )
                ),
                S0),
        findall(step(default, severe_kept(Id, S)),
                ( member(s(S, _, detail(_, _, Notes)), Table),
                  member(severe_kept(Id, _), Notes)
                ),
                S1),
        append(S0, S1, Steps)
    ;   Steps = [step(default, off)]
    ).

trip_steps(C, Steps) :-
    (   trip_test_outcome(C, Outcome)
    ->  Steps = [step(trip_test, Outcome)]
    ;   Steps = []
    ).

%  Present symptoms that no fault of the conclusion causes.
unexplained_steps(Present, Diagnoses, Steps) :-
    append(Diagnoses, Fs),
    findall(S, ( member(S, Present), \+ ( member(F, Fs), causes(F, S) ) ), Unex),
    (   Unex == [] -> Steps = [] ; Steps = [step(unexplained, Unex)] ).
