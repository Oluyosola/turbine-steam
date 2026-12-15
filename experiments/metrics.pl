:- module(metrics,
          [ classes/1,
            case_outcome/4,
            summarise/2,
            per_class/2,
            confusion/2,
            per_class_ext/2,
            summarise_ext/2,
            outcome_type/2,
            ambiguity_summary/2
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
%  Diagnoses Case under Config and scores the result. Info also carries
%  diagnoses-Ds (the concluded fault sets, used by the ambiguity metrics; added
%  in the technical-validation phase, no effect on the original metrics).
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
        R = result(_, _, Diags, _, _, _),
        ( plan_check_diagnoses(Table, Diags, Plan, []) -> Valid = true ; Valid = false ),   % Phase 1.1, AUD-10
        plan_items(Plan, PlanItems),
        findall(A, member(plan_item(_, _, A, _, _, _), PlanItems), A0), sort(A0, As),
        expected_actions(C, Exp),
        ( As == Exp -> Match = true ; Match = false )
    ),
    R = result(_, _, Diagnoses, _, _, _),
    Info = [status-St, answered-Ans, cand_hit-Hit, explained-Expl, plan-PlanFlag,
            plan_valid-Valid, actions_match-Match, ms-Ms, diagnoses-Diagnoses].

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

%  ---------------------------------------------------------------------------
%  Extensions added in the technical-validation phase (docs/METRICS_AUDIT.md).
%  The predicates above are unchanged; their outputs are the historical metrics.
%  ---------------------------------------------------------------------------

%! per_class_ext(+Outcomes, -Rows) is det.
%  As per_class/2 with per-class accuracy appended (eq. 36):
%  row(Class, TP, FP, FN, TN, Precision, Recall, F1, Accuracy),
%  Accuracy = (TP + TN) / N, 0 when N = 0.
%  Example: two outcomes, one correct [fb_bearing] and one [fl_lubrication]
%  predicted as [fb_bearing], give for fb_bearing TP 1, FP 1, TN 0, accuracy 0.5.
per_class_ext(Os, Rows) :-
    length(Os, N),
    per_class(Os, Rows0),
    findall(row(Cl, TP, FP, FN, TN, P, R, F1, Acc),
            ( member(row(Cl, TP, FP, FN, TN, P, R, F1), Rows0),
              ratio(TP + TN, N, Acc) ),
            Rows).

%! summarise_ext(+Outcomes, -Summary) is det.
%  summarise/2 followed by: macro_accuracy (mean per-class accuracy over the
%  classes that occur in the labels or predictions, the same class set as
%  macro_f1) and the ambiguity-aware metrics of ambiguity_summary/2.
summarise_ext(Os, S) :-
    summarise(Os, S0),
    per_class_ext(Os, Rows),
    findall(A, ( member(row(_, TP, FP, FN, _, _, _, _, A), Rows), TP + FP + FN > 0 ), As),
    sum_list(As, SA), length(As, KA), ratio(SA, KA, MacroAcc),
    ambiguity_summary(Os, Amb),
    append([S0, [macro_accuracy-MacroAcc], Amb], S).

%! outcome_type(+Outcome, -Type) is det.
%  The kind of conclusion the system reached, independent of the label:
%    normal                     status normal
%    single                     one concluded set with one fault
%    unambiguous_multi          one concluded set with several faults
%    alt_single                 several tied sets, all single faults
%    alt_multi                  several tied sets, at least one with several faults
%    insufficient_evidence      abstained: too little evidence
%    inconsistent_observations  abstained: no consistent explanation
%  The system produces diagnostic conclusions, not confirmed physical faults.
outcome_type(O, T) :-
    info(O, status, St),
    (   St == diagnosed
    ->  info(O, diagnoses, Ds),
        diagnosed_type(Ds, T)
    ;   T = St
    ).

diagnosed_type([H], T) :-
    (   H = [_] -> T = single ; T = unambiguous_multi ).
diagnosed_type(Ds, T) :-
    Ds = [_, _|_],
    (   forall(member(H, Ds), H = [_]) -> T = alt_single ; T = alt_multi ).

unambiguous_type(T) :- memberchk(T, [normal, single, unambiguous_multi]).
ambiguous_type(T)   :- memberchk(T, [alt_single, alt_multi]).
abstained_type(T)   :- memberchk(T, [insufficient_evidence, inconsistent_observations]).

%  The concluded sets of an outcome: [[fn_normal]] for normal, [] when abstained.
concluded_sets(O, Ds) :-
    outcome_type(O, T),
    (   T == normal -> Ds = [[fn_normal]]
    ;   abstained_type(T) -> Ds = []
    ;   info(O, diagnoses, Ds)
    ).

%! ambiguity_summary(+Outcomes, -Summary) is det.
%  Ambiguity-aware metrics (docs/METRICS_AUDIT.md §3). Denominators:
%    strict_exact_match         correct unambiguous conclusions / all cases
%    unambiguous_accuracy       correct unambiguous conclusions / unambiguous conclusions
%    ambiguous_hit_rate         ambiguous conclusions whose tied sets include the label
%                               / ambiguous conclusions
%    ambiguity_rate             ambiguous conclusions / all cases
%    abstention_rate            abstentions / all cases (split into
%                               insufficient_rate and inconsistent_rate)
%    mean_tie_size              mean number of tied sets / ambiguous conclusions
%    uniform_choice_exact       (correct unambiguous + sum over ambiguous of
%                               [label among k tied sets] / k) / all cases: a
%                               hypothetical convention (a uniform pick among
%                               tied sets), not a probability of correctness
%    n_<type>                   count of each outcome type
%  Rates with an empty denominator are na.
ambiguity_summary(Os, S) :-
    length(Os, N),
    findall(T, ( member(O, Os), outcome_type(O, T) ), Ts),
    findall(Ty-K, ( member(Ty, [normal, single, unambiguous_multi, alt_single, alt_multi,
                                insufficient_evidence, inconsistent_observations]),
                    aggregate_all(count, member(Ty, Ts), K) ), Counts),
    count(Os, [O]>>( outcome_type(O, T1), unambiguous_type(T1) ), NU),
    count(Os, [O]>>( outcome_type(O, T1), ambiguous_type(T1) ), NA),
    count(Os, [O]>>( outcome_type(O, T1), abstained_type(T1) ), NAb),
    count(Os, [O]>>( outcome_type(O, T1), unambiguous_type(T1), O = outcome(_, L, _, _),
                     concluded_sets(O, [H]), H == L ), CU),
    count(Os, [O]>>( outcome_type(O, T1), ambiguous_type(T1), O = outcome(_, L, _, _),
                     concluded_sets(O, Ds), memberchk(L, Ds) ), CA),
    aggregate_all(sum(K1), ( member(O, Os), outcome_type(O, T2), ambiguous_type(T2),
                             concluded_sets(O, Ds2), length(Ds2, K1) ), SumK),
    aggregate_all(sum(F), ( member(O, Os), outcome_type(O, T3), ambiguous_type(T3),
                            O = outcome(_, L3, _, _), concluded_sets(O, Ds3),
                            length(Ds3, K3), ( memberchk(L3, Ds3) -> F is 1 / K3 ; F = 0 ) ), SumF),
    count(Os, [O]>>outcome_type(O, insufficient_evidence), NI),
    count(Os, [O]>>outcome_type(O, inconsistent_observations), NC),
    ratio_na(CU, N, Strict),
    ratio_na(CU, NU, UAcc),
    ratio_na(CA, NA, AHit),
    ratio_na(NA, N, ARate),
    ratio_na(NAb, N, AbRate),
    ratio_na(NI, N, IRate),
    ratio_na(NC, N, CRate),
    ratio_na(SumK, NA, MeanK),
    ratio_na(CU + SumF, N, Uniform),
    findall(Key-V, ( member(Ty-V, Counts), atom_concat(n_, Ty, Key) ), CountKeys),
    append([ [ strict_exact_match-Strict, unambiguous_accuracy-UAcc,
               ambiguous_hit_rate-AHit, ambiguity_rate-ARate,
               abstention_rate-AbRate, insufficient_rate-IRate, inconsistent_rate-CRate,
               mean_tie_size-MeanK, uniform_choice_exact-Uniform ],
             CountKeys ], S).
