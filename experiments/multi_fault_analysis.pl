/** <module> Multiple-fault failure analysis (read-only)

    swipl -g analyse_failures -t halt experiments/multi_fault_analysis.pl

Diagnoses the locked cases with the full system (C5), exactly as
run_all.pl does, and analyses two groups:

  group 1  Test C cases whose union-credit prediction differs from the label
           (the historical exact-match failures)
  group 2  cases, in any test, that are correct under union credit but not
           under strict ambiguity-aware exact match (docs/METRICS_AUDIT.md)

For each case it reports the symptoms, fired rules, abductive and
consistency candidates, rejections, evidence scores, and a counterfactual
check of the true label set H*: does H* cover every present symptom, is any
fault of H* refuted, does H* fail set exclusion, and which accepted proper
subset of H* removes it by subset-minimality. The counterfactual is computed
here only; the diagnostic engine is not changed.

Writes results/v2/analysis/multi_fault_failures.txt (per-case detail) and
results/v2/analysis/multi_fault_failures.csv (one row per case).
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module('../src/case_db').
:- use_module('../src/engine').
:- use_module('../src/symptoms').
:- use_module('../src/signatures').
:- use_module('../src/rules_deductive').
:- use_module('../src/abduction').
:- use_module('../src/consistency').
:- use_module(metrics).
:- use_module('../src/evidence').
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(csv)).

%! analyse_failures is det.
analyse_failures :-
    clear_cases,
    load_cases('data/cases_handmade.pl'),
    load_cases('data/cases_locked.pl'),
    full_config(Cfg),
    findall(C, ( case(C, _, _), sub_atom(C, 0, _, _, lk_) ), Cases),
    findall(C-O, ( member(C, Cases), case_outcome(C, Cfg, [], O) ), COs),
    findall(C, ( member(C-O, COs), meta(C, mechanisms(_), test('C')),
                 O = outcome(_, L, P, _), P \== L ), G1),
    findall(C, ( member(C-O, COs), O = outcome(_, L, P, _), P == L,
                 ambiguity_summary([O], S), memberchk(strict_exact_match-0, S) ), G2),
    make_directory_path('results/v2/analysis'),
    setup_call_cleanup(open('results/v2/analysis/multi_fault_failures.txt', write, Out),
        ( format(Out, "Multiple-fault failure analysis, full system (C5), locked set~n", []),
          format(Out, "Group 1 (union-credit failures in Test C): ~w cases~n", [G1]),
          format(Out, "Group 2 (union-credit correct, strict incorrect): ~w~n~n", [G2]),
          forall(member(C, G1), case_block(Out, group1, C, Cfg)),
          forall(member(C, G2), case_block(Out, group2, C, Cfg)) ),
        close(Out)),
    findall(Row, ( ( member(C, G1), G = group1 ; member(C, G2), G = group2 ),
                   case_row(G, C, Cfg, Row) ), Rows),
    csv_write_file('results/v2/analysis/multi_fault_failures.csv',
                   [row(group, case, test, regime, sigma, label, mechanisms, concluded,
                        label_covers, label_refuted, label_excluded, dominating_subsets,
                        uncovered_present, unobservable_faults, cause)|Rows]),
    length(G1, N1), length(G2, N2),
    format("group 1: ~w cases, group 2: ~w cases; see results/v2/analysis/~n", [N1, N2]).

%  ------------------------------------------------------------ analysis of one case

facts(C, Cfg, F) :-
    diagnose(C, Cfg, result(_, St, Ds, Rk, _, _)),
    label(C, L),
    case(C, R, _),
    meta(C, mechanisms(Ms), test(T)),
    meta(C, missing(Miss), noise(Sig)),
    symptom_table(C, [], Tab),
    present_set(Tab, Present),
    findall(S-St1, ( member(s(S, St1, _), Tab), St1 \== absent ), NonAbsent),
    findall(S-Why, not_evaluated(C, S, Why), NotEval),
    findall(Rid-Fa, fault_rule(Rid, Fa, C, [], _), Fired),
    abduce(Tab, [], Abd),
    conflicts(Tab, Conf),
    consistent_diagnoses(Tab, [], CD),
    findall([Fa2]-Why3, ( member(_-Fa2, Fired), once(reject(Tab, [], [Fa2], Why3)) ), RejDed0),
    sort(RejDed0, RejDed),
    counterfactual(Tab, Present, L, CF0),
    symptom_evidence(C, Tab, [], Ev),
    findall(S9, tab_status(Tab, S9, borderline), Bl),
    evidence(Ev, Bl, L, [], EL),
    ( Ds = [Top|_] -> evidence(Ev, Bl, Top, [], ET) ; ET = na ),
    CF0 = cf(A1, A2, A3, A4, A5, A6), CF = cf(A1, A2, A3, A4, A5, A6, EL, ET),
    F = f(C, T, R, Sig, Miss, L, Ms, St, Ds, Rk, Present, NonAbsent, NotEval, Fired,
          Abd, Conf, CD, RejDed, CF).

%  counterfactual(+Tab, +Present, +Label, -CF)
%  CF = cf(Covers, Refuted, Excluded, Dominating, Uncovered, Unobservable)
counterfactual(Tab, Present, L, cf(Covers, Refuted, Excluded, Dominating, Uncovered, Unobs)) :-
    (   covers(L, Present) -> Covers = yes ; Covers = no ),
    findall(F, ( member(F, L), refuted(Tab, F) ), Refuted),
    findall(X, set_excluded(Tab, L, X), Excluded),
    findall(S, ( member(S, Present), \+ ( member(F, L), causes(F, S) ) ), Uncovered),
    findall(Sub, ( proper_nonempty_subset(L, Sub),
                   covers(Sub, Present),
                   \+ ( member(F, Sub), refuted(Tab, F) ),
                   \+ set_excluded(Tab, Sub, _) ),
            Dominating),
    findall(F-Prim, ( member(F, L), primary_status(Tab, F, Prim), Prim \= present ), Unobs).

proper_nonempty_subset(L, Sub) :-
    length(L, N), N1 is N - 1, between(1, N1, K),
    subsets_of_size(K, L, Sub).

%  primary_status(+Tab, +F, -P): present if some mechanism group of F is fully
%  present; otherwise the statuses of F's primary symptoms.
primary_status(Tab, F, P) :-
    (   mechanism(_, F, Ss), forall(member(S, Ss), tab_status(Tab, S, present(_)))
    ->  P = present
    ;   findall(S-St, ( mechanism(_, F, Ss), member(S, Ss),
                        ( tab_status(Tab, S, St) -> true ; St = not_evaluated ) ), P0),
        sort(P0, P)
    ).

%  cause(+F, -Cause): root-cause class from the counterfactual.
cause(f(_, _, _, _, _, _, _, St, _, _, _, _, _, _, _, _, _, _,
        cf(Covers, Refuted, Excluded, Dominating, Uncovered, Unobs, _, _)), Cause) :-
    (   St \== diagnosed
    ->  Cause = abstained
    ;   Excluded \== []
    ->  Cause = kb_exclusion
    ;   Uncovered \== []
    ->  Cause = unexplained_symptom
    ;   Unobs \== [], Refuted \== []
    ->  Cause = unobservable_and_refuted
    ;   Unobs \== []
    ->  Cause = unobservable_fault
    ;   Covers == yes, Refuted == [], Dominating \== []
    ->  Cause = subset_minimality
    ;   Cause = other
    ).

%  ------------------------------------------------------------ output

case_block(Out, G, C, Cfg) :-
    facts(C, Cfg, F),
    F = f(C, T, R, Sig, Miss, L, Ms, St, Ds, Rk, Present, NonAbsent, NotEval, Fired,
          Abd, Conf, CD, RejDed, CF),
    cause(F, Cause),
    format(Out, "=== ~w (~w) test ~w, regime ~w, noise sigma ~w~n", [C, G, T, R, Sig]),
    format(Out, "label (expected fault set): ~w~n", [L]),
    format(Out, "injected mechanisms: ~w~n", [Ms]),
    format(Out, "missing variables: ~w~n", [Miss]),
    format(Out, "status: ~w; concluded sets: ~w~n", [St, Ds]),
    format(Out, "ranked (relative confidence): ~w~n", [Rk]),
    format(Out, "present symptoms: ~w~n", [Present]),
    format(Out, "non-absent symptoms (status): ~w~n", [NonAbsent]),
    format(Out, "not evaluated: ~w~n", [NotEval]),
    format(Out, "fired deductive rules: ~w~n", [Fired]),
    format(Out, "abductive candidates: ~w~n", [Abd]),
    format(Out, "conflicts: ~w~n", [Conf]),
    format(Out, "consistency-based diagnoses: ~w~n", [CD]),
    format(Out, "deductive singletons rejected (reason): ~w~n", [RejDed]),
    CF = cf(Covers, Refuted, Excluded, Dominating, Uncovered, Unobs, EL, ET),
    format(Out, "counterfactual on the label set:~n", []),
    format(Out, "  evidence E(label set) = ~4f; E(first concluded set) = ~4f (eq. 30, before normalisation)~n", [EL, ET]),
    format(Out, "  covers every present symptom: ~w; uncovered: ~w~n", [Covers, Uncovered]),
    format(Out, "  refuted label faults: ~w; set-exclusion failures: ~w~n", [Refuted, Excluded]),
    format(Out, "  label faults without a complete present mechanism: ~w~n", [Unobs]),
    format(Out, "  accepted proper subsets (remove the label set by minimality): ~w~n", [Dominating]),
    format(Out, "cause class: ~w~n~n", [Cause]).

case_row(G, C, Cfg, row(G, C, T, R, Sig, LA, MA, DA, Covers, RA, EA, DomA, UA, UnA, Cause)) :-
    facts(C, Cfg, F),
    F = f(C, T, R, Sig, _, L, Ms, _, Ds, _, _, _, _, _, _, _, _, _,
          cf(Covers, Refuted, Excluded, Dominating, Uncovered, Unobs, _, _)),
    cause(F, Cause),
    maplist([X, A]>>format(atom(A), '~w', [X]),
            [L, Ms, Ds, Refuted, Excluded, Dominating, Uncovered, Unobs],
            [LA, MA, DA, RA, EA, DomA, UA, UnA]).
