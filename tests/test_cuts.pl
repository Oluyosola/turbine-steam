:- use_module('../src/case_db').
:- use_module('../src/symptoms').
:- use_module('../src/numeric').
:- use_module('../src/steam_props').
:- use_module('../src/engine').
:- use_module('../src/explain').
:- use_module('../src/trace_sld').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

/*  SPEC rule 6: for every predicate with a % CUT, the solution set with the cut
    equals the solution set of the same definition without it. Each cut-free
    reference copy below is the source clause with the cut removed. Real-valued
    answers are compared after rounding to 1e-9.
*/

load_handmade_c :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

rset(Template, Goal, Set) :-
    findall(R, ( call(Goal), round_term(Template, R) ), L),
    sort(L, Set).

round_term(X, Y) :- number(X), !, Y is round(X * 1.0e9) / 1.0e9.   % CUT: green — test helper, numbers only
round_term(X, Y) :- compound(X), !, X =.. [F|As], maplist(round_term, As, Bs), Y =.. [F|Bs].  % CUT: green — test helper
round_term(X, X).

%  Cut-free copies (numeric.pl, steam_props.pl).
ip_nc([X0-Y0, X1-Y1|_], X, Y) :- X >= X0, X =< X1, lerp(X0, Y0, X1, Y1, X, Y).
ip_nc([_|Rest], X, Y) :- ip_nc(Rest, X, Y).
iip_nc([X0-Y0, X1-Y1|_], Y, X) :- Y >= Y0, Y =< Y1, lerp(Y0, X0, Y1, X1, Y, X).
iip_nc([_|Rest], Y, X) :- iip_nc(Rest, Y, X).
ir_nc([X0-V0, X1-V1|_], X, Vs) :- X >= X0, X =< X1, maplist(lc(X0, X1, X), V0, V1, Vs).
ir_nc([_|Rest], X, Vs) :- ir_nc(Rest, X, Vs).
lc(X0, X1, X, Y0, Y1, Y) :- lerp(X0, Y0, X1, Y1, X, Y).
br_nc([X0-_, X1-_|_], X, X0, X1) :- X >= X0, X =< X1.
br_nc([_|Rest], X, X0, X1) :- br_nc(Rest, X, X0, X1).
sh_nc(P, T, H, S) :-
    findall(Pk, steam_props:sh(Pk, 300, _, _), Ps0), sort(Ps0, Ps),
    findall(Pk-Pk, member(Pk, Ps), PP),
    br_nc(PP, P, P0, P1),
    steam_props:at_pressure(P0, T, H0, S0),
    steam_props:at_pressure(P1, T, H1, S1),
    (   P1 =:= P0 -> H = H0, S = S0
    ;   lerp(P0, H0, P1, H1, P, H), lerp(P0, S0, P1, S1, P, S)
    ).

table([0-0, 1-10, 2-30, 3-35]).
rows([0-[0, 1], 1-[10, 3], 2-[30, 4]]).

%  Cases that exercise every kind of symptom status.
cut_case(full_load, []).
cut_case(full_load, [t_b=110, p_o=missing, v_rms=5, v_rms_2=2, f_v=missing]).
cut_case(startup,   [n_r=1800, v_rms=5, v_rms_2=5, p_ex=18]).
cut_case(trip_test, [n_r=3340, x_v=30]).
cut_case(part_load, [p_in=54, t_in=440, f_v=25, p_sh=21, t_l_out=40]).

hm_case(C) :- case(C, _, _), sub_atom(C, 0, _, _, hm_).

:- begin_tests(cuts, [setup(load_handmade_c)]).

test(interp_pairs, [forall(member(X, [0, 0.5, 1, 1.5, 2, 3, 4]))]) :-
    table(T),
    rset(Y, interp_pairs(T, X, Y), A), rset(Y, ip_nc(T, X, Y), B), A == B.
test(inverse_interp_pairs, [forall(member(Y, [0, 5, 10, 20, 30, 35, 40]))]) :-
    table(T),
    rset(X, inverse_interp_pairs(T, Y, X), A), rset(X, iip_nc(T, Y, X), B), A == B.
test(interp_rows, [forall(member(X, [0, 0.5, 1, 2, 2.5]))]) :-
    rows(R),
    rset(V, interp_rows(R, X, V), A), rset(V, ir_nc(R, X, V), B), A == B.
test(superheated_bracket, [forall(( member(P, [5.0, 5.5, 6.0, 6.4, 7.0, 7.5]),
                                    member(T, [300, 420, 450, 480, 600]) ))]) :-
    rset(H-S, superheated(P, T, H, S), A), rset(H-S, sh_nc(P, T, H, S), B), A == B.

% case_db:add_fact/1: the cut-free version gives the same single effect,
% because case_fact/1 and the directive clause never overlap.
test(add_fact_disjoint) :-
    \+ ( case_db:case_fact(T), T = (:- _) ).

% symptoms:symptom_detail/5 commits with once/1 when the symptom is bound.
test(symptom_detail_once, [forall(( cut_case(R, Obs), symptom_name(S) ))]) :-
    make_case(t_cut, R, Obs, [vacuum_established=false]),
    findall(St-D, symptoms:symptom_detail_(t_cut, S, [], St, D), Without),
    findall(St-D, symptom_detail(t_cut, S, [], St, D), With),
    length(Without, N), N =< 1,
    With == Without.

% explain:explanation_complete/1 and derived/2 are semidet tests: with and
% without the cuts they succeed for the same traces.
ec_nc(T) :-
    ( memberchk(step(symptom, _), T) ; memberchk(step(missing, _), T) ),
    memberchk(step(conclusion, conclusion(St, Ds, _)), T),
    append(Ds, Fs0), sort(Fs0, Fs),
    forall(( member(F, Fs), F \== fn_normal ), d_nc(T, F)),
    ( St == diagnosed -> memberchk(step(plan, [_|_]), T) ; true ).
d_nc(T, F) :- memberchk(step(rule_fired, rule(_, F, _)), T).
d_nc(T, F) :- memberchk(step(abduction, candidates(Hs)), T), member(H, Hs), memberchk(F, H).
d_nc(T, F) :- memberchk(step(consistency_diagnoses, candidates(Hs)), T), member(H, Hs), memberchk(F, H).

test(explanation_complete, [forall(( hm_case(C), member(Drop, [none, plan, conclusion, rule_fired, symptom, abduction, consistency_diagnoses]) ))]) :-
    full_config(Cfg), diagnose(C, Cfg, result(_, _, _, _, T0, _)),
    exclude([step(K, _)]>>(K == Drop), T0, T),
    ( explanation_complete(T) -> A = yes ; A = no ),
    ( ec_nc(T) -> B = yes ; B = no ),
    A == B.

% trace_sld: the control-construct cuts select the clause for the construct;
% the traced solutions equal the solutions of calling the goal directly.
sld_goal(C, rules_deductive:fault_rule(_, _, C, _)).
sld_goal(C, symptoms:symptom(C, _, _)).
sld_goal(C, indicators:indicator(C, power_residual, _)).

test(solve_traced, [forall(( member(C, [hm_00, hm_05, hm_07, hm_02]), sld_goal(C, G) ))]) :-
    findall(G, call(G), Direct0), msort(Direct0, Direct),
    findall(G, solve_traced(G, 50, _), Traced0), msort(Traced0, Traced),
    Direct == Traced.

:- end_tests(cuts).
