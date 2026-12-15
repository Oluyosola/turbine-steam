/** <module> Check that documentation names only things that exist

    swipl -g check_doc_claims -t halt experiments/check_doc_claims.pl

For each formal document listed in doc_file/1, every code span (text between
backquotes) is examined:
  - a predicate indicator Name/Arity (also Module:Name/Arity and Name/A1,A2)
    must be defined in some loaded module or be a system predicate;
  - a repository path (contains '/' and starts with one of the top-level
    directories, or is a top-level file name) must exist. Spans containing
    *, <, >, YYYY or a space are templates and are skipped.
Prints every unresolved claim and fails if there is any.
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).

%  Load the whole system and every script, so their predicates are known.
:- load_files([ 'src/main.pl', 'experiments/run_all.pl', 'experiments/validation.pl',
                'experiments/multi_fault_analysis.pl', 'experiments/noise_review.pl',
                'experiments/interpolation_check.pl', 'data/handmade_builder.pl',
                'docs/gen_docs.pl' ], [silent(true)]).

doc_file('README.md').
doc_file('USER_GUIDE.md').
doc_file('docs/IMPLEMENTATION_HANDOVER.md').
doc_file('docs/IMPLEMENTATION_GAP_ANALYSIS.md').
doc_file('docs/RESEARCH_TRACEABILITY.md').
doc_file('docs/TECHNICAL_VALIDATION_REPORT.md').
doc_file('docs/METRICS_AUDIT.md').
doc_file('docs/NOISE_MODEL_REVIEW.md').
doc_file('docs/EQUATION_AUDIT.md').
doc_file('docs/ESSENTIAL_AUDIT_REMEDIATION_REPORT.md').
doc_file('docs/ACADEMIC_REPORT_EVIDENCE.md').
doc_file('docs/MULTI_FAULT_FAILURE_ANALYSIS.md').
doc_file('docs/TRACEABILITY.md').

top_dir(D) :- member(D, ['src/', 'data/', 'tests/', 'experiments/', 'results/', 'docs/']).

%! check_doc_claims is semidet.
check_doc_claims :-
    findall(F-Span, ( doc_file(F), exists_file(F), code_span(F, Span) ), Spans),
    findall(F-Span-Why, ( member(F-Span, Spans), unresolved(Span, Why) ), Bad0),
    sort(Bad0, Bad),
    length(Spans, NS),
    findall(x, ( member(_-S, Spans), claim_kind(S, _) ), Checked), length(Checked, NC),
    forall(member(F-S-W, Bad), format("~w: `~w` ~w~n", [F, S, W])),
    length(Bad, NB),
    format("~w code spans read, ~w claims checked, ~w unresolved~n", [NS, NC, NB]),
    NB =:= 0.

code_span(File, Span) :-
    read_file_to_string(File, S, []),
    split_string(S, "`", "", Parts),
    nth0(I, Parts, P), I mod 2 =:= 1,
    P \== "",
    atom_string(Span, P).

claim_kind(Span, test(File, Name)) :- file_test(Span, File, Name).
claim_kind(Span, pred(M, N, As)) :-
    \+ file_test(Span, _, _),
    pred_indicator(Span, M, N, As).
claim_kind(Span, path) :- repo_path(Span).

unresolved(Span, Why) :-
    claim_kind(Span, Kind),
    \+ resolved(Kind, Span),
    why(Kind, Why).

why(pred(_, _, _), 'predicate not defined').
why(test(_, _), 'test not found in file').
why(path, 'file or directory not found').

resolved(pred(M, N, As), _) :-
    forall(member(A, As), ( defined(M, N, A) ; data_term(N/A) )).
resolved(test(File0, Name), _) :-
    (   exists_file(File0) -> File = File0 ; atom_concat('tests/', File0, File), exists_file(File) ),
    read_file_to_string(File, S, []),
    (   atom_concat('test(', Name, Pat) ; atom_concat('begin_tests(', Name, Pat) ),   % a test or a test unit
    sub_string(S, _, _, _, Pat), !.                    % CUT: green — semidet existence test
resolved(path, Span) :-
    (   exists_file(Span) ; exists_directory(Span) ), !.   % CUT: green — semidet existence test

defined(M, N, A) :-
    functor(H, N, A),
    (   var(M)
    ->  ( current_module(M1), predicate_property(M1:H, defined),
          \+ predicate_property(M1:H, imported_from(_)) )
    ;   predicate_property(M:H, defined)
    ), !.                                                % CUT: green — existence test
defined(_, N, A) :-
    functor(H, N, A),
    predicate_property(system:H, defined).

%  Data terms named in the documents (result and trace structures, not predicates).
data_term(result/6).
data_term(plan_item/6).
data_term(step/2).
data_term(outcome/4).

%  file_test(+Span, -File, -Test): `tests/test_x.pl:test_name`.
file_test(Span, File, Name) :-
    sub_atom(Span, B, 4, _, '.pl:'),
    B3 is B + 3, sub_atom(Span, 0, B3, _, File),
    B4 is B + 4, sub_atom(Span, B4, _, 0, Name),
    atom_is_name(Name).

%  pred_indicator(+Span, -Module, -Name, -Arities): Name/A, M:Name/A, Name/A1,A2.
pred_indicator(Span, M, N, As) :-
    \+ sub_atom(Span, _, _, _, ' '),
    (   sub_atom(Span, B, 1, _, ':'), \+ sub_atom(Span, _, _, _, '::')
    ->  sub_atom(Span, 0, B, _, M), B1 is B + 1, sub_atom(Span, B1, _, 0, Rest),
        atom_is_name(M)
    ;   Rest = Span
    ),
    sub_atom(Rest, S, 1, _, '/'),
    sub_atom(Rest, 0, S, _, N), atom_is_name(N),
    S1 is S + 1, sub_atom(Rest, S1, _, 0, ArStr),
    atomic_list_concat(Parts, ',', ArStr),
    Parts \== [],
    maplist([P, A]>>( atom_number(P, A), integer(A), A >= 0 ), Parts, As).

atom_is_name(A) :-
    atom_codes(A, [C|Cs]),
    code_type(C, csymf), C >= 0'a, C =< 0'z,
    forall(member(X, Cs), code_type(X, csym)).

repo_path(Span) :-
    \+ ( member(Bad, ['*', '<', '>', 'YYYY', ' ', '{', '|']), sub_atom(Span, _, _, _, Bad) ),
    (   top_dir(D), sub_atom(Span, 0, _, _, D)
    ;   member(Span, ['README.md', 'USER_GUIDE.md', 'SPEC.md', 'ENGINEERING_DICTIONARY.md', 'VERSION'])
    ),
    \+ pred_indicator(Span, _, _, _),
    \+ file_test(Span, _, _).
