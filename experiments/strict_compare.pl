/** <module> Strict comparison of two result directories (Phase 1.1 verification)

    swipl -g "strict_compare('results/v2', 'results/v3')" -t halt experiments/strict_compare.pl

For every metric CSV produced by run_all/2 in both directories: removes only
the CPU-time column(s) (mean_ms, cpu_ms_median) and the mean_ms summary row,
then requires the same header, the same number and order of rows, and every
remaining cell to be equal as text. timing.csv is compared on its case and
configuration columns only. Writes NewDir/strict_comparison_with_<old>.csv.

Unlike run_all:compare_results/2 (which allows appended rows and columns, see
audit finding AUD-15), this check fails on any missing, extra, duplicated or
reordered row or column.
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module(library(csv)).
:- use_module(library(lists)).
:- use_module(library(apply)).

timing_col(mean_ms).
timing_col(cpu_ms_median).

strict_file('ablation.csv'). strict_file('by_test.csv').
strict_file('sensitivity.csv'). strict_file('headline_metrics.csv').
strict_file('ambiguity_by_config.csv'). strict_file('ambiguity_by_test.csv').
strict_file('false_alarms.csv').
strict_file(F) :- member(C, [c1, c2, c3, c4, c5, c6, c7]),
    member(P, [metrics_, confusion_]), atomic_list_concat([P, C, '.csv'], F).
strict_file(F) :- member(F0, ['ablation.csv', 'by_test.csv', 'false_alarms.csv']), atom_concat('dev/', F0, F).
strict_file(F) :- member(C, [c1, c2, c3, c4, c5, c6, c7]),
    member(P, [metrics_, confusion_]), atomic_list_concat(['dev/', P, C, '.csv'], F).

strip([H|B], [Keep|Rows]) :-
    H =.. [_|Hs],
    findall(I, ( nth1(I, Hs, C), \+ timing_col(C) ), Is),
    select_cells(Is, Hs, Keep),
    exclude(timing_row, B, B1),
    maplist(row_cells(Is), B1, Rows).

timing_row(R) :-
    R =.. [_, F|_],
    timing_col(F).

row_cells(Is, R, Cells) :-
    R =.. [_|Vs],
    select_cells(Is, Vs, Cells).

select_cells(Is, Vs, Cells) :-
    findall(V, ( member(I, Is), nth1(I, Vs, V) ), Cells).

%! strict_compare(+OldDir, +NewDir) is det.
strict_compare(Old, New) :-
    findall(row(F, Status, NO, NN),
            ( strict_file(F),
              atomic_list_concat([Old, '/', F], A), exists_file(A),
              atomic_list_concat([New, '/', F], B),
              compare_one(A, B, Status, NO, NN) ),
            Rows0),
    atomic_list_concat([Old, '/timing.csv'], TA), atomic_list_concat([New, '/timing.csv'], TB),
    (   exists_file(TA)
    ->  timing_keys(TA, KA), timing_keys(TB, KB), length(KA, LA), length(KB, LB),
        ( KA == KB -> TS = identical_case_config_rows ; TS = different ),
        append(Rows0, [row('timing.csv', TS, LA, LB)], Rows)
    ;   Rows = Rows0
    ),
    file_base_name(Old, OB),
    atomic_list_concat([New, '/strict_comparison_with_', OB, '.csv'], Out),
    csv_write_file(Out, [row(file, status, rows_old, rows_new)|Rows]),
    aggregate_all(count, member(row(_, identical, _, _), Rows), NI),
    aggregate_all(count, member(row(_, identical_case_config_rows, _, _), Rows), NT),
    length(Rows, N), ND is N - NI - NT,
    format("~w files: ~w identical, ~w timing (rows identical), ~w different; written ~w~n",
           [N, NI, NT, ND, Out]).

compare_one(A, B, Status, NO, NN) :-
    csv_read_file(A, RA, [convert(false)]), strip(RA, SA), length(SA, NO),
    (   exists_file(B)
    ->  csv_read_file(B, RB, [convert(false)]), strip(RB, SB), length(SB, NN),
        ( SA == SB -> Status = identical ; Status = different )
    ;   Status = missing, NN = 0
    ).

timing_keys(F, Keys) :-
    csv_read_file(F, [_|Rows], [convert(false)]),
    findall(C-G, member(row(C, G, _, _), Rows), Keys).
