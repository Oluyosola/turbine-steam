:- module(evidence,
          [ symptom_evidence/4,
            weight/4,
            evidence/4,
            evidence/5,
            confidence/4,
            confidence/5
          ]).

/** <module> Evidence score and relative confidence (SPEC 4.6, eqs. 30, 31, 51)

A heuristic ranking score, not a probability. It ranks candidates that a
logic mode has already derived and never creates one. Definitions in
dictionary 8.7.

Opts: threshold_scale(K) (limits are scaled as in thresholds:band/7) and
weights(Primary, Supporting), default weights(1.0, 0.5).
*/

:- use_module(case_db).
:- use_module(thresholds).
:- use_module(symptoms).
:- use_module(signatures).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(option)).

%! symptom_evidence(+Case, +Table, +Opts, -Evidence) is det.
%  Evidence = list of Symptom-E_i with E_i > 0 (eq. 51, dictionary 8.7), for a
%  table from symptoms:symptom_table/3.
%  Example: a present symptom gives S-1.0; t_b = 100 (borderline, edge 95,
%  warn 105) gives bearing_temp_high-0.5.
symptom_evidence(C, Table, Opts, Evidence) :-
    regime_of(C, R),
    option(threshold_scale(K), Opts, 1.0),
    findall(S-E,
            ( member(s(S, St, D), Table),
              e_i(St, S, D, R, K, E),
              E > 0
            ),
            Evidence).

%! e_i(+Status, +Symptom, +Detail, +Regime, +K, -E) is semidet.
%  Eq. 51 as defined in dictionary 8.7: 1 for a present symptom, the
%  borderline fraction for a borderline one, 0 otherwise.
e_i(present(_), _, _, _, _, 1.0).
e_i(borderline, S, detail(X, threshold(Key, normal_edge, N, _), _), R, K, E) :-
    symptom_keys(S, Parts),
    member(Key-Dirs, Parts),
    borderline_fraction(Key, Dirs, R, K, N, X, E).     % one row per key has edge N
e_i(St, _, _, _, _, 0.0) :-
    St \= present(_),
    St \== borderline.

%! borderline_fraction(+Key, +Dirs, +Regime, +K, +N, +X, -E) is semidet.
%  E = distance of X beyond the normal edge N / distance from N to the
%  (scaled) warn limit, capped at 1.
borderline_fraction(Key, Dirs, R, K, N, X, E) :-
    limit(Key, Sel, Dir, N, W, _, _, _),
    memberchk(Dir, Dirs),
    regime_selected(Sel, R),
    W1 is N + K * (W - N),
    side_value(Dir, X, V),
    abs(W1 - N) > 0,
    E0 is abs(V - N) / abs(W1 - N),
    E is min(1.0, E0).

side_value(high, X, X).
side_value(low, X, X).
side_value(abs_high, X, V) :- V is abs(X).

%! weight(+Fault, +Symptom, +Opts, -W) is semidet.
%  Weight of Symptom for Fault: primary or supporting weight from
%  weights(P, S) in Opts (default 1.0 and 0.5, dictionary 6.2).
weight(F, S, Opts, W) :-
    (   memberchk(weights(P, Sup), Opts) -> true ; P = 1.0, Sup = 0.5 ),   % option/3 defaults only single-argument options
    role(F, S, Role),
    (   Role == primary -> W = P ; W = Sup ).

%! evidence(+Evidence, +FaultSet, +Opts, -E) is det.
%  Eq. 30 over a set (dictionary 8.7): the sum, over the symptoms caused by some
%  fault in FaultSet, of the largest w(f, s) times e_s.
%  Example: evidence([bearing_temp_high-1.0], [fl_lubrication], [], E) gives E = 0.5.
evidence(Ev, H, Opts, E) :-
    evidence(Ev, [], H, Opts, E).

%! evidence(+Evidence, +Borderline, +FaultSet, +Opts, -E) is det.
%  As evidence/4; symptoms in Borderline count at most at the supporting
%  weight (dictionary 8.18).
evidence(Ev, Bl, H, Opts, E) :-
    findall(Best,
            ( member(S-Es, Ev),
              aggregate_all(max(W), ( member(F, H), weight(F, S, Opts, W) ), Wmax0),
              cap(S, Bl, Opts, Wmax0, Wmax),
              Best is Wmax * Es
            ),
            Parts),
    sum_list(Parts, E).

%! confidence(+Evidence, +Candidates, +Opts, -Scored) is det.
%  Eq. 31: Scored = list of C-FaultSet, C = E(H) / (sum of E over Candidates + eps).
%  Relative to the candidates of this case only.
confidence(Ev, Cands, Opts, Scored) :-
    confidence(Ev, [], Cands, Opts, Scored).

%! confidence(+Evidence, +Borderline, +Candidates, +Opts, -Scored) is det.
%  As confidence/4 with the borderline symptoms capped at the supporting weight.
confidence(Ev, Bl, Cands, Opts, Scored) :-
    maplist(set_evidence(Ev, Bl, Opts), Cands, Es),
    sum_list(Es, Total),
    ref(epsilon, Eps),
    maplist(normalise(Total, Eps), Es, Cands, Scored).

set_evidence(Ev, Bl, Opts, H, E) :-
    evidence(Ev, Bl, H, Opts, E).

normalise(Total, Eps, E, H, C-H) :-
    C is E / (Total + Eps).

cap(S, Bl, Opts, W0, W) :-
    (   memberchk(S, Bl)
    ->  ( memberchk(weights(_, Sup), Opts) -> true ; Sup = 0.5 ),
        W is min(W0, Sup)
    ;   W = W0
    ).
