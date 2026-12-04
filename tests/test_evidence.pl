:- use_module('../src/case_db').
:- use_module('../src/symptoms').
:- use_module('../src/evidence').
:- use_module('../src/engine').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_v :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

ev(Obs, Opts, Ev) :-
    make_case(t_ev, full_load, Obs, []),
    symptom_table(t_ev, Opts, T),
    symptom_evidence(t_ev, T, Opts, Ev).

:- begin_tests(evidence, [setup(load_handmade_v)]).

test(present_is_one) :-
    ev([t_b=120], [], Ev), memberchk(bearing_temp_high-1.0, Ev).
test(borderline_fraction) :-                     % edge 95, warn 105
    ev([t_b=100], [], Ev), memberchk(bearing_temp_high-E, Ev), abs(E - 0.5) < 1e-9.
test(borderline_low_side) :-                     % P_o edge 1.3, warn 1.0
    ev([p_o=1.15], [], Ev), memberchk(oil_pressure_low-E, Ev), abs(E - 0.5) < 1e-9.
test(borderline_scaled) :-
    ev([t_b=100], [threshold_scale(2.0)], Ev), memberchk(bearing_temp_high-E, Ev), abs(E - 0.25) < 1e-9.
test(design_point_no_evidence) :-
    symptom_table(hm_00, [], T), symptom_evidence(hm_00, T, [], Ev), Ev == [].
test(transient_no_evidence) :-
    symptom_table(hm_02, [], T), symptom_evidence(hm_02, T, [], Ev),
    \+ memberchk(vibration_high_1x_2x-_, Ev).

test(weights, [nondet]) :-
    weight(fb_bearing, bearing_temp_high, [], 1.0),
    weight(fl_lubrication, bearing_temp_high, [], 0.5),
    weight(fl_lubrication, bearing_temp_high, [weights(1.0, 0.25)], 0.25).
test(set_takes_best_weight) :-
    evidence([bearing_temp_high-1.0], [fb_bearing, fl_lubrication], [], E), E =:= 1.0,
    evidence([bearing_temp_high-1.0], [fl_lubrication], [], E2), E2 =:= 0.5.
test(confidence_relative) :-
    confidence([bearing_temp_high-1.0], [[fb_bearing], [fl_lubrication]], [], [C1-_, C2-_]),
    abs(C1 - 2/3) < 1e-6, abs(C2 - 1/3) < 1e-6.

% Evidence ranks, it never creates or removes a candidate.
test(evidence_never_creates, [forall(member(C, [hm_03, hm_05, hm_07, hm_10, hm_04]))]) :-
    full_config(config(M, _)),
    diagnose(C, config(M, [evidence(on), explain(off)]), result(_, S, _, R1, _, _)),
    diagnose(C, config(M, [evidence(off), explain(off)]), result(_, S, _, R2, _, _)),
    findall(H, member(_-H, R1), H1), msort(H1, S1),
    findall(H, member(_-H, R2), H2), msort(H2, S2),
    S1 == S2.
test(evidence_breaks_tie) :-
    full_config(config(M, _)),
    diagnose(hm_10, config(M, [evidence(off), explain(off)]), result(_, _, D1, _, _, _)),
    diagnose(hm_10, config(M, [evidence(on), explain(off)]), result(_, _, D2, _, _, _)),
    D1 == [[fb_bearing], [fl_lubrication]],
    D2 == [[fb_bearing]].

:- end_tests(evidence).
