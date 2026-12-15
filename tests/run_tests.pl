% Entry point: swipl -g run_tests -t halt tests/run_tests.pl
% Test files are loaded relative to this file; the working directory is set to
% the project root so that data paths such as data/cases_handmade.pl resolve.

:- use_module(library(plunit)).

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- ensure_loaded(test_thresholds).
:- ensure_loaded(test_indicators).
:- ensure_loaded(test_symptoms).
:- ensure_loaded(test_defaults).
:- ensure_loaded(test_rules).
:- ensure_loaded(test_abduction).
:- ensure_loaded(test_consistency).
:- ensure_loaded(test_evidence).
:- ensure_loaded(test_engine).
:- ensure_loaded(test_explain).
:- ensure_loaded(test_planner).
:- ensure_loaded(test_end_to_end).
:- ensure_loaded(test_cuts).
:- ensure_loaded(test_metrics).
:- ensure_loaded(test_numeric_domain).
