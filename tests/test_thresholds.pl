:- use_module('../src/thresholds').
:- use_module('../src/ontology').
:- use_module(library(plunit)).
:- use_module(library(lists)).

% A row is well formed when its limits are ordered for its direction.
ordered(high, N, W, S)     :- N =< W, W =< S.
ordered(abs_high, N, W, S) :- 0 =< N, N =< W, W =< S.
ordered(low, N, W, S)      :- N >= W, W >= S.

delta(X, D) :- D is 1.0e-6 * max(1, abs(X)).

some_regime(all, full_load).
some_regime(only([R|_]), R).
some_regime(except(Ex), R) :- regime(R), \+ memberchk(R, Ex), !.

:- begin_tests(thresholds).

test(rows_ordered, [forall(limit(K, _, D, N, W, S, _, _))]) :-
    (   ordered(D, N, W, S) -> true
    ;   format(user_error, "bad row ~w~n", [K]), fail
    ).

test(status_codes, [forall(limit(_, _, _, _, _, _, St, _))]) :-
    memberchk(St, [s, l, a]).

% Band edges (dictionary 4.0): a limit value belongs to the less severe band.
% Checked for single-row high/abs_high keys at limit - d, limit, limit + d.
test(edges_high, [forall(( limit(K, Sel, high, N, W, S, _, _),
                           \+ ( limit(K, Sel, Dir2, _, _, _, _, _), Dir2 \== high ) ))]) :-
    some_regime(Sel, R),
    delta(S, Ds), delta(W, Dw),
    Sp is S + Ds, classify(K, R, Sp, present(severe)),
    classify(K, R, S, St1), St1 \== present(severe),
    (   W < S -> classify(K, R, S, present(warn)) ; true ),
    Wp is W + Dw, ( Wp =< S -> classify(K, R, Wp, present(warn)) ; true ),
    classify(K, R, W, St2), St2 \= present(_),
    (   N < W -> classify(K, R, W, borderline) ; true ),
    delta(N, Dn), Nm is N - Dn, classify(K, R, Nm, absent),
    classify(K, R, N, absent).

test(edges_low_p_o) :-
    classify(p_o, full_load, 0.7, present(warn)),
    classify(p_o, full_load, 0.6999, present(severe)),
    classify(p_o, full_load, 1.0, borderline),
    classify(p_o, full_load, 0.9999, present(warn)),
    classify(p_o, full_load, 1.3, absent),
    classify(p_o, full_load, 1.2999, borderline).

test(two_sided_worst) :-
    classify(p_in, full_load, 60, absent),
    classify(p_in, full_load, 64, borderline),
    classify(p_in, full_load, 54, present(warn)),
    classify(p_in, full_load, 67, present(severe)).

test(abs_high_negative) :-
    classify(speed_error, full_load, -0.015, present(warn)),
    classify(z_ax, full_load, -0.5, present(severe)).

test(empty_borderline) :-                        % w_oil: normal edge = warn level
    classify(w_oil, full_load, 100, absent),
    classify(w_oil, full_load, 100.001, present(warn)).

test(n_r_full_load) :-
    classify(n_r, full_load, 3300, present(warn)),
    classify(n_r, full_load, 3300.5, present(severe)).
test(n_r_trip_test_pass) :-
    classify(n_r, trip_test, 3300, absent),
    classify(n_r, trip_test, 3333, absent).
test(n_r_trip_test_late) :-
    classify(n_r, trip_test, 3334, present(severe)).

test(scaling_less_sensitive) :-
    classify(t_b, full_load, 106, 1.0, present(warn)),
    classify(t_b, full_load, 106, 1.2, borderline).

test(unknown_key_fails, [fail]) :-
    classify(no_such_key, full_load, 1, _).

test(core_count) :-
    findall(V, core_variable(V), Vs), length(Vs, 23),
    forall(member(V, Vs), variable(V, _, _, _, _)).

test(physical_ranges_cover_variables) :-
    forall(variable(V, _, _, _, _), physical_range(V, _, _)).

test(thirteen_classes) :-
    findall(F, fault_class(F, _, _), Fs), length(Fs, 13),
    findall(F, fault(F), Ab), length(Ab, 12).

:- end_tests(thresholds).
