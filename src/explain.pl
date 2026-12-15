:- module(explain,
          [ explanation_complete/1,
            print_explanation/1,
            print_explanation/2,
            print_plan/2,
            write_trace_term/2
          ]).

/** <module> Explanation facility (SPEC 6)

Turns the machine-readable trace of a result into a numbered, plain-English
explanation, and checks that a trace is complete (drives ER, eq. 42).
*/

:- use_module(case_db).
:- use_module(ontology).
:- use_module(signatures).
:- use_module(planner).
:- use_module(defaults).
:- use_module(library(lists)).
:- use_module(library(apply)).

%! explanation_complete(+Trace) is semidet.
%  SPEC 6: at least one symptom or missing step; every diagnosed fault has a
%  rule_fired step or appears in an abduction or consistency_diagnoses step
%  (Phase 1.1, AUD-09); a conclusion step; and,
%  unless the result is normal, a plan step when the case was diagnosed.
explanation_complete(Trace) :-
    ( memberchk(step(symptom, _), Trace) ; memberchk(step(missing, _), Trace) ), !,  % CUT: green — semidet test, the disjunction only checks existence
    memberchk(step(conclusion, conclusion(Status, Ds, _)), Trace),
    append(Ds, Fs0), sort(Fs0, Fs),
    forall(( member(F, Fs), F \== fn_normal ), derived(Trace, F)),
    (   Status == diagnosed
    ->  memberchk(step(plan, [_|_]), Trace)
    ;   true
    ).

derived(Trace, F) :-
    memberchk(step(rule_fired, rule(_, F, _)), Trace), !.  % CUT: green — semidet existence test
derived(Trace, F) :-
    memberchk(step(abduction, candidates(Hs)), Trace),
    member(H, Hs), memberchk(F, H), !.                      % CUT: green — semidet existence test
derived(Trace, F) :-                                       % Phase 1.1, AUD-09: consistency provenance
    memberchk(step(consistency_diagnoses, candidates(Hs)), Trace),
    member(H, Hs), memberchk(F, H), !.                      % CUT: green — semidet existence test

%! print_explanation(+Result) is det.
%  print_explanation/2 on the current output.
print_explanation(R) :-
    current_output(S),
    print_explanation(S, R).

%! print_explanation(+Stream, +Result) is det.
%  Numbered plain-English explanation built from the trace of Result:
%  observations -> indicators (with equation numbers) -> symptoms (with
%  thresholds and sources) -> rules -> abductive and consistency reasoning ->
%  score interpretation -> conclusion -> recommended actions.
print_explanation(S, result(C, Status, _, _, Trace, Plan)) :-
    regime_of(C, Regime),
    format(S, "Explanation for case ~w (stated regime: ~w)~n~n", [C, Regime]),
    nb_setval(expl_n, 0),
    forall(member(Step, Trace), explain_step(S, Step)),
    (   Status == diagnosed
    ->  nl(S), print_plan(S, Plan)
    ;   true
    ).

item(S, Fmt, Args) :-
    nb_getval(expl_n, N0), N is N0 + 1, nb_setval(expl_n, N),
    format(S, "~w. ", [N]),
    format(S, Fmt, Args),
    nl(S).

explain_step(S, step(observations, Obs)) :-
    length(Obs, N),
    findall(T, ( member(V=X, Obs), var_text(V, X, T) ), Ts),
    atomic_list_concat(Ts, ', ', Txt),
    item(S, "Observations (~w): ~w.", [N, Txt]).
explain_step(S, step(missing, [])) :-
    item(S, "All core variables are observed.", []).
explain_step(S, step(missing, Ms)) :-
    Ms = [_|_],
    atomic_list_concat(Ms, ', ', Txt),
    item(S, "Missing core variables (treated as unknown, never as normal): ~w.", [Txt]).
explain_step(S, step(sensor_check, none)) :-
    item(S, "Sensor check: no frozen, impossible, disagreeing or residual-inconsistent sensor.", []).
explain_step(S, step(sensor_check, suspect(V, R))) :-
    reason_text(R, RT),
    item(S, "Sensor check: ~w is suspect (~w); symptoms that depend on it are discounted.", [V, RT]).
