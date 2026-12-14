/** <module> Experiment runner (SPEC 8)

    swipl -g run_all -t halt experiments/run_all.pl
        current results (original metrics plus the validation-phase metrics)
        into results/v2/; refuses if results/v2/ already contains files
    swipl -g "run_all('results/v2', [overwrite(true)])" -t halt experiments/run_all.pl
        the same, replacing the contents of an existing results/v2/
    swipl -g "reproduce_historical('results/repro_YYYYMMDD')" -t halt experiments/run_all.pl
        the 2026-12-04 output set (original metrics only), recomputed into a new directory
    swipl -g "compare_results('results', 'results/v2')" -t halt experiments/run_all.pl
        field-by-field comparison with the historical results (CPU-time fields skipped)

Every run first checks the SHA-256 of data/cases_locked.pl against VERSION and
stops on a mismatch. The historical results of 2026-12-04 (the files directly
in results/, and results/dev/ and results/traces/) are never written: an
output directory that is one of these is always refused, and any other output
directory that already contains files is refused unless overwrite(true) is
given. Every number in an output directory comes from this file (SPEC 0 rule 2).

Two modes share one pipeline:
  historical  the original files, columns and metrics, and the original 12
              handmade cases only
  v2          the same files with the validation-phase metrics appended
              (per-class accuracy, macro accuracy, ambiguity-aware metrics;
              docs/METRICS_AUDIT.md) and every handmade case; original columns
              keep their names, order and definitions
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module('../src/case_db').
:- use_module('../src/engine').
:- use_module('../src/explain').
:- use_module('../src/trace_sld').
:- use_module('../data/generator').
:- use_module(configs).
:- use_module(metrics).
:- use_module(export_tex).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(sha)).
:- use_module(library(readutil)).
:- use_module(library(statistics)).
:- use_module(library(pairs)).
:- use_module(library(csv)).
:- use_module(library(option)).

%  ------------------------------------------------------------ checks

%! locked_sha256(-Hex) is det.
%  SHA-256 of data/cases_locked.pl, computed in Prolog (SPEC M5).
locked_sha256(Hex) :-
    read_file_to_codes('data/cases_locked.pl', Codes, []),
    sha_hash(Codes, H, [algorithm(sha256)]),
    hash_atom(H, Hex).

%! version_sha(-Hex) is semidet.
version_sha(Hex) :-
    read_file_to_string('VERSION', S, []),
    split_string(S, "\n", "", Lines),
    member(L, Lines),
    sub_string(L, 0, _, _, "locked_sha256:"),
    split_string(L, ":", " ", [_, H0|_]),
    atom_string(Hex, H0).

check_locked :-
    (   exists_file('data/cases_locked.pl') -> true
    ;   throw(error(existence_error(file, 'data/cases_locked.pl'), _))
    ),
    locked_sha256(Hex),
    (   version_sha(V), V == Hex
    ->  format("locked set checksum OK (~w)~n", [Hex])
    ;   format(user_error, "locked set checksum ~w does not match VERSION; stopping~n", [Hex]),
        halt(1)
    ).

%! historical_dir(?Dir) is nondet.
%  Directories holding the 2026-12-04 results; never an output directory.
historical_dir(results).
historical_dir('results/dev').
historical_dir('results/traces').

%! check_out_dir(+Dir, +Opts) is det.
%  Throws a permission error if Dir is a historical results directory, or if
%  Dir already contains files and Opts lacks overwrite(true).
check_out_dir(Dir, Opts) :-
    absolute_file_name(Dir, Abs),
    (   historical_dir(H), absolute_file_name(H, HAbs), HAbs == Abs
    ->  throw(error(permission_error(write, historical_results, Dir), _))
    ;   true
    ),
    (   exists_directory(Dir),
        directory_files(Dir, Es), member(E, Es), E \== '.', E \== '..',
        \+ option(overwrite(true), Opts)
    ->  throw(error(permission_error(overwrite, results_directory, Dir),
                    context(_, 'directory is not empty; pass overwrite(true) or choose a new directory')))
    ;   true
    ).

%  ------------------------------------------------------------ entry points

%! run_all is det.
%  run_all('results/v2', []).
run_all :-
    run_all('results/v2', []).

%! run_all(+Dir) is det.
run_all(Dir) :-
    run_all(Dir, []).

%! run_all(+Dir, +Opts) is det.
%  The current (v2) results into Dir. Opts: overwrite(true).
run_all(Dir, Opts) :-
    pipeline(v2, Dir, Opts).

%! reproduce_historical(+Dir) is det.
%  Recomputes the 2026-12-04 output set (historical mode) into Dir, which must
%  be new or empty.
reproduce_historical(Dir) :-
    pipeline(historical, Dir, []).

pipeline(Mode, Dir, Opts) :-
    check_out_dir(Dir, Opts),
    check_locked,
    format(atom(TDir), '~w/traces', [Dir]),
    format(atom(DDir), '~w/dev', [Dir]),
    make_directory_path(TDir),
    load_eval(handmade_and(locked)),
    cases_with_prefix(lk_, Cases),
    run_configs(Mode, Cases, Dir, Outs),
    file_in(Dir, 'by_test.csv', FB), by_test(Mode, Cases, Outs, FB),
    file_in(Dir, 'false_alarms.csv', FF), false_alarms(Outs, FF),
    file_in(Dir, 'timing.csv', FT), timing(Cases, FT),
    write_traces(Mode, TDir, Cases),
    worked_examples(Mode, TDir),
    file_in(Dir, 'sensitivity.csv', FS), sensitivity(Mode, FS),
    run_dev(Mode, DDir),
    (   Mode == v2 -> ambiguity_tables(Cases, Outs, Dir) ; true ),
    export_all(Dir),
    format("done: ~w (~w mode)~n", [Dir, Mode]).

%! run_dev(+Mode, +Dir) is det.
%  Development-set results (the tuning record) into Dir.
run_dev(Mode, Dir) :-
    make_directory_path(Dir),
    load_eval(handmade_and(dev)),
    cases_with_prefix(dev_, Cases),
    run_configs(Mode, Cases, Dir, Outs),
    file_in(Dir, 'by_test.csv', FB), by_test(Mode, Cases, Outs, FB),
    file_in(Dir, 'false_alarms.csv', FF), false_alarms(Outs, FF),
    (   Mode == v2 -> ambiguity_tables(Cases, Outs, Dir) ; true ),
    load_eval(handmade_and(locked)).

load_eval(handmade_and(Set)) :-
    clear_cases,
    load_cases('data/cases_handmade.pl'),
    (   Set == locked -> load_cases('data/cases_locked.pl') ; load_cases('data/cases_dev.pl') ).

file_in(Dir, Name, F) :-
    format(atom(F), '~w/~w', [Dir, Name]).

cases_with_prefix(P, Cases) :-
    findall(C, ( case(C, _, _), sub_atom(C, 0, _, _, P) ), Cases).

%  The handmade cases a mode reports: historical mode keeps the original 12.
handmade_in(historical, C) :-
    case(C, _, _),
    memberchk(C, [hm_00, hm_empty, hm_01, hm_02, hm_03, hm_04, hm_05, hm_06,
                  hm_07, hm_08, hm_09, hm_10]).
handmade_in(v2, C) :-
    case(C, _, _),
    sub_atom(C, 0, _, _, hm_).

%  ------------------------------------------------------------ metrics files

%  run_configs(+Mode, +Cases, +Dir, -Outs): metrics_<c>.csv, confusion_<c>.csv, ablation.csv.
run_configs(Mode, Cases, Dir, Outs) :-
    findall(Id-Os,
            ( config(Id, _, Cfg),
              length(Cases, NC),
              format("~w: running ~w on ~w cases~n", [Dir, Id, NC]),
              maplist([C, O]>>case_outcome(C, Cfg, [], O), Cases, Os)
            ),
            Outs),
    forall(member(Id-Os, Outs),
           ( format(atom(F1), '~w/metrics_~w.csv', [Dir, Id]), write_metrics(Mode, F1, Os),
             format(atom(F2), '~w/confusion_~w.csv', [Dir, Id]), write_confusion(F2, Os) )),
    format(atom(FA), '~w/ablation.csv', [Dir]),
    findall(row(Id, D, S), ( member(Id-Os, Outs), config(Id, D, _), summary(Mode, Os, S) ), Rows),
    write_summary_rows(Mode, FA, [config, description], Rows).

summary(historical, Os, S) :- summarise(Os, S).
summary(v2, Os, S)         :- summarise_ext(Os, S).

%  summary_keys(+Mode, -Keys): the original keys, then (v2) the appended ones.
summary_keys(historical, [n, exact_match, label_in_candidates, coverage, macro_f1, micro_f1,
                          hamming_loss, tp, fp, fn, er, pv, actions_match, mean_ms]).
summary_keys(v2, Ks) :-
    summary_keys(historical, K0),
    append(K0, [macro_accuracy, strict_exact_match, unambiguous_accuracy, ambiguous_hit_rate,
                ambiguity_rate, abstention_rate, insufficient_rate, inconsistent_rate,
                mean_tie_size, uniform_choice_exact, n_normal, n_single, n_unambiguous_multi,
                n_alt_single, n_alt_multi, n_insufficient_evidence, n_inconsistent_observations], Ks).

write_summary_rows(Mode, File, Lead, Rows) :-
    summary_keys(Mode, Ks),
    append(Lead, Ks, Header),
    findall(Row,
            ( member(row(A, B, S), Rows),
              findall(V, ( member(K, Ks), memberchk(K-V0, S), fmt(V0, V) ), Vs),
              Row0 = [A, B|Vs], Row =.. [row|Row0] ),
            Data),
    H =.. [row|Header],
    csv_write_file(File, [H|Data]).

fmt(V, R) :-
    (   ( atom(V) ; integer(V) ) -> R = V ; R is round(V * 10000) / 10000 ).

write_metrics(historical, File, Os) :-
    per_class(Os, Rows),
    summarise(Os, S),
    findall(row(Cl, TP, FP, FN, TN, P1, R1, F11),
            ( member(row(Cl, TP, FP, FN, TN, P, R, F1), Rows), fmt(P, P1), fmt(R, R1), fmt(F1, F11) ),
            Data),
    findall(row(K, '', '', '', '', '', '', V),
            ( member(K-V0, S), fmt(V0, V) ),
            Summary),
    append([[row(class, tp, fp, fn, tn, precision, recall, f1)], Data, Summary], All),
    csv_write_file(File, All).
write_metrics(v2, File, Os) :-
    per_class_ext(Os, Rows),
    summarise_ext(Os, S),
    findall(row(Cl, TP, FP, FN, TN, P1, R1, F11, A1),
            ( member(row(Cl, TP, FP, FN, TN, P, R, F1, A), Rows),
              fmt(P, P1), fmt(R, R1), fmt(F1, F11), fmt(A, A1) ),
            Data),
    findall(row(K, '', '', '', '', '', '', V, ''),
            ( member(K-V0, S), fmt(V0, V) ),
            Summary),
    append([[row(class, tp, fp, fn, tn, precision, recall, f1, accuracy)], Data, Summary], All),
    csv_write_file(File, All).

write_confusion(File, Os) :-
    include([outcome(_, L, _, _)]>>( L = [_], L \== [fn_normal] ), Os, Singles),
    confusion(Singles, Rows),
    Rows = [_-Cols0|_], pairs_keys(Cols0, Cols),
    H =.. [row, true_class|Cols],
    findall(R, ( member(T-Cs, Rows), pairs_values(Cs, Ns), R =.. [row, T|Ns] ), Data),
    csv_write_file(File, [H|Data]).

%  Tests A-H from the case tags; H also includes the F_I cases of B (SPEC 5.3).
test_of(C, T) :-
    meta(C, mechanisms(_), test(T0)),
    (   T = T0
    ;   T0 == 'B', label(C, [fi_instrument]), T = 'H'
    ).

test_outcomes(Cases, Os, T, TOs) :-
    findall(O, ( member(O, Os), O = outcome(C, _, _, _), memberchk(C, Cases), test_of(C, T) ), TOs).

by_test(Mode, Cases, Outs, File) :-
    memberchk(c5-Os, Outs),
    findall(row(T, Desc, S),
            ( member(T-Desc, ['A'-normal, 'B'-single, 'C'-multi, 'D'-ambiguous, 'E'-incomplete,
                              'F'-noisy, 'G'-conflicting, 'H'-instrument]),
              test_outcomes(Cases, Os, T, TOs),
              TOs \== [],
              summary(Mode, TOs, S) ),
            Rows0),
    summary(Mode, Os, All),
    append(Rows0, [row('I', 'explanations (all cases)', All), row('J', 'maintenance plans (all cases)', All)], Rows),
    write_summary_rows(Mode, File, [test, description], Rows).

%  v2 only: per-case outcome types (C5) and the ambiguity metrics by
%  configuration and by test, with their denominators.
ambiguity_tables(Cases, Outs, Dir) :-
    memberchk(c5-Os, Outs),
    findall(row(C, T, L, Ds),
            ( member(O, Os), O = outcome(C, L0, _, I), outcome_type(O, T),
              format(atom(L), '~w', [L0]),
              ( memberchk(diagnoses-D0, I) -> true ; D0 = [] ),
              format(atom(Ds), '~w', [D0]) ),
            CaseRows),
    file_in(Dir, 'outcome_types_c5.csv', F1),
    csv_write_file(F1, [row(case, outcome_type, label, concluded_sets)|CaseRows]),
    AKeys = [n, strict_exact_match, exact_match, unambiguous_accuracy, ambiguous_hit_rate,
             ambiguity_rate, abstention_rate, insufficient_rate, inconsistent_rate,
             mean_tie_size, uniform_choice_exact, n_normal, n_single, n_unambiguous_multi,
             n_alt_single, n_alt_multi, n_insufficient_evidence, n_inconsistent_observations],
    findall(R, ( member(Id-COs, Outs), summarise_ext(COs, S), amb_row(Id, S, AKeys, R) ), CRows),
    H =.. [row, config|AKeys],
    file_in(Dir, 'ambiguity_by_config.csv', F2),
    csv_write_file(F2, [H|CRows]),
    findall(R, ( member(T, ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']),
                 test_outcomes(Cases, Os, T, TOs), TOs \== [],
                 summarise_ext(TOs, S), amb_row(T, S, AKeys, R) ), TRows),
    H2 =.. [row, test|AKeys],
    file_in(Dir, 'ambiguity_by_test.csv', F3),
    csv_write_file(F3, [H2|TRows]).

amb_row(Id, S, Keys, R) :-
    findall(V, ( member(K, Keys), memberchk(K-V0, S), fmt(V0, V) ), Vs),
    R =.. [row, Id|Vs].

false_alarms(Outs, File) :-
    memberchk(c5-Os, Outs),
    findall(row(C, R, St, P),
            ( member(outcome(C, [fn_normal], Pred, I), Os), Pred \== [fn_normal], Pred \== [],
              case(C, R, _), memberchk(status-St, I), format(atom(P), '~w', [Pred]) ),
            Rows),
    csv_write_file(File, [row(case, regime, status, predicted)|Rows]).

%  timing.csv: CPU ms (median of 50 runs) and inferences, for C5 and C7.
timing(Cases, File) :-
    findall(row(C, Id, Med, Inf),
            ( member(Id, [c5, c7]), config(Id, _, Cfg), member(C, Cases),
              time_case(C, Cfg, Med, Inf) ),
            Rows),
    csv_write_file(File, [row(case, config, cpu_ms_median, inferences)|Rows]).

%! time_case(+Case, +Config, -MedianMs, -Inferences) is det.
%  Median CPU ms of 50 runs, and the inference count of one run.
time_case(C, Cfg, Med, Inf) :-
    statistics(inferences, I0),
    diagnose(C, Cfg, _),
    statistics(inferences, I1),
    Inf is I1 - I0,
    findall(Ms, ( between(1, 50, _),
                  statistics(cputime, T0), diagnose(C, Cfg, _), statistics(cputime, T1),
                  Ms is (T1 - T0) * 1000 ),
            L),
    median(L, Med0),
    Med is round(Med0 * 1000) / 1000.

median(L, M) :-
    msort(L, S), length(S, N),
    (   N mod 2 =:= 1
    ->  I is N // 2, nth0(I, S, M)
    ;   I is N // 2, I0 is I - 1, nth0(I0, S, A), nth0(I, S, B), M is (A + B) / 2
    ).

%  ------------------------------------------------------------ traces

write_traces(Mode, TDir, Cases) :-
    config(c5, _, Cfg),
    forall(( member(C, Cases) ; handmade_in(Mode, C) ),
           ( diagnose(C, Cfg, R),
             format(atom(F), '~w/~w.pl', [TDir, C]),
             write_trace_term(F, R) )).

%  The report's worked examples: explanations of the handmade cases and SLD
%  traces of hm_05 (bearing versus lubrication) and hm_07 (two faults).
worked_examples(Mode, TDir) :-
    config(c5, _, Cfg),
    forall(handmade_in(Mode, C),
           ( diagnose(C, Cfg, R),
             format(atom(F), '~w/explain_~w.txt', [TDir, C]),
             setup_call_cleanup(open(F, write, S), print_explanation(S, R), close(S)) )),
    forall(member(C, [hm_05, hm_07]),
           ( format(atom(F), '~w/sld_~w.txt', [TDir, C]),
             setup_call_cleanup(open(F, write, S),
                                ( format(S, "SLD derivations of fault_rule(R, F, ~w, Support)~n~n", [C]),
                                  forall(solve_traced(fault_rule(R, Fa, C, Sup), 12, T),
                                         ( format(S, "--- derivation: R = ~w, F = ~w~n    Support = ~q~n", [R, Fa, Sup]),
                                           print_trace(S, T), nl(S) )) ),
                                close(S)) )).

%  ------------------------------------------------------------ sensitivity

%  sensitivity.csv: noise variants of the locked plants (gen_variant/4), every
%  threshold scale and weight scheme, full system with explain(off). v2 mode
%  appends strict_exact_match and ambiguity_rate.
sensitivity(Mode, File) :-
    case_plan(locked, Plan),
    findall(Row,
            ( member(Sig, [0, 1, 2, 5]),
              variants(Plan, Sig, Ids),
              member(K, [0.8, 0.9, 1.0, 1.1, 1.2]),
              member(W-WName, [weights(1.0, 0.5)-'1/0.5', weights(1.0, 1.0)-'1/1', weights(1.0, 0.25)-'1/0.25']),
              sensitivity_grid(K, W, Sig),
              Cfg = config([deductive, abductive, consistency], [threshold_scale(K), W, explain(off)]),
              maplist([C, O]>>case_outcome(C, Cfg, [], O), Ids, Os),
              summary(Mode, Os, S),
              memberchk(coverage-Cov0, S), memberchk(fp-FP, S), memberchk(fn-FN, S),
              memberchk(macro_f1-Mac0, S), memberchk(mean_ms-Mean0, S),
              fmt(Cov0, Cov), fmt(Mac0, Mac), fmt(Mean0, Mean),
              (   Mode == v2
              ->  memberchk(strict_exact_match-St0, S), memberchk(ambiguity_rate-Am0, S),
                  fmt(St0, St), fmt(Am0, Am),
                  Row = row(Sig, K, WName, Cov, FP, FN, Mac, Mean, St, Am)
              ;   Row = row(Sig, K, WName, Cov, FP, FN, Mac, Mean)
              )
            ),
            Rows),
    drop_variants,
    (   Mode == v2
    ->  H = row(noise_sigma, threshold_scale, weights, coverage, fp, fn, macro_f1, mean_ms,
                strict_exact_match, ambiguity_rate)
    ;   H = row(noise_sigma, threshold_scale, weights, coverage, fp, fn, macro_f1, mean_ms)
    ),
    csv_write_file(File, [H|Rows]).

variants(Plan, Sig, Ids) :-
    drop_variants,
    findall(Id,
            ( nth1(I, Plan, Spec),
              format(atom(Id), 'sv_~w_~|~`0t~d~4+', [Sig, I]),
              gen_variant(Id, Spec-I, 91517, Sig) ),
            Ids).

drop_variants :-
    forall(( case(C, _, _), sub_atom(C, 0, _, _, sv_) ),
           ( retractall(case_db:case(C, _, _)), retractall(case_db:obs(C, _, _)),
             retractall(case_db:flag(C, _, _)), retractall(case_db:label(C, _)),
             retractall(case_db:expected_actions(C, _)), retractall(case_db:meta(C, _, _)),
             retractall(case_db:provenance(C, _)) )).

%  ------------------------------------------------------------ comparison

%! compare_results(+HistDir, +NewDir) is det.
%  Compares every historical CSV (HistDir and HistDir/dev) with the file of
%  the same name in NewDir, column by column for the columns present in the
%  historical file, row by row. CPU-time fields (columns mean_ms and
%  cpu_ms_median, and the mean_ms summary row) are skipped. Writes
%  NewDir/comparison_with_historical.csv and prints the number of differences.
compare_results(Hist, New) :-
    findall(Rel, ( member(Sub, ['', 'dev/']),
                   format(atom(D), '~w/~w', [Hist, Sub]),
                   exists_directory(D),
                   directory_files(D, Fs), member(F, Fs), file_name_extension(_, csv, F),
                   atom_concat(Sub, F, Rel) ),
            Rels0),
    msort(Rels0, Rels),
    findall(row(Rel, Status, Detail),
            ( member(Rel, Rels), compare_file(Hist, New, Rel, Status, Detail) ),
            Rows),
    file_in(New, 'comparison_with_historical.csv', Out),
    csv_write_file(Out, [row(file, status, detail)|Rows]),
    aggregate_all(count, member(row(_, different, _), Rows), ND),
    aggregate_all(count, member(row(_, missing, _), Rows), NM),
    length(Rows, N), NI is N - ND - NM,
    format("compared ~w files: ~w identical in non-timing fields, ~w different, ~w missing~n",
           [N, NI, ND, NM]).

compare_file(Hist, New, Rel, Status, Detail) :-
    format(atom(HF), '~w/~w', [Hist, Rel]),
    format(atom(NF), '~w/~w', [New, Rel]),
    (   \+ exists_file(NF)
    ->  Status = missing, Detail = ''
    ;   csv_read_file(HF, [HH|HR], [convert(false)]),
        csv_read_file(NF, [NH|NR], [convert(false)]),
        HH =.. [_|HCols], NH =.. [_|NCols],
        findall(D, field_difference(HCols, NCols, HR, NR, D), Ds),
        length(HR, LH), length(NR, LN),
        (   LN < LH -> Ds1 = [rows_missing(LH, LN)|Ds] ; Ds1 = Ds ),   % rows appended in v2 are allowed
        (   Ds1 == [], LN =:= LH
        ->  Status = identical, Detail = ''
        ;   Ds1 == []
        ->  Status = identical, Extra is LN - LH, format(atom(Detail), '~w rows appended', [Extra])
        ;   Status = different, Ds1 = [First|_], length(Ds1, K),
            format(atom(Detail), '~w differences; first: ~w', [K, First])
        )
    ).

timing_column(mean_ms).
timing_column(cpu_ms_median).

field_difference(HCols, NCols, HR, NR, diff(Row, Col, HV, NV)) :-
    nth1(Row, HR, HRow), nth1(Row, NR, NRow),
    HRow =.. [_|HVals], NRow =.. [_|NVals],
    \+ ( HVals = [mean_ms|_] ),                  % summary row of metrics_*.csv
    nth1(I, HCols, Col),
    \+ timing_column(Col),
    nth1(J, NCols, Col),                         % same column name in the new file
    nth1(I, HVals, HV), nth1(J, NVals, NV),
    HV \== NV.
