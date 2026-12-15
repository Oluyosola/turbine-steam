/** <module> Per-component behaviour fingerprints (Phase 1.1)

    swipl -g "components(Tag)" -t halt experiments/component_fingerprints.pl
    swipl -g "compare_components(TagA, TagB)" -t halt experiments/component_fingerprints.pl

components/1 writes results/validation/components_<Tag>.csv: one row per
original case (validation:original_case/1) and configuration C1-C7, with
separate SHA-256 hashes of

  conclusion  status and Diagnoses
  ranking     Ranked (candidates with their scores)
  trace       the full trace
  plan        the plan

compare_components/2 counts, per configuration and component, the cases whose
hash differs, and lists them. The combined fingerprint of experiments/validation.pl
cannot say which part of a result changed; this one can.
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module('../src/case_db').
:- use_module('../src/engine').
:- use_module(configs).
% The original evaluation cases, as in experiments/validation.pl:original_case/1.
original_case(Id) :-
    case(Id, _, _),
    (   memberchk(Id, [hm_00, hm_empty, hm_01, hm_02, hm_03, hm_04, hm_05, hm_06,
                       hm_07, hm_08, hm_09, hm_10])
    ;   sub_atom(Id, 0, _, _, dev_)
    ;   sub_atom(Id, 0, _, _, lk_)
    ).
:- use_module(library(sha)).
:- use_module(library(csv)).
:- use_module(library(lists)).
:- use_module(library(apply)).

term_sha(T, Hex) :-
    copy_term(T, T1),
    numbervars(T1, 0, _),
    format(string(S), "~k", [T1]),
    sha_hash(S, H, [algorithm(sha256)]),
    hash_atom(H, Hex).

load_original :-
    clear_cases,
    load_cases('data/cases_handmade.pl'),
    load_cases('data/cases_dev.pl'),
    load_cases('data/cases_locked.pl').

%! components(+Tag) is det.
components(Tag) :-
    load_original,
    findall(row(Cfg, C, HC, HR, HT, HP),
            ( config(Cfg, _, Config),
              Cfg \== c7,                       % C7 = C5 with explain(off): identical except the empty trace
              original_case(C),
              diagnose(C, Config, result(C, St, Ds, Rk, Tr, Pl)),
              term_sha(St-Ds, HC), term_sha(Rk, HR), term_sha(Tr, HT), term_sha(Pl, HP) ),
            Rows0),
    findall(row(c7, C, HC, HR, HT, HP),
            ( config(c7, _, Config7), original_case(C),
              diagnose(C, Config7, result(C, St, Ds, Rk, Tr, Pl)),
              term_sha(St-Ds, HC), term_sha(Rk, HR), term_sha(Tr, HT), term_sha(Pl, HP) ),
            Rows7),
    append(Rows0, Rows7, Rows),
    format(atom(F), 'results/validation/components_~w.csv', [Tag]),
    csv_write_file(F, [row(config, case, conclusion, ranking, trace, plan)|Rows]),
    length(Rows, N),
    format("wrote ~w (~w rows)~n", [F, N]).

%! compare_components(+TagA, +TagB) is det.
compare_components(A, B) :-
    read_rows(A, RA), read_rows(B, RB),
    length(RA, NA), length(RB, NB),
    format("rows: ~w vs ~w~n", [NA, NB]),
    forall(member(Comp-I, [conclusion-3, ranking-4, trace-5, plan-6]),
           forall(member(Cfg, [c1, c2, c3, c4, c5, c6, c7]),
                  ( findall(C, ( member(R1, RA), arg(1, R1, Cfg), arg(2, R1, C), arg(I, R1, H1),
                                 member(R2, RB), arg(1, R2, Cfg), arg(2, R2, C), arg(I, R2, H2),
                                 H1 \== H2 ),
                            Diff),
                    length(Diff, K),
                    (   K =:= 0 -> true
                    ;   ( K =< 12 -> Show = Diff ; length(Show, 12), append(Show, _, Diff) ),
                        format("~w ~w: ~w differ ~w~n", [Comp, Cfg, K, Show])
                    ) ))),
    format("comparison done~n").

read_rows(Tag, Rows) :-
    format(atom(F), 'results/validation/components_~w.csv', [Tag]),
    csv_read_file(F, [_|Rows], [convert(false)]).