explain_step(S, step(indicator, indicator(N, X, eq(E)))) :-
    item(S, "Indicator ~w = ~4g (eq. ~w).", [N, X, E]).
explain_step(S, step(symptom, symptom(Name, St, T))) :-
    status_text(St, ST),
    threshold_text(T, TT),
    item(S, "Symptom ~w: ~w~w.", [Name, ST, TT]).
explain_step(S, step(symptom, not_evaluated(Name, R))) :-
    item(S, "Symptom ~w not evaluated (~w): it neither confirms nor refutes.", [Name, R]).
explain_step(S, step(default, applied(Id))) :-
    default_rule(Id, Txt),
    item(S, "Default ~w holds: ~w.", [Id, Txt]).
explain_step(S, step(default, exception(Id, R))) :-
    item(S, "Exception to default ~w, established by ~w.", [Id, R]).
explain_step(S, step(default, severe_kept(Id, Sym))) :-
    item(S, "Safety rule: ~w stays severe although default ~w has an exception.", [Sym, Id]).
explain_step(S, step(default, off)) :-
    item(S, "Defaults and exceptions are switched off in this configuration.", []).
explain_step(S, step(trip_test, O)) :-
    item(S, "Overspeed trip test: ~w.", [O]).
explain_step(S, step(rule_fired, rule(R, F, Supp))) :-
    fault_class(F, Name, _),
    item(S, "Rule ~w fired: ~w (~w), supported by ~w.", [R, F, Name, Supp]).
explain_step(S, step(abduction, candidates([]))) :-
    item(S, "Abduction: no set of at most the allowed size explains every present symptom.", []).
explain_step(S, step(abduction, candidates(Hs))) :-
    Hs = [_|_],
    item(S, "Abduction: minimal fault sets that explain every present symptom without contradicting a normal one: ~w.", [Hs]).
explain_step(_, step(consistency_diagnoses, candidates([]))).
explain_step(S, step(consistency_diagnoses, candidates(Hs))) :-
    Hs = [_|_],
    item(S, "Consistency-based diagnoses: minimal fault sets consistent with every observation that hit every conflict: ~w.", [Hs]).
explain_step(S, step(consistency, consistency(conflicts(Cs), rejected(Rs)))) :-
    item(S, "Consistency check: conflict sets ~w; rejected candidates ~w.", [Cs, Rs]).
explain_step(S, step(evidence, evidence(scores(Ss), note(heuristic)))) :-
    findall(T, ( member(Sc-H, Ss), format(atom(T), "~w: ~3f", [H, Sc]) ), Ts),
    atomic_list_concat(Ts, '; ', Txt),
    item(S, "Relative confidence (a heuristic evidence score, not a probability): ~w.", [Txt]).
explain_step(S, step(unexplained, Ss)) :-
    item(S, "Present symptoms not explained by the conclusion: ~w.", [Ss]).
explain_step(S, step(coverage, kappa(K, Min, suspect(Sus)))) :-
    item(S, "Observation coverage kappa = ~3f (minimum ~w for a normal conclusion; suspect sensors excluded: ~w).", [K, Min, Sus]).
explain_step(_, step(watch, [])).
explain_step(S, step(watch, Ws)) :-
    Ws = [_|_],
    item(S, "Watch items (borderline, not alarms): ~w.", [Ws]).
explain_step(S, step(conclusion, conclusion(St, Ds, ambiguous(A)))) :-
    conclusion_text(St, Ds, A, Txt),
    item(S, "Conclusion: ~w", [Txt]).
explain_step(_, step(plan, _)).
explain_step(S, step(plan_basis, B)) :-
    item(S, "The plan follows from: ~w.", [B]).

var_text(V, X, T) :-
    (   variable(V, Sym, _, Unit, _)
    ->  format(atom(T), "~w = ~w ~w", [Sym, X, Unit])
    ;   format(atom(T), "~w = ~w", [V, X])
    ).

