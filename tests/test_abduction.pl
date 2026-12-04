:- use_module('../src/case_db').
:- use_module('../src/symptoms').
:- use_module('../src/abduction').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_a :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

abd(Obs, Flags, Opts, E) :-
    make_case(t_abd, full_load, Obs, Flags),
    symptom_table(t_abd, [], T),
    abduce(T, Opts, E).

:- begin_tests(abduction, [setup(load_handmade_a)]).

test(nothing_present) :-
    symptom_table(hm_00, [], T), abduce(T, [], E), E == [].

% Minimality: a subset that explains suppresses every superset.
test(minimal_single) :-
    abd([p_o=0.9], [], [], E), E == [[fl_lubrication]].
test(minimal_sets_helper) :-
    minimal_sets([[a,b],[a],[b,c],[a,b,c]], M), M == [[a],[b,c]].

test(multi_fault_cover) :-
    abd([p_o=0.9, p_ex=18], [], [], E), E == [[fc_condenser, fl_lubrication]].

% Unknown neither confirms nor refutes: with the oil measurements missing,
% F_L stays a candidate for the hot bearing.
test(unknown_does_not_refute) :-
    abd([t_b=110, p_o=missing, t_l_in=missing, t_l_out=missing], [], [], E),
    E == [[fb_bearing], [fl_lubrication]].
test(absent_refutes) :-
    abd([t_b=110], [], [], E), E == [[fb_bearing]],
    symptom_table(t_abd, [], T), refuted(T, fl_lubrication).
test(borderline_does_not_refute) :-
    make_case(t_abd, full_load, [t_b=110, p_o=1.2, t_l_in=51, t_l_out=66], []),
    symptom_table(t_abd, [], T),
    \+ refuted(T, fl_lubrication).

% The four exclusion-crossing pairs of dictionary 6.3 rule 3 are reachable.
test(pair_fb_fl) :-
    abd([t_b=110, p_o=0.9, z_ax=0.3], [], [], E),
    E == [[fb_bearing, fl_lubrication]].
test(pair_fv_fg) :-
    abd([x_v=90, n_r=3040], [trip_cmd=true], [], E),
    memberchk([fg_governor, fv_valve], E).
test(pair_fv_fe) :-
    abd([x_v=90, eta_t=0.81, p_1=44.94, n_r=3040], [], [], E),
    memberchk([fe_fouling, fv_valve], E).
test(pair_ft_fd) :-
    abd([t_in=420, dt_case=35, eta_t=0.81], [], [], E),
    E == [[fd_water_induction, ft_steam_condition]].
test(single_rejected_by_exclusion, [nondet]) :-
    make_case(t_abd, full_load, [t_b=110, p_o=0.9], []),
    symptom_table(t_abd, [], T),
    set_excluded(T, [fb_bearing], excluded(fb_bearing, oil_pressure_low)),
    \+ set_excluded(T, [fb_bearing, fl_lubrication], _).

test(max_faults_bound) :-
    abd([p_o=0.9, p_ex=18], [], [max_faults(1)], E), E == [].
test(single_fault_mode) :-
    abd([p_o=0.9, p_ex=18], [], [multi_fault(off)], E),
    E == [[fl_lubrication], [fc_condenser]].

test(subsets) :-
    findall(S, subsets_of_size(2, [a,b,c], S), Ss), Ss == [[a,b],[a,c],[b,c]].

:- end_tests(abduction).
