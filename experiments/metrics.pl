:- module(metrics,
          [ classes/1,
            case_outcome/4,
            summarise/2,
            per_class/2,
            confusion/2
          ]).

/** <module> Evaluation metrics (dictionary 5.8, eqs. 36-43 and 52-55)

An outcome is outcome(Case, Label, Predicted, Info) with Info a list of
Key-Value: status, answered, cand_hit, explained, plan, plan_valid,
actions_match, ms. Predicted is the set the result commits to
(engine:predicted_faults/2); [] when the case is unanswered.

Undefined ratios (0/0) are reported as 0 in per-class precision, recall and
F1 and as the atom na in summary rates; the README says so.
*/

:- use_module('../src/case_db').
:- use_module('../src/ontology').
:- use_module('../src/engine').
:- use_module('../src/explain').
:- use_module('../src/planner').
:- use_module('../src/symptoms').
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(option)).
:- use_module(library(aggregate)).

%! classes(-Classes) is det.
%  The 13 classes, F_N included (SPEC 8).
classes(Cs) :-
    findall(F, fault_class(F, _, _), Cs).

%! case_outcome(+Case, +Config, +Opts, -Outcome) is det.
%  Diagnoses Case under Config and scores the result.
case_outcome(C, config(Modes, Opts0), _, outcome(C, Label, Pred, Info)) :-
    label(C, Label),
    statistics(cputime, T0),
    diagnose(C, config(Modes, Opts0), R),
    statistics(cputime, T1),
    Ms is (T1 - T0) * 1000,
    R = result(C, St, _, Ranked, Trace, Plan),
    (   memberchk(St, [normal, diagnosed]) -> Ans = true, predicted_faults(R, Pred) ; Ans = false, Pred = [] ),
    (   member(_-H, Ranked), H == Label -> Hit = true ; Hit = false ),
    (   memberchk(explain(off), Opts0) -> Expl = na
    ;   St \== diagnosed -> Expl = na
    ;   explanation_complete(Trace) -> Expl = true
    ;   Expl = false
    ),
    (   Plan == [] -> PlanFlag = false, Valid = na, Match = na
    ;   PlanFlag = true,
        default_options(Defs), merge_options(Opts0, Defs, Opts),
        symptom_table(C, Opts, Table),
        ( plan_check(Table, Pred, Plan, []) -> Valid = true ; Valid = false ),
        findall(A, member(plan_item(_, _, A, _, _, _), Plan), A0), sort(A0, As),
        expected_actions(C, Exp),
        ( As == Exp -> Match = true ; Match = false )
    ),
    Info = [status-St, answered-Ans, cand_hit-Hit, explained-Expl, plan-PlanFlag,
            plan_valid-Valid, actions_match-Match, ms-Ms].

info(outcome(_, _, _, I), K, V) :- memberchk(K-V, I).

