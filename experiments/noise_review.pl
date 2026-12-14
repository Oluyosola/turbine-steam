/** <module> Noise-model review (docs/NOISE_MODEL_REVIEW.md)

    swipl -g noise_review -t halt experiments/noise_review.pl

Compares the noise model of SPEC 5.2 (spec_reference: standard deviation
sigma % of the reference value) with the tolerance-scaled model of
dictionary 8.17 (tolerance: standard deviation (sigma/100) x 10 x H_V).

1. noise_scale.csv: for each observed variable at the full-load design point
   (data/cases_handmade.pl hm_00), the standard deviation under each model,
   its ratio to the normal half-band H_V, and the probability that noise
   alone moves a reading by more than H_V, P(|Z| > H_V / std) = erfc(...).
2. dev_comparison.csv and dev_by_test.csv: the full system (C5,
   explain off) on noise variants of the DEVELOPMENT-set plants (seed
   20261204) under both models, sigma in {0, 1, 2, 5}.

Only development-set plants are used, so the evidence for choosing a noise
model does not come from the locked test set. The data files are not
changed.
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module('../src/case_db').
:- use_module('../src/engine').
:- use_module('../data/generator').
:- use_module(metrics).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(csv)).

out(F, P) :- format(atom(P), 'results/v2/noise_review/~w', [F]).

r4(X, Y) :- ( number(X) -> Y is round(X * 10000) / 10000 ; Y = X ).

%  std(+Model, +Sigma, +Ref, +H, -Std)
std(spec_reference, Sigma, Ref, _, S) :- S is abs(Ref) * Sigma / 100.
std(tolerance, Sigma, _, H, S)        :- S is 10 * H * Sigma / 100.

p_exceed(Std, H, P) :-
    (   Std =:= 0 -> P = 0 ; P is erfc(H / (Std * sqrt(2))) ).

noise_scale_table :-
    clear_cases, load_cases('data/cases_handmade.pl'),
    findall(row(V, Ref, H, Sig, SS, RS, PS, ST, RT, PT),
            ( obs(hm_00, V, Ref),
              generator:half_band(V, Ref, H), H > 0,
              member(Sig, [1, 2, 5]),
              std(spec_reference, Sig, Ref, H, SS0), std(tolerance, Sig, Ref, H, ST0),
              RS0 is SS0 / H, RT0 is ST0 / H,
              p_exceed(SS0, H, PS0), p_exceed(ST0, H, PT0),
              maplist(r4, [SS0, RS0, PS0, ST0, RT0, PT0], [SS, RS, PS, ST, RT, PT]) ),
            Rows),
    out('noise_scale.csv', F),
    csv_write_file(F, [row(variable, reference, half_band_H, sigma_pct,
                           spec_std, spec_std_over_H, spec_p_beyond_H,
                           tol_std, tol_std_over_H, tol_p_beyond_H)|Rows]).

drop_prefix(P) :-
    forall(( case(C, _, _), sub_atom(C, 0, _, _, P) ),
           ( retractall(case_db:case(C, _, _)), retractall(case_db:obs(C, _, _)),
             retractall(case_db:flag(C, _, _)), retractall(case_db:label(C, _)),
             retractall(case_db:expected_actions(C, _)), retractall(case_db:meta(C, _, _)),
             retractall(case_db:provenance(C, _)) )).

%  Test letter of a variant (variants carry the generator's meta facts).
test_of(C, T) :- meta(C, mechanisms(_), test(T)).

dev_comparison :-
    clear_cases,
    case_plan(dev, Plan),
    Cfg = config([deductive, abductive, consistency], [explain(off)]),
    findall(Model-Sig-Os,
            ( member(Model, [spec_reference, tolerance]),
              member(Sig, [0, 1, 2, 5]),
              drop_prefix(nr_),
              findall(Id, ( nth1(I, Plan, Spec),
                            format(atom(Id), 'nr_~w_~w_~|~`0t~d~4+', [Model, Sig, I]),
                            gen_variant(Id, Spec-I, 20261204, Sig, Model) ), Ids),
              maplist([C, O]>>case_outcome(C, Cfg, [], O), Ids, Os0),
              findall(C-T, ( member(C, Ids), test_of(C, T) ), CT),
              Os = Os0-CT ),
            Results),
    Keys = [n, exact_match, strict_exact_match, coverage, macro_f1, micro_f1, fp, fn,
            ambiguity_rate, abstention_rate, insufficient_rate, inconsistent_rate],
    findall(R,
            ( member(Model-Sig-(Os-_), Results),
              summarise_ext(Os, S),
              findall(V, ( member(K, Keys), memberchk(K-V0, S), r4(V0, V) ), Vs),
              false_alarms(Os, FA),
              R =.. [row, Model, Sig, FA|Vs] ),
            Rows),
    H =.. [row, noise_model, sigma_pct, normal_cases_with_false_alarm|Keys],
    out('dev_comparison.csv', F1),
    csv_write_file(F1, [H|Rows]),
    findall(row(Model, Sig, T, N, EM, Strict),
            ( member(Model-Sig-(Os-CT), Results),
              member(T, ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']),
              findall(O, ( member(O, Os), O = outcome(C, _, _, _), memberchk(C-T, CT) ), TOs),
              TOs \== [],
              summarise_ext(TOs, S),
              memberchk(n-N, S), memberchk(exact_match-EM0, S), memberchk(strict_exact_match-St0, S),
              r4(EM0, EM), r4(St0, Strict) ),
            TRows),
    out('dev_by_test.csv', F2),
    csv_write_file(F2, [row(noise_model, sigma_pct, test, n, exact_match, strict_exact_match)|TRows]),
    drop_prefix(nr_).

%  Normal-labelled cases concluded faulty (false alarms).
false_alarms(Os, N) :-
    aggregate_all(count,
                  ( member(outcome(_, [fn_normal], P, _), Os), P \== [fn_normal], P \== [] ),
                  N).

%! noise_review is det.
noise_review :-
    make_directory_path('results/v2/noise_review'),
    noise_scale_table,
    dev_comparison,
    format("wrote results/v2/noise_review/{noise_scale,dev_comparison,dev_by_test}.csv~n").