reason_text(frozen, 'signal frozen').
reason_text(impossible(X, Lo-Hi), T) :- format(atom(T), "value ~w outside the physical range ~w..~w", [X, Lo, Hi]).
reason_text(implausible(R), T) :- format(atom(T), "implausible: ~w", [R]).
reason_text(disagreement(D), T) :- format(atom(T), "redundant probes disagree by ~3f (eq. 50)", [D]).
reason_text(power_residual(R), T) :- format(atom(T), "power residual ~3f (eq. 47)", [R]).

status_text(present(L), T) :- format(atom(T), "PRESENT (~w)", [L]).
status_text(borderline, 'borderline (watch)').
status_text(absent, absent).
status_text(unknown, 'unknown (input missing or untrusted)').
status_text(transient, 'transient (explained by the regime, default d2)').
status_text(expected, 'expected (explained by the regime, default d3)').

threshold_text(threshold(K, Level, L, Src), T) :-
    format(atom(T), "; ~w compared with the ~w limit ~w [source: ~w]", [K, Level, L, Src]).
threshold_text(flag(F), T) :- format(atom(T), "; from flag ~w", [F]).
threshold_text(physical_range, '; against the physical ranges').
threshold_text(none, '').

conclusion_text(normal, _, _, 'normal operation (F_N): no symptom present and coverage is sufficient.').
conclusion_text(insufficient_evidence, _, _, 'insufficient evidence: the system does not conclude normal operation.').
conclusion_text(inconsistent_observations, _, _, 'inconsistent observations: no fault set consistent with the observations explains the present symptoms; check the instrumentation.').
conclusion_text(diagnosed, Ds, false, T) :-
    format(atom(T), "diagnosed ~w.", [Ds]).
conclusion_text(diagnosed, Ds, true, T) :-
    format(atom(T), "ambiguous: the candidates ~w are tied and all are kept.", [Ds]).

%! print_plan(+Stream, +Plan) is det.
%  The maintenance plan, ending with the decision-support disclaimer.
print_plan(S, Plan) :-
    format(S, "Corrective-maintenance plan (advisory)~n", []),
    forall(member(plan_item(Id, F, A, P, Pre, Ver), Plan),
           print_item(S, plan_item(Id, F, A, P, Pre, Ver))),
    forall(member(alternative_plan(Hyps, Common, Cond, Disc, safety(SL)), Plan),
           print_alternatives(S, Hyps, Common, Cond, Disc, SL)),
    disclaimer(D),
    format(S, "~w~n", [D]).

print_item(S, plan_item(Id, F, A, P, Pre, Ver)) :-
    action(F, A, Kind, Desc),
    format(S, "  ~w [~w] ~w (~w, ~w): ~w~n      prerequisites: ~w~n      verify: ~w~n",
           [Id, P, A, F, Kind, Desc, Pre, Ver]).

%  Phase 1.1, AUD-10: tied hypotheses are alternatives, not simultaneous faults.
print_alternatives(S, Hyps, Common, Cond, Disc, SL) :-
    format(S, "~nThe diagnosis is ambiguous between the alternative hypotheses ~w.~n", [Hyps]),
    format(S, "These are alternatives, not confirmed simultaneous faults. ", []),
    (   Common == []
    ->  format(S, "No fault is common to all of them.~n", [])
    ;   format(S, "The items above concern ~w, common to all of them.~n", [Common])
    ),
    format(S, "Do now, to resolve the ambiguity:~n", []),
    forall(member(discriminate(Item, measure(Vs)), Disc),
           ( print_item(S, Item),
             (   Vs == [] -> true
             ;   format(S, "      measure or restore: ~w~n", [Vs])
             ) )),
    forall(member(conditional(H, Items), Cond),
           ( format(S, "Only if hypothesis ~w is confirmed:~n", [H]),
             forall(member(I, Items), print_item(S, I)) )),
    format(S, "Safety: no corrective action of an unconfirmed hypothesis is to be executed", []),
    findall(A-C, member(safety(A, C), SL), ACs),
    (   ACs == [] -> format(S, ".~n", [])
    ;   format(S, "; constraints: ~w.~n", [ACs])
    ).

%! write_trace_term(+File, +Result) is det.
%  Writes the result, including its trace, as a Prolog term to File.
write_trace_term(File, Result) :-
    setup_call_cleanup(open(File, write, Out),
                       ( portray_clause(Out, Result) ),
                       close(Out)).
