/** <module> Experiment runner (SPEC 8)

    swipl -g run_all -t halt experiments/run_all.pl

Checks the SHA-256 of data/cases_locked.pl against VERSION and stops on a
mismatch, then runs every configuration on the locked set and writes
results/. Dev-set results go to results/dev/. Every number in results/ comes
from this file (SPEC 0 rule 2).

    swipl -g run_dev -t halt experiments/run_all.pl     dev set only, no checksum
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

%! run_all is det.
run_all :-
    check_locked,
    make_directory_path('results/traces'),
    clear_cases,
    load_cases('data/cases_handmade.pl'),
    load_cases('data/cases_locked.pl'),
    cases_with_prefix(lk_, Cases),
    run_configs(Cases, 'results', Outs),
    by_test(Cases, Outs, 'results/by_test.csv'),
    false_alarms(Outs, 'results/false_alarms.csv'),
    timing(Cases, 'results/timing.csv'),
    write_traces(Cases),
    worked_examples,
    sensitivity('results/sensitivity.csv'),
    run_dev,
    export_all('results'),
    format("done~n").

%! run_dev is det.
%  Dev-set results (the tuning record), written to results/dev/.
run_dev :-
    make_directory_path('results/dev'),
    clear_cases,
    load_cases('data/cases_handmade.pl'),
    load_cases('data/cases_dev.pl'),
    cases_with_prefix(dev_, Cases),
    run_configs(Cases, 'results/dev', Outs),
    by_test(Cases, Outs, 'results/dev/by_test.csv'),
    false_alarms(Outs, 'results/dev/false_alarms.csv'),
    clear_cases,
    load_cases('data/cases_handmade.pl'),
    (   exists_file('data/cases_locked.pl') -> load_cases('data/cases_locked.pl') ; true ).

cases_with_prefix(P, Cases) :-
    findall(C, ( case(C, _, _), sub_atom(C, 0, _, _, P) ), Cases).

%  run_configs(+Cases, +Dir, -Outs): metrics_<c>.csv, confusion_<c>.csv, ablation.csv.
run_configs(Cases, Dir, Outs) :-
    findall(Id-Os,
            ( config(Id, _, Cfg),
              length(Cases, NC),
              format("~w: running ~w on ~w cases~n", [Dir, Id, NC]),
              maplist([C, O]>>case_outcome(C, Cfg, [], O), Cases, Os)
            ),
            Outs),
    forall(member(Id-Os, Outs),
           ( format(atom(F1), '~w/metrics_~w.csv', [Dir, Id]), write_metrics(F1, Os),
             format(atom(F2), '~w/confusion_~w.csv', [Dir, Id]), write_confusion(F2, Os) )),
    format(atom(FA), '~w/ablation.csv', [Dir]),
    findall(row(Id, D, S), ( member(Id-Os, Outs), config(Id, D, _), summarise(Os, S) ), Rows),
    write_summary_rows(FA, [config, description], Rows).

summary_keys([n, exact_match, label_in_candidates, coverage, macro_f1, micro_f1,
              hamming_loss, tp, fp, fn, er, pv, actions_match, mean_ms]).

write_summary_rows(File, Lead, Rows) :-
    summary_keys(Ks),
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

write_metrics(File, Os) :-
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

by_test(Cases, Outs, File) :-
    memberchk(c5-Os, Outs),
    findall(row(T, Desc, S),
            ( member(T-Desc, ['A'-normal, 'B'-single, 'C'-multi, 'D'-ambiguous, 'E'-incomplete,
                              'F'-noisy, 'G'-conflicting, 'H'-instrument]),
              findall(O, ( member(O, Os), O = outcome(C, _, _, _), memberchk(C, Cases), test_of(C, T) ), TOs),
              TOs \== [],
              summarise(TOs, S) ),
            Rows0),
    summarise(Os, All),
    append(Rows0, [row('I', 'explanations (all cases)', All), row('J', 'maintenance plans (all cases)', All)], Rows),
    write_summary_rows(File, [test, description], Rows).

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

write_traces(Cases) :-
    config(c5, _, Cfg),
    forall(( member(C, Cases) ; ( case(C, _, _), sub_atom(C, 0, _, _, hm_) ) ),
           ( diagnose(C, Cfg, R),
             format(atom(F), 'results/traces/~w.pl', [C]),
             write_trace_term(F, R) )).

%  The report's worked examples: explanations of every handmade case and SLD
%  traces of hm_05 (bearing versus lubrication) and hm_07 (two faults).
worked_examples :-
    config(c5, _, Cfg),
    forall(( case(C, _, _), sub_atom(C, 0, _, _, hm_) ),
           ( diagnose(C, Cfg, R),
             format(atom(F), 'results/traces/explain_~w.txt', [C]),
             setup_call_cleanup(open(F, write, S), print_explanation(S, R), close(S)) )),
    forall(member(C, [hm_05, hm_07]),
           ( format(atom(F), 'results/traces/sld_~w.txt', [C]),
             setup_call_cleanup(open(F, write, S),
                                ( format(S, "SLD derivations of fault_rule(R, F, ~w, Support)~n~n", [C]),
                                  forall(solve_traced(fault_rule(R, Fa, C, Sup), 12, T),
                                         ( format(S, "--- derivation: R = ~w, F = ~w~n    Support = ~q~n", [R, Fa, Sup]),
                                           print_trace(S, T), nl(S) )) ),
                                close(S)) )).

%  sensitivity.csv: noise variants of the locked plants (gen_variant/4), every
%  threshold scale and weight scheme, full system with explain(off).
sensitivity(File) :-
    case_plan(locked, Plan),
    findall(row(Sig, K, WName, Cov, FP, FN, Mac, Mean),
            ( member(Sig, [0, 1, 2, 5]),
              variants(Plan, Sig, Ids),
              member(K, [0.8, 0.9, 1.0, 1.1, 1.2]),
              member(W-WName, [weights(1.0, 0.5)-'1/0.5', weights(1.0, 1.0)-'1/1', weights(1.0, 0.25)-'1/0.25']),
              sensitivity_grid(K, W, Sig),
              Cfg = config([deductive, abductive, consistency], [threshold_scale(K), W, explain(off)]),
              maplist([C, O]>>case_outcome(C, Cfg, [], O), Ids, Os),
              summarise(Os, S),
              memberchk(coverage-Cov0, S), memberchk(fp-FP, S), memberchk(fn-FN, S),
              memberchk(macro_f1-Mac0, S), memberchk(mean_ms-Mean0, S),
              fmt(Cov0, Cov), fmt(Mac0, Mac), fmt(Mean0, Mean)
            ),
            Rows),
    drop_variants,
    csv_write_file(File, [row(noise_sigma, threshold_scale, weights, coverage, fp, fn, macro_f1, mean_ms)|Rows]).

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
