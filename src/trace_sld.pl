:- module(trace_sld,
          [ solve_traced/3,
            print_trace/1,
            print_trace/2
          ]).

/** <module> SLD resolution traces (SPEC 4.7)

solve_traced(Goal, Depth, Trace) is a meta-interpreter over the clauses of
rules_deductive.pl, symptoms.pl and indicators.pl, plus the fact lookups in
case_db.pl and signatures.pl. Each resolution step records the selected goal,
the clause head used (renamed apart), the most general unifier restricted to
the goal's variables, and the new resolvent. Other goals are called directly
and recorded as builtin(G). Goals deeper than Depth are also called directly
and recorded as depth_limit(G).

Steps on branches that fail are discarded with the branch, so Trace is the
successful SLD derivation. Control: conjunction, disjunction, if-then-else,
once/1 and \+ are interpreted; findall/3, forall/2 and aggregate_all/3 are
called as builtins.
*/

:- use_module(library(lists)).

interpreted_module(rules_deductive).
interpreted_module(symptoms).
interpreted_module(indicators).
interpreted_module(case_db).
interpreted_module(signatures).

%! solve_traced(+Goal, +Depth, -Trace) is nondet.
%  Goal may be module-qualified; unqualified goals are resolved in
%  rules_deductive. Trace is a list of
%    resolve(Level, Goal, Head, mgu(Bindings), resolvent(Goals))
%    builtin(Level, Goal)   depth_limit(Level, Goal)
%  Example: solve_traced(fault_rule(R, F, hm_00, S), 20, T) fails (no rule fires
%  at the design point); see USER_GUIDE.md for a firing case.
solve_traced(M:G, Depth, Trace) :- !,          % CUT: green — the two clauses split qualified and unqualified goals
    solve(M:G, 0, Depth, Trace, []).
solve_traced(G, Depth, Trace) :-
    solve(rules_deductive:G, 0, Depth, Trace, []).

solve(_:true, _, _, T, T) :- !.                 % CUT: green — true has exactly one proof
solve(M:(A, B), L, D, T0, T) :- !,              % CUT: green — control construct, not a user clause
    solve(M:A, L, D, T0, T1),
    solve(M:B, L, D, T1, T).
solve(M:(C -> A ; B), L, D, T0, T) :- !,        % CUT: green — control construct
    (   solve(M:C, L, D, T0, T1)
    ->  solve(M:A, L, D, T1, T)
    ;   solve(M:B, L, D, T0, T)
    ).
solve(M:(C *-> A ; B), L, D, T0, T) :- !,       % CUT: green — control construct
    (   solve(M:C, L, D, T0, T1)
    *-> solve(M:A, L, D, T1, T)
    ;   solve(M:B, L, D, T0, T)
    ).
solve(M:(A ; B), L, D, T0, T) :- !,             % CUT: green — control construct
    (   solve(M:A, L, D, T0, T)
    ;   solve(M:B, L, D, T0, T)
    ).
solve(M:(C -> A), L, D, T0, T) :- !,            % CUT: green — control construct
    (   solve(M:C, L, D, T0, T1)
    ->  solve(M:A, L, D, T1, T)
    ).
solve(M:once(G), L, D, T0, T) :- !,             % CUT: green — control construct
    once(solve(M:G, L, D, T0, T)).
solve(M:(\+ G), _, _, T, T) :- !,               % CUT: green — control construct
    \+ M:G.
solve(M:G, L, D, T0, T) :-
    user_predicate(M:G, Def),
    !,                                          % CUT: green — user_predicate/2 is semidet; the next clause is for the other goals
    (   L >= D
    ->  call(M:G),
        T0 = [depth_limit(L, G)|T]
    ;   copy_term(G, G0),
        clause(Def:G, Body),
        bindings(G0, G, Bs0),
        copy_term(Bs0-G-Body, Bs-H-B),         % snapshot of the unifier at this step
        L1 is L + 1,
        T0 = [resolve(L, G0, H, mgu(Bs), resolvent(B))|T1],
        solve(Def:Body, L1, D, T1, T)
    ).
solve(M:G, L, _, [builtin(L, G)|T], T) :-
    call(M:G).

%  user_predicate(+M:G, -DefModule): G is defined by a clause in an interpreted module.
user_predicate(M:G, Def) :-
    callable(G),
    G \= _:_,
    (   predicate_property(M:G, imported_from(Def0))
    ->  Def = Def0
    ;   Def = M
    ),
    interpreted_module(Def),
    predicate_property(Def:G, number_of_clauses(_)),
    \+ predicate_property(Def:G, foreign).

%  bindings(+Before, +After, -Bindings): Arg_i = Value for each argument of the
%  selected goal that the unification bound or changed.
bindings(Before, After, Bs) :-
    Before =.. [_|As0],
    After  =.. [_|As1],
    findall(N=V,
            ( nth1(N, As0, A0), nth1(N, As1, V), \+ A0 =@= V ),
            Bs).

%! print_trace(+Trace) is det.
print_trace(T) :-
    current_output(S),
    print_trace(S, T).

%! print_trace(+Stream, +Trace) is det.
%  One line per step, indented by resolution depth.
print_trace(S, T) :-
    forall(nth1(I, T, Step), print_step(S, I, Step)).

print_step(S, I, resolve(L, G, H, mgu(Bs), resolvent(B))) :-
    Ind is 2 * L,
    format(S, "~w~t~5|~*c?- ~q~n", [I, Ind, 0' , G]),
    format(S, "~t~5|~*c   clause: ~q :- ~q~n", [Ind, 0' , H, B]),
    format(S, "~t~5|~*c   mgu (argument = value): ~q~n", [Ind, 0' , Bs]).
print_step(S, I, builtin(L, G)) :-
    Ind is 2 * L,
    format(S, "~w~t~5|~*c?- ~q   [called directly]~n", [I, Ind, 0' , G]).
print_step(S, I, depth_limit(L, G)) :-
    Ind is 2 * L,
    format(S, "~w~t~5|~*c?- ~q   [depth limit: called directly]~n", [I, Ind, 0' , G]).
