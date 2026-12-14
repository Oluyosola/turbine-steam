:- use_module('../experiments/metrics').
:- use_module('../src/case_db').
:- use_module(library(plunit)).
:- use_module(library(lists)).

/*  Unit tests for experiments/metrics.pl (docs/METRICS_AUDIT.md).

    Every expected value below was calculated by hand from the fixture, not by
    running the code. The classes are the 13 of fault_class/3, so Hamming loss
    divides by 13 per case.
*/

%  mk(+Case, +Label, +Pred, +Status, +Diagnoses, +CandHit, +Explained,
%     +Plan, +Valid, +Match, +Ms, -Outcome)
mk(C, L, P, St, Ds, Hit, Ex, Pl, V, M, Ms,
   outcome(C, L, P, [status-St, answered-A, cand_hit-Hit, explained-Ex, plan-Pl,
                     plan_valid-V, actions_match-M, ms-Ms, diagnoses-Ds])) :-
    ( memberchk(St, [normal, diagnosed]) -> A = true ; A = false ).

/*  Fixture A (5 cases)
    a1  label [fb]       predicted [fb]   diagnosed, explained, valid plan, actions match
    a2  label [fl]       predicted [fb]   diagnosed, explained, valid plan, actions differ
    a3  label [fc, fl]   predicted [fc]   diagnosed, explanation incomplete, invalid plan
    a4  label [fn]       predicted [fn]   normal, no plan
    a5  label [fv]       unanswered       insufficient_evidence

    Per class (TP FP FN TN | P R F1 | accuracy = (TP+TN)/5):
      fb: 1 1 0 3 | 1/2 1 2/3 | 4/5      (a2 predicts fb wrongly)
      fl: 0 0 2 3 | 0   0 0   | 3/5      (missed in a2 and a3; 0/0 precision -> 0)
      fc: 1 0 0 4 | 1   1 1   | 1
      fn: 1 0 0 4 | 1   1 1   | 1
      fv: 0 0 1 4 | 0   0 0   | 4/5      (unanswered = FN)
      8 other classes: 0 0 0 5, not occurring, excluded from macro averages
    macro F1   = (2/3 + 0 + 1 + 1 + 0) / 5 = 8/15
    macro acc  = (4/5 + 3/5 + 1 + 1 + 4/5) / 5 = 21/25
    micro F1   = 2*3 / (2*3 + 1 + 3) = 6/10
    exact      = 2/5 (a1, a4); label in candidates = 2/5; coverage = 4/5
    Hamming    = (0 + 2 + 1 + 0 + 1) / (5 * 13) = 4/65
    ER = 2/3 (a1, a2 of a1..a3); PV = 2/3; action match = 1/3; mean ms = 15/5
*/
fixture_a(Os) :-
    mk(a1, [fb_bearing], [fb_bearing], diagnosed, [[fb_bearing]], true, true, true, true, true, 1.0, O1),
    mk(a2, [fl_lubrication], [fb_bearing], diagnosed, [[fb_bearing]], false, true, true, true, false, 2.0, O2),
    mk(a3, [fc_condenser, fl_lubrication], [fc_condenser], diagnosed, [[fc_condenser]], false, false, true, false, false, 3.0, O3),
    mk(a4, [fn_normal], [fn_normal], normal, [[fn_normal]], true, na, false, na, na, 4.0, O4),
    mk(a5, [fv_valve], [], insufficient_evidence, [], false, na, false, na, na, 5.0, O5),
    Os = [O1, O2, O3, O4, O5].

/*  Fixture B (9 cases), one of each outcome type
    b1 [fb]      concluded [[fb]]               single, correct
    b2 [fb]      concluded [[fb],[fl]]          alt_single, label among tied sets (k = 2)
    b3 [fb,fl]   concluded [[fb],[fl]]          alt_single; union = label (union credit),
                                                but the label is not one of the tied sets
    b4 [fc,fl]   concluded [[fc,fl]]            unambiguous_multi, correct
    b5 [fe]      concluded [[fe,fg],[fe,fv]]    alt_multi, label not among them (k = 2)
    b6 [fn]      normal                         normal, correct
    b7 [fv]      inconsistent_observations      abstained
    b8 [fv]      insufficient_evidence          abstained
    b9 [ft]      concluded [[fd]]               single, wrong
    Unambiguous = b1 b4 b6 b9 (4), correct = b1 b4 b6 (3)
    Ambiguous   = b2 b3 b5 (3), hit = b2 (1), tied sets 2 + 2 + 2 = 6
    strict exact = 3/9; unambiguous accuracy = 3/4; ambiguous hit rate = 1/3
    ambiguity rate = 3/9; abstention = 2/9 (insufficient 1/9, inconsistent 1/9)
    mean tie size = 6/3 = 2; uniform-choice = (3 + 1/2) / 9 = 7/18
    union-credit exact (summarise/2): b1 b3 b4 b6 = 4/9
*/
fixture_b(Os) :-
    mk(b1, [fb_bearing], [fb_bearing], diagnosed, [[fb_bearing]], true, true, true, true, true, 1, O1),
    mk(b2, [fb_bearing], [fb_bearing, fl_lubrication], diagnosed, [[fb_bearing], [fl_lubrication]], true, true, true, true, false, 1, O2),
    mk(b3, [fb_bearing, fl_lubrication], [fb_bearing, fl_lubrication], diagnosed, [[fb_bearing], [fl_lubrication]], false, true, true, true, true, 1, O3),
    mk(b4, [fc_condenser, fl_lubrication], [fc_condenser, fl_lubrication], diagnosed, [[fc_condenser, fl_lubrication]], true, true, true, true, true, 1, O4),
    mk(b5, [fe_fouling], [fe_fouling, fg_governor, fv_valve], diagnosed, [[fe_fouling, fg_governor], [fe_fouling, fv_valve]], false, true, true, true, false, 1, O5),
    mk(b6, [fn_normal], [fn_normal], normal, [[fn_normal]], true, na, false, na, na, 1, O6),
    mk(b7, [fv_valve], [], inconsistent_observations, [], false, na, false, na, na, 1, O7),
    mk(b8, [fv_valve], [], insufficient_evidence, [], false, na, false, na, na, 1, O8),
    mk(b9, [ft_steam_condition], [fd_water_induction], diagnosed, [[fd_water_induction]], false, true, true, true, false, 1, O9),
    Os = [O1, O2, O3, O4, O5, O6, O7, O8, O9].

