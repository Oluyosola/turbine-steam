:- module(abduction,
          [ present_set/2,
            refuted/2,
            set_excluded/3,
            covers/2,
            abduce/3,
            minimal_sets/2,
            subsets_of_size/3
          ]).

/** <module> Abductive diagnosis (SPEC 4.3.2, eq. 34, dictionary 5.7, 6.3 and 8.9-8.10)

H is an explanation iff (a) every present symptom is caused by a fault in H,
(b) no fault in H is refuted, (c) H passes set-level exclusion, and (d) H is
subset-minimal among the sets satisfying (a)-(c), with |H| =< max_faults.
unknown, borderline, transient and expected statuses neither confirm nor
refute. All predicates read a table from symptoms:symptom_table/3.
*/

:- use_module(symptoms).
:- use_module(signatures).
:- use_module(ontology).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(option)).

%! present_set(+Table, -Present) is det.
%  Obs+: the sorted list of present symptoms.
present_set(Table, Present) :-
    findall(S, tab_status(Table, S, present(_)), P0),
    sort(P0, Present).

%! refuted(+Table, ?Fault) is nondet.
%  Dictionary 6.3 rule 2: every mechanism group of Fault has an absent member.
%  Example: at the design point every fault is refuted.
refuted(Table, F) :-
    fault(F),
    forall(mechanism(_, F, Ss),
           ( member(S, Ss), tab_status(Table, S, absent) )).

%! set_excluded(+Table, +FaultSet, -Reason) is nondet.
%  Dictionary 6.3 rule 3: some f in FaultSet excludes a present symptom that
%  no other member of FaultSet causes. Reason = excluded(F, S).
set_excluded(Table, H, excluded(F, S)) :-
    member(F, H),
    excludes(F, S),
    tab_status(Table, S, present(_)),
    \+ ( member(G, H), G \== F, causes(G, S) ).  % closed relations over a ground set

%! covers(+FaultSet, +Symptoms) is semidet.
%  Every symptom is caused by some fault of FaultSet.
covers(H, Ss) :-
    forall(member(S, Ss), ( member(F, H), causes(F, S) )).

%! abduce(+Table, +Opts, -Explanations) is det.
%  The abductive explanations, smallest first. Opts: max_faults(K) (default 3)
%  and multi_fault(on|off). With multi_fault(off) (dictionary 8.9) the result
%  is every singleton {f} that is not refuted, passes exclusion and causes at
%  least one present symptom.
%  Example: with only oil_pressure_low present, Explanations = [[fl_lubrication]].
abduce(Table, Opts, Explanations) :-
    present_set(Table, Present),
    candidate_faults(Table, Present, Fs),
    (   Present == []
    ->  Explanations = []
    ;   option(multi_fault(off), Opts)
    ->  findall([F],
                ( member(F, Fs), \+ set_excluded(Table, [F], _) ),
                Explanations)
    ;   option(max_faults(Max), Opts, 3),
        search(1, Max, Table, Present, Fs, [], E0),
        maplist(sort, E0, Explanations)
    ).

%  Faults that cause at least one present symptom and are not refuted.
candidate_faults(Table, Present, Fs) :-
    findall(F,
            ( fault(F),
              once(( member(S, Present), causes(F, S) )),
              \+ refuted(Table, F)
            ),
            Fs).

%  search(+K, +Max, +Table, +Present, +Fs, +Acc, -All): sets of size K..Max,
%  each kept only if no accepted set is a subset of it (minimality).
search(K, Max, Table, Present, Fs, Acc, All) :-
    (   K > Max
    ->  All = Acc
    ;   search_size(K, Max, Table, Present, Fs, Acc, All)
    ).

search_size(K, Max, Table, Present, Fs, Acc, All) :-
    findall(H,
            ( subsets_of_size(K, Fs, H),
              \+ ( member(A, Acc), subset(A, H) ),
              covers(H, Present),
              \+ set_excluded(Table, H, _)
            ),
            New),
    append(Acc, New, Acc1),
    K1 is K + 1,
    search(K1, Max, Table, Present, Fs, Acc1, All).

%! subsets_of_size(+K, +List, -Subset) is nondet.
%  Subsets of List with K elements, in list order.
%  Example: subsets_of_size(2, [a,b,c], S) gives [a,b], [a,c], [b,c].
subsets_of_size(0, _, []).
subsets_of_size(K, [X|Xs], [X|S]) :-
    K > 0,
    K1 is K - 1,
    subsets_of_size(K1, Xs, S).
subsets_of_size(K, [_|Xs], S) :-
    K > 0,
    subsets_of_size(K, Xs, S).

%! minimal_sets(+Sets, -Minimal) is det.
%  The members of Sets (sorted lists) with no proper subset in Sets.
minimal_sets(Sets, Minimal) :-
    sort(Sets, S1),
    include(no_proper_subset_in(S1), S1, Minimal).

no_proper_subset_in(Sets, H) :-
    \+ ( member(A, Sets), A \== H, subset(A, H) ).
