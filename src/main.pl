/** <module> Entry point and command-line interface

    swipl src/main.pl

loads the system and every case file that exists, then gives the queries
of USER_GUIDE.md:

    ?- run_case(hm_05).        diagnose, explain and plan with the full system
    ?- diagnose(hm_05).        short result
    ?- explain(hm_05).         numbered explanation
    ?- plan(hm_05).            maintenance plan
    ?- diagnose(hm_07, config([deductive], []), R).
    ?- solve_traced(fault_rule(R, F, hm_05, S), 20, T), print_trace(T).
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module(case_db).
:- use_module(ontology).
:- use_module(thresholds).
:- use_module(steam_props).
:- use_module(indicators).
:- use_module(symptoms).
:- use_module(defaults).
:- use_module(signatures).
:- use_module(rules_deductive).
:- use_module(abduction).
:- use_module(consistency).
:- use_module(evidence).
:- use_module(planner).
:- use_module(engine).
:- use_module(explain).
:- use_module(trace_sld).

%! load_all_cases is det.
%  Clears the case store and loads every case file that exists.
load_all_cases :-
    clear_cases,
    forall(( member(F, ['data/cases_handmade.pl', 'data/cases_dev.pl', 'data/cases_locked.pl']),
             exists_file(F) ),
           load_cases(F)).

:- initialization(load_all_cases).

%! diagnose(+CaseId) is det.
%  Diagnoses CaseId with the full system and prints status, conclusion and ranking.
diagnose(C) :-
    full_config(Cfg),
    diagnose(C, Cfg, R),
    R = result(C, St, Ds, Rk, _, _),
    format("Case ~w: ~w~n  conclusion: ~w~n  ranked (relative confidence, not a probability):~n", [C, St, Ds]),
    forall(member(S-H, Rk),
           (   number(S) -> format("    ~3f  ~w~n", [S, H]) ; format("    ~w  ~w~n", [S, H]) )).


%! explain(+CaseId) is det.
%  Prints the numbered explanation of the full-system result.
explain(C) :-
    full_config(Cfg),
    diagnose(C, Cfg, R),
    print_explanation(R).

%! plan(+CaseId) is det.
%  Prints the maintenance plan of the full-system result.
plan(C) :-
    full_config(Cfg),
    diagnose(C, Cfg, R),
    R = result(C, St, _, _, _, Plan),
    (   St == diagnosed
    ->  current_output(S), print_plan(S, Plan)
    ;   format("Case ~w: ~w, no corrective plan.~n", [C, St])
    ).

%! run_case(+CaseId) is det.
%  Diagnosis, explanation and plan for one case.
run_case(C) :-
    full_config(Cfg),
    diagnose(C, Cfg, R),
    print_explanation(R).