near(X, Y) :- number(X), V is Y, abs(X - V) < 1e-9.
val(S, K, V) :- memberchk(K-V, S).
row(Rows, Cl, R) :- once(( member(R, Rows), arg(1, R, Cl) )).   % one row per class

:- begin_tests(metrics).

% --- per-class counts and ratios ---------------------------------------------

test(per_class_counts) :-
    fixture_a(Os), per_class(Os, Rows),
    row(Rows, fb_bearing,     row(_, 1, 1, 0, 3, _, _, _)),
    row(Rows, fl_lubrication, row(_, 0, 0, 2, 3, _, _, _)),
    row(Rows, fc_condenser,   row(_, 1, 0, 0, 4, _, _, _)),
    row(Rows, fn_normal,      row(_, 1, 0, 0, 4, _, _, _)),
    row(Rows, fv_valve,       row(_, 0, 0, 1, 4, _, _, _)),
    row(Rows, fs_seal,        row(_, 0, 0, 0, 5, _, _, _)),
    length(Rows, 13).

test(per_class_ratios) :-
    fixture_a(Os), per_class(Os, Rows),
    row(Rows, fb_bearing, row(_, _, _, _, _, P, R, F1)),
    near(P, 0.5), near(R, 1), near(F1, 2/3).

test(zero_denominator_per_class) :-             % 0/0 precision and recall are 0
    fixture_a(Os), per_class(Os, Rows),
    row(Rows, fl_lubrication, row(_, _, _, _, _, P, R, F1)),
    P =:= 0, R =:= 0, F1 =:= 0,
    row(Rows, fs_seal, row(_, _, _, _, _, P2, R2, F2)),
    P2 =:= 0, R2 =:= 0, F2 =:= 0.

test(per_class_accuracy) :-
    fixture_a(Os), per_class_ext(Os, Rows),
    row(Rows, fb_bearing,     row(_, _, _, _, _, _, _, _, A1)), near(A1, 4/5),
    row(Rows, fl_lubrication, row(_, _, _, _, _, _, _, _, A2)), near(A2, 3/5),
    row(Rows, fc_condenser,   row(_, _, _, _, _, _, _, _, A3)), near(A3, 1),
    row(Rows, fv_valve,       row(_, _, _, _, _, _, _, _, A4)), near(A4, 4/5),
    row(Rows, fs_seal,        row(_, _, _, _, _, _, _, _, A5)), near(A5, 1).

test(per_class_ext_extends_per_class) :-        % the first eight columns are unchanged
    fixture_a(Os), per_class(Os, R0), per_class_ext(Os, R1),
    forall(nth1(I, R0, row(C, A, B, D, E, F, G, H)),
           nth1(I, R1, row(C, A, B, D, E, F, G, H, _))).

% --- summary metrics ---------------------------------------------------------

test(summary_values) :-
    fixture_a(Os), summarise(Os, S),
    val(S, n, 5),
    val(S, exact_match, EM), near(EM, 2/5),
    val(S, label_in_candidates, LC), near(LC, 2/5),
    val(S, coverage, Cov), near(Cov, 4/5),
    val(S, macro_f1, Ma), near(Ma, 8/15),
    val(S, micro_f1, Mi), near(Mi, 6/10),
    val(S, hamming_loss, H), near(H, 4/65),
    val(S, tp, 3), val(S, fp, 1), val(S, fn, 3),
    val(S, er, ER), near(ER, 2/3),
    val(S, pv, PV), near(PV, 2/3),
    val(S, actions_match, AM), near(AM, 1/3),
    val(S, mean_ms, MS), near(MS, 3.0).

