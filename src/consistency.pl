:- module(consistency,
          [ expected/4,
            conflicts/2,
            minimal_hitting_sets/3,
            consistent_diagnoses/3,
            reject/4,
            component_fault/2
          ]).

/** <module> Consistency-based diagnosis (SPEC 4.3.3, eq. 35, dictionary 5.7 and 8.8)

System description (weak "ok" model): if every component whose fault can cause
symptom s is ok, s is absent. A present symptom s therefore yields the
conflict {component(f) | causes(f, s)}. Diagnoses are hitting sets of the
minimal conflicts, mapped to fault classes, filtered by the fault model
(refutation, dictionary 6.3 rule 2, and set exclusion, rule 3).
*/

:- use_module(symptoms).
:- use_module(signatures).
:- use_module(ontology).
:- use_module(abduction).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(option)).

%! component_fault(?Component, ?Fault) is nondet.
%  The fault class of each diagnosable component (fault_class/3).
component_fault(Comp, F) :-
    fault_class(F, _, Comp),
    Comp \== none.

%! expected(?Component, ?Mode, ?Symptom, ?Status) is nondet.
%  The ok model: a component in mode ok predicts Symptom absent for every
%  symptom its fault can cause.
%  Example: expected(lube_system, ok, oil_pressure_low, absent).
expected(Comp, ok, S, absent) :-
    component_fault(Comp, F),
    causes(F, S).

%! conflicts(+Table, -Conflicts) is det.
%  Minimal conflict sets: for each present symptom, the sorted set of
%  components whose ok assumptions together predict it absent; sets that
%  contain another conflict are dropped.
conflicts(Table, Conflicts) :-
    present_set(Table, Present),
    findall(Cs,
            ( member(S, Present),
              findall(Comp, expected(Comp, ok, S, absent), Cs0),
              sort(Cs0, Cs)
            ),
            All),
    minimal_sets(All, Conflicts).

%! minimal_hitting_sets(+Conflicts, +MaxSize, -HittingSets) is det.
%  Every subset-minimal set of at most MaxSize elements that intersects every
%  conflict (Reiter's diagnoses). Recursive: take the first conflict not yet
%  hit, branch on each of its elements.
%  Example: minimal_hitting_sets([[a,b],[b,c],[c,d]], 3, H) gives H = [[a,c],[b,c],[b,d]].
minimal_hitting_sets(Conflicts, Max, HS) :-
    findall(H, hit(Conflicts, [], Max, H), Hs0),
    minimal_sets(Hs0, HS).

hit(Conflicts, Acc, _, H) :-
    \+ ( member(C, Conflicts), \+ intersects(C, Acc) ),   % every conflict hit
    sort(Acc, H).
hit(Conflicts, Acc, K, H) :-
    K > 0,
    first_unhit(Conflicts, Acc, C),
    member(X, C),
    K1 is K - 1,
    hit(Conflicts, [X|Acc], K1, H).

first_unhit([C|_], Acc, C) :-
    \+ intersects(C, Acc).
first_unhit([C|Cs], Acc, U) :-
    intersects(C, Acc),
    first_unhit(Cs, Acc, U).

intersects(C, Acc) :-
    member(X, C),
    memberchk(X, Acc).

%! consistent_diagnoses(+Table, +Opts, -Diagnoses) is det.
%  Fault sets of at most max_faults (1 with multi_fault(off)) that hit every
%  minimal conflict and are not rejected by the fault model; minimal ones only.
%  Sets are enumerated by size over the components in the conflicts, so a
%  superset of a rejected minimal hitting set is still found.
consistent_diagnoses(Table, Opts, Diagnoses) :-
    conflicts(Table, Conflicts),
    (   Conflicts == []
    ->  Diagnoses = []
    ;   max_size(Opts, Max),
        append(Conflicts, Flat),
        sort(Flat, Comps),
        findall(H,
                ( between(1, Max, K),
                  subsets_of_size(K, Comps, Cs),
                  \+ ( member(C, Conflicts), \+ intersects(C, Cs) ),
                  maplist(component_fault, Cs, Fs0),
                  sort(Fs0, H),
                  \+ fault_model_rejects(Table, H, _)
                ),
                Hs),
        minimal_sets(Hs, Diagnoses)
    ).

max_size(Opts, Max) :-
    (   option(multi_fault(off), Opts)
    ->  Max = 1
    ;   option(max_faults(Max), Opts, 3)
    ).

fault_model_rejects(Table, H, refuted(F)) :-
    member(F, H),
    refuted(Table, F).
fault_model_rejects(Table, H, R) :-
    set_excluded(Table, H, R).

%! reject(+Table, +Opts, +FaultSet, -Reason) is nondet.
%  FaultSet is inconsistent with the observations (dictionary 8.8). Reasons:
%  unexplained(S) (a present symptom whose possible causes are all assumed ok;
%  not used with multi_fault(off)), refuted(F) and excluded(F, S).
reject(Table, Opts, H, unexplained(S)) :-
    \+ option(multi_fault(off), Opts),
    present_set(Table, Present),
    member(S, Present),
    \+ ( member(F, H), causes(F, S) ).
reject(Table, _, H, R) :-
    fault_model_rejects(Table, H, R).
