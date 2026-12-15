/** <module> Validation snapshots: checksums and diagnostic-behaviour fingerprints

    swipl -g "snapshot(Tag)" -t halt experiments/validation.pl

writes `docs/validation/snapshot_<Tag>.txt` with:
  - the SHA-256 of data/cases_locked.pl;
  - the SHA-256 of every file of the historical results (`results/`, excluding
    `results/v2/`, `results/validation/` and any `results/repro_*` directory);
  - a behaviour fingerprint per configuration C1-C7: the SHA-256 of the
    concatenated per-case SHA-256 of the full result term (status, diagnoses,
    ranking, trace, plan) over the original cases (the 12 original handmade
    cases, the 108 development cases and the 300 locked cases).

Per-case hashes are written to `results/validation/behaviour_<Tag>.csv` so a
difference can be located. CPU time is not part of the result term, so the
fingerprint is deterministic.
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module('../src/case_db').
:- use_module('../src/engine').
:- use_module(configs).
:- use_module(library(sha)).
:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(csv)).

%! original_handmade(?Id) is nondet.
%  The handmade cases that existed before the technical-validation phase.
original_handmade(Id) :-
    member(Id, [hm_00, hm_empty, hm_01, hm_02, hm_03, hm_04, hm_05, hm_06,
                hm_07, hm_08, hm_09, hm_10]).

%! original_case(?Id) is nondet.
original_case(Id) :-
    case(Id, _, _),
    (   original_handmade(Id)
    ;   sub_atom(Id, 0, _, _, dev_)
    ;   sub_atom(Id, 0, _, _, lk_)
    ).

%! file_sha256(+File, -Hex) is det.
file_sha256(File, Hex) :-
    read_file_to_codes(File, Codes, [type(binary)]),
    sha_hash(Codes, H, [algorithm(sha256)]),
    hash_atom(H, Hex).

%! historical_result_files(-Files) is det.
%  Every regular file under results/ except results/v2/, results/v3/, results/validation/ and results/repro_*/
historical_result_files(Files) :-
    findall(F, ( directory_member('results', F, [recursive(true)]),
                 exists_file(F),
                 \+ sub_atom(F, 0, _, _, 'results/v2/'),
                 \+ sub_atom(F, 0, _, _, 'results/v3/'),     % Phase 1.1 results
                 \+ sub_atom(F, 0, _, _, 'results/validation/'),
                 \+ sub_atom(F, 0, _, _, 'results/repro_') ),
            F0),
    msort(F0, Files).

%! behaviour_hashes(+Config, -Pairs) is det.
%  Case-Hex for every original case, Hex = SHA-256 of the printed result term.
behaviour_hashes(Cfg, Pairs) :-
    findall(C, original_case(C), Cs0),
    msort(Cs0, Cs),
    findall(C-Hex,
            ( member(C, Cs),
              diagnose(C, Cfg, R),
              format(codes(Codes), "~q", [R]),
              sha_hash(Codes, H, [algorithm(sha256)]),
              hash_atom(H, Hex) ),
            Pairs).

combined_hash(Pairs, Hex) :-
    findall(X, member(_-X, Pairs), Xs),
    atomic_list_concat(Xs, All),
    atom_codes(All, Codes),
    sha_hash(Codes, H, [algorithm(sha256)]),
    hash_atom(H, Hex).

%! snapshot(+Tag) is det.
snapshot(Tag) :-
    clear_cases,
    load_cases('data/cases_handmade.pl'),
    load_cases('data/cases_dev.pl'),
    load_cases('data/cases_locked.pl'),
    make_directory_path('docs/validation'),
    make_directory_path('results/validation'),
    format(atom(Out), 'docs/validation/snapshot_~w.txt', [Tag]),
    format(atom(BOut), 'results/validation/behaviour_~w.csv', [Tag]),
    file_sha256('data/cases_locked.pl', LockedHex),
    historical_result_files(Files),
    findall(C, original_case(C), OC), length(OC, NOC),
    findall(Id-Pairs-Hex,
            ( config(Id, _, Cfg), behaviour_hashes(Cfg, Pairs), combined_hash(Pairs, Hex) ),
            Beh),
    findall(row(Id, C, X), ( member(Id-Pairs-_, Beh), member(C-X, Pairs) ), Rows),
    csv_write_file(BOut, [row(config, case, result_sha256)|Rows]),
    setup_call_cleanup(open(Out, write, S),
        ( format(S, "snapshot: ~w~n", [Tag]),
          format(S, "locked_set_sha256: ~w~n", [LockedHex]),
          format(S, "original_cases: ~w~n", [NOC]),
          forall(member(Id-_-Hex, Beh), format(S, "behaviour_~w: ~w~n", [Id, Hex])),
          length(Files, NF),
          format(S, "historical_result_files: ~w~n", [NF]),
          forall(member(F, Files), ( file_sha256(F, H), format(S, "~w  ~w~n", [H, F]) )) ),
        close(S)),
    format("wrote ~w (~w historical files, ~w original cases)~n", [Out, NF, NOC]).