test(macro_accuracy) :-
    fixture_a(Os), summarise_ext(Os, S),
    val(S, macro_accuracy, MA), near(MA, 21/25).

test(summarise_ext_keeps_original_values) :-
    fixture_a(Os), summarise(Os, S0), summarise_ext(Os, S1),
    append(S0, _, S1).

test(zero_denominator_summary) :-              % empty outcome list
    summarise([], S),
    val(S, n, 0), val(S, exact_match, 0), val(S, coverage, 0),
    val(S, macro_f1, 0), val(S, micro_f1, 0), val(S, hamming_loss, 0),
    val(S, er, na), val(S, pv, na), val(S, actions_match, na), val(S, mean_ms, 0).

test(unanswered_is_false_negative) :-
    fixture_a(Os), last(Os, O5), per_class([O5], Rows),
    row(Rows, fv_valve, row(_, 0, 0, 1, 0, _, _, _)).

test(multi_fault_partial_prediction) :-        % [fc, fl] predicted [fc]: one TP, one FN
    fixture_a(Os), nth1(3, Os, O3), per_class([O3], Rows),
    row(Rows, fc_condenser, row(_, 1, 0, 0, 0, _, _, _)),
    row(Rows, fl_lubrication, row(_, 0, 0, 1, 0, _, _, _)),
    summarise([O3], S), val(S, exact_match, 0),
    val(S, hamming_loss, H), near(H, 1/13).

% --- confusion matrix --------------------------------------------------------

test(confusion_cells) :-
    fixture_a(Os),
    mk(c1, [fb_bearing], [fb_bearing, fl_lubrication], diagnosed, [[fb_bearing], [fl_lubrication]],
       true, true, true, true, false, 1, Extra),
    confusion([Extra|Os], Rows),
    memberchk(fb_bearing-FB, Rows),
    memberchk(fb_bearing-2, FB),               % a1 and c1
    memberchk(fl_lubrication-1, FB),           % c1 counts in both columns
    memberchk(fl_lubrication-FL, Rows),
    memberchk(fb_bearing-1, FL),               % a2
    memberchk(fv_valve-FV, Rows),
    memberchk(insufficient_evidence-1, FV),    % a5
    memberchk(fv_valve-0, FV),
    memberchk(fc_condenser-FC, Rows),
    memberchk(fc_condenser-0, FC).             % a3 has two labels: not in the matrix

% --- ambiguity-aware metrics -------------------------------------------------

test(outcome_types_partition) :-
    fixture_b(Os),
    findall(T, ( member(O, Os), outcome_type(O, T) ), Ts),
    Ts == [single, alt_single, alt_single, unambiguous_multi, alt_multi, normal,
           inconsistent_observations, insufficient_evidence, single].

test(ambiguity_values) :-
    fixture_b(Os), ambiguity_summary(Os, S),
    val(S, strict_exact_match, A), near(A, 3/9),
    val(S, unambiguous_accuracy, B), near(B, 3/4),
    val(S, ambiguous_hit_rate, C), near(C, 1/3),
    val(S, ambiguity_rate, D), near(D, 3/9),
    val(S, abstention_rate, E), near(E, 2/9),
    val(S, insufficient_rate, F), near(F, 1/9),
    val(S, inconsistent_rate, G), near(G, 1/9),
    val(S, mean_tie_size, H), near(H, 2),
    val(S, uniform_choice_exact, U), near(U, 7/18).

test(ambiguity_counts_sum_to_n) :-
    fixture_b(Os), ambiguity_summary(Os, S),
    findall(K, ( member(Key-K, S), sub_atom(Key, 0, _, _, n_) ), Ks),
    sum_list(Ks, 9),
    val(S, n_alt_single, 2), val(S, n_unambiguous_multi, 1), val(S, n_alt_multi, 1).

test(union_credit_differs_from_strict) :-      % b3: union of tied singletons equals the pair label
    fixture_b(Os), summarise(Os, S0), ambiguity_summary(Os, S1),
    val(S0, exact_match, U), near(U, 4/9),
    val(S1, strict_exact_match, St), near(St, 3/9).

test(zero_denominator_ambiguity) :-
    ambiguity_summary([], S),
    forall(member(K, [strict_exact_match, unambiguous_accuracy, ambiguous_hit_rate,
                      ambiguity_rate, abstention_rate, mean_tie_size, uniform_choice_exact]),
           val(S, K, na)),
    fixture_a(Os), ambiguity_summary(Os, S2),   % no ambiguous case in fixture A
    val(S2, ambiguous_hit_rate, na), val(S2, mean_tie_size, na).

% --- data assumption the exact-match test relies on ---------------------------

% exact_match compares label and prediction with ==, so labels must be sorted
% (predictions are sorted by engine:predicted_faults/2).
test(labels_sorted) :-
    clear_cases,
    forall(member(F, ['data/cases_handmade.pl', 'data/cases_dev.pl', 'data/cases_locked.pl']),
           load_cases(F)),
    forall(label(_, L), msort(L, L)),
    clear_cases.

:- end_tests(metrics).
