:- module(case_db,
          [ case/3,
            obs/3,
            flag/3,
            label/2,
            expected_actions/2,
            provenance/2,
            meta/3,
            load_cases/1,
            clear_cases/0,
            regime_of/2
          ]).

/** <module> Case store: case-specific facts

Case files contain only facts of the forms listed below. A variable with no
obs/3 fact is missing; a flag with no flag/3 fact is unknown. No sentinel
values are ever stored.
*/

:- dynamic case/3, obs/3, flag/3, label/2, expected_actions/2,
           provenance/2, meta/3.

%! load_cases(+File) is det.
%  Read every fact from File and add it to the store. Unknown terms raise an error,
%  so a malformed case file cannot load silently.
load_cases(File) :-
    setup_call_cleanup(
        open(File, read, In),
        read_facts(In),
        close(In)).

read_facts(In) :-
    read_term(In, T, []),
    (   T == end_of_file
    ->  true
    ;   add_fact(T),
        read_facts(In)
    ).

add_fact(T) :-
    case_fact(T), !,                    % CUT: green — case_fact/1 is a type test with one answer
    assertz(T).
add_fact((:- _)) :- !.                  % CUT: green — directives in data files are ignored
add_fact(T) :-
    domain_error(case_fact, T).

case_fact(case(_,_,_)).
case_fact(obs(_,_,_)).
case_fact(flag(_,_,_)).
case_fact(label(_,_)).
case_fact(expected_actions(_,_)).
case_fact(provenance(_,_)).
case_fact(meta(_,_,_)).

%! clear_cases is det.
%  Remove every case fact from the store.
clear_cases :-
    retractall(case(_,_,_)),
    retractall(obs(_,_,_)),
    retractall(flag(_,_,_)),
    retractall(label(_,_)),
    retractall(expected_actions(_,_)),
    retractall(provenance(_,_)),
    retractall(meta(_,_,_)).

%! regime_of(+Case, -Regime) is semidet.
%  The regime the case states. Never inferred.
regime_of(C, R) :-
    case(C, R, _).