%! summarise(+Outcomes, -Summary) is det.
%  Summary = list of Name-Value: n, exact_match, label_in_candidates,
%  coverage, macro_f1 (mean F1 over the classes that occur in the labels or
%  predictions of Outcomes), micro_f1, hamming_loss, tp, fp, fn, er, pv,
%  actions_match, mean_ms.
summarise(Os, S) :-
    length(Os, N),
    classes(Cs), length(Cs, K),
    count(Os, [outcome(_, L, P, _)]>>(P == L), Exact),
    count(Os, [O]>>info(O, cand_hit, true), Hit),
    count(Os, [O]>>info(O, answered, true), Ans),
    per_class(Os, Rows),
    findall(F1, ( member(row(Cl, TP0, FP0, FN0, _, _, _, F1), Rows), TP0 + FP0 + FN0 > 0, Cl \== none ), F1s),
    sum_list(F1s, SF1), length(F1s, KA), ratio(SF1, KA, Macro),   % classes occurring in the subset
    aggregate_all(sum(TP), member(row(_, TP, _, _, _, _, _, _), Rows), STP),
    aggregate_all(sum(FP), member(row(_, _, FP, _, _, _, _, _), Rows), SFP),
    aggregate_all(sum(FN), member(row(_, _, _, FN, _, _, _, _), Rows), SFN),
    ratio(2 * STP, 2 * STP + SFP + SFN, Micro),
    aggregate_all(sum(D), ( member(outcome(_, L, P, _), Os), sym_diff_size(L, P, D) ), SD),
    ratio(SD, N * K, Ham),
    count(Os, [O]>>info(O, explained, true), Expl),
    count(Os, [O]>>( info(O, explained, E), E \== na ), Diag),
    count(Os, [O]>>info(O, plan_valid, true), Valid),
    count(Os, [O]>>info(O, plan, true), Plans),
    count(Os, [O]>>info(O, actions_match, true), Match),
    aggregate_all(sum(Ms), ( member(O, Os), info(O, ms, Ms) ), SMs),
    ratio(Exact, N, EM), ratio(Hit, N, HR), ratio(Ans, N, Cov),
    ratio_na(Expl, Diag, ER), ratio_na(Valid, Plans, PV), ratio_na(Match, Plans, AM),
    ratio(SMs, N, Mean),
    S = [n-N, exact_match-EM, label_in_candidates-HR, coverage-Cov, macro_f1-Macro,
         micro_f1-Micro, hamming_loss-Ham, tp-STP, fp-SFP, fn-SFN, er-ER, pv-PV,
         actions_match-AM, mean_ms-Mean].

%! per_class(+Outcomes, -Rows) is det.
%  row(Class, TP, FP, FN, TN, Precision, Recall, F1), one-vs-rest on labels.
per_class(Os, Rows) :-
    classes(Cs),
    findall(row(Cl, TP, FP, FN, TN, P, R, F1),
            ( member(Cl, Cs),
              count(Os, [outcome(_, L, Pr, _)]>>( memberchk(Cl, L), memberchk(Cl, Pr) ), TP),
              count(Os, [outcome(_, L, Pr, _)]>>( \+ memberchk(Cl, L), memberchk(Cl, Pr) ), FP),
              count(Os, [outcome(_, L, Pr, _)]>>( memberchk(Cl, L), \+ memberchk(Cl, Pr) ), FN),
              length(Os, N), TN is N - TP - FP - FN,
              ratio(TP, TP + FP, P), ratio(TP, TP + FN, R),
              ratio(2 * TP, 2 * TP + FP + FN, F1)
            ),
            Rows).

%! confusion(+Outcomes, -Rows) is det.
%  For single-label cases: Rows = list of True-Counts, Counts a list of
%  Column-N over the 13 classes plus insufficient_evidence and
%  inconsistent_observations. A case whose prediction has several faults
%  counts once in each of their columns.
confusion(Os, Rows) :-
    classes(Cs),
    append(Cs, [insufficient_evidence, inconsistent_observations], Cols),
    findall(T-Counts,
            ( member(T, Cs),
              findall(O, ( member(O, Os), O = outcome(_, [T], _, _) ), TOs),
              findall(Col-Cnt, ( member(Col, Cols), col_count(TOs, Col, Cnt) ), Counts)
            ),
            Rows).

col_count(Os, Col, N) :-
    (   memberchk(Col, [insufficient_evidence, inconsistent_observations])
    ->  count(Os, [O]>>info(O, status, Col), N)
    ;   count(Os, [outcome(_, _, P, _)]>>memberchk(Col, P), N)
    ).

count(Os, G, N) :-
    aggregate_all(count, ( member(O, Os), call(G, O) ), N).

sym_diff_size(L, P, D) :-
    subtract(L, P, A), subtract(P, L, B),
    length(A, NA), length(B, NB), D is NA + NB.

ratio(A, B, R) :-
    D is B,
    (   D =:= 0 -> R = 0 ; R is A / D ).
ratio_na(A, B, R) :-
    D is B,
    (   D =:= 0 -> R = na ; R is A / D ).
