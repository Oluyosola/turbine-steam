:- use_module('../src/case_db').
:- use_module('../src/rules_deductive').
:- use_module('../src/signatures').
:- use_module('../src/ontology').
:- use_module(case_builder).
:- use_module(library(plunit)).
:- use_module(library(lists)).

load_handmade_r :-
    clear_cases,
    load_cases('data/cases_handmade.pl').

%  trigger(Mech, Regime, ObsChanges, FlagChanges): a full-load case in which
%  every symptom of the mechanism group is present.
trigger(m_fv_response,  full_load, [x_v=90], []).
trigger(m_fb_thermal,   full_load, [t_b=110], []).
trigger(m_fb_damage,    full_load, [a_rms=15], []).
trigger(m_fl_pressure,  full_load, [p_o=0.9], []).
trigger(m_fl_cooling,   full_load, [t_l_in=55, t_l_out=70], []).
trigger(m_fl_flow,      full_load, [t_l_out=72], []).
trigger(m_fs_water,     full_load, [w_oil=150], []).
trigger(m_fs_gland,     full_load, [p_gl=45], []).
trigger(m_fg_hunting,   full_load, [sigma_n=8], []).
trigger(m_fg_offset,    full_load, [n_r=3040], []).
trigger(m_fr_sync,      full_load, [v_rms=5, v_rms_2=5, f_v=1.0], []).
trigger(m_fc_vacuum,    full_load, [p_ex=18], []).
trigger(m_fe_deposit,   full_load, [eta_t=0.81, p_1=44.94], []).
trigger(m_fe_erosion,   full_load, [eta_t=0.81, p_1=39.06], []).
trigger(m_ft_superheat, full_load, [t_in=420], []).
trigger(m_ft_inlet,     full_load, [p_in=54], []).
trigger(m_fd_casing,    full_load, [dt_case=35], []).
trigger(m_fd_drain,     full_load, [], [drain_alarm=true]).
trigger(m_fi_disagree,  full_load, [v_rms_2=1.0], []).
trigger(m_fi_power,     full_load, [p_sh=21], []).
trigger(m_fi_range,     full_load, [f_v=25], []).
trigger(m_fi_frozen,    full_load, [], [frozen_vars=[a_rms]]).
trigger(m_fo_speed,     full_load, [n_r=3200], []).
trigger(m_fo_trip,      full_load, [], [trip_cmd=true]).

%  The same changes with every changed observation and flag made missing.
missing_version(Changes, Missing) :-
    findall(V=missing, member(V=_, Changes), Missing).

body_symptoms(Mech, Ss) :-
    clause(rules_deductive:fault_rule(Mech, _, _, _, _), Body),
    findall(S, sub_goal(Body, present(_, S, _, _)), Ss).

sub_goal((A, B), G) :- ( sub_goal(A, G) ; sub_goal(B, G) ).
sub_goal(G, G) :- G \= (_, _).

:- begin_tests(rules, [setup(load_handmade_r)]).

% Each mechanism has exactly one clause, and its body tests exactly the group.
test(clauses_match_mechanisms, [forall(mechanism(M, F, Ss))]) :-
    findall(F1, clause(rules_deductive:fault_rule(M, F1, _, _, _), _), [F]),
    body_symptoms(M, Ss).
test(no_rule_without_mechanism) :-
    forall(clause(rules_deductive:fault_rule(M, F, _, _, _), _), mechanism(M, F, _)).
test(every_fault_has_a_mechanism, [forall(fault(F))]) :-
    once(mechanism(_, F, _)).
test(every_mechanism_has_a_trigger, [forall(mechanism(M, _, _))]) :-
    trigger(M, _, _, _).

test(positive, [forall(trigger(M, R, Obs, Flags))]) :-
    mechanism(M, F, Ss),
    make_case(t_rule, R, Obs, Flags),
    fault_rule(M, F, t_rule, Support),
    forall(member(S, Ss), memberchk(symptom(S, present(_)), Support)).

test(negative_design_point) :-
    \+ fault_rule(_, _, hm_00, _).

% Missing is not present: with the group's inputs missing, the rule does not fire.
test(negative_missing, [forall(trigger(M, R, Obs, Flags))]) :-
    missing_version(Obs, Obs1),
    missing_version(Flags, Flags1),
    make_case(t_rule, R, Obs1, Flags1),
    \+ fault_rule(M, _, t_rule, _).

test(support_exact) :-
    make_case(t_rule, full_load, [t_b=110], []),
    fault_rule(m_fb_thermal, fb_bearing, t_rule, S),
    S == [symptom(bearing_temp_high, present(warn))].

% Exclusions (dictionary 6.3 rule 1): a present exclusion blocks the rule.
test(fb_blocked_by_low_oil_pressure) :-
    make_case(t_rule, full_load, [t_b=110, p_o=0.9], []),
    \+ fault_rule(_, fb_bearing, t_rule, _),
    fault_rule(m_fl_pressure, fl_lubrication, t_rule, _).
test(fb_blocked_by_hot_oil) :-
    make_case(t_rule, full_load, [a_rms=15, t_l_in=55, t_l_out=70], []),
    \+ fault_rule(_, fb_bearing, t_rule, _).
test(fg_blocked_by_valve_residual) :-
    make_case(t_rule, full_load, [n_r=3040, x_v=90], []),
    \+ fault_rule(_, fg_governor, t_rule, _),
    fault_rule(m_fv_response, fv_valve, t_rule, _).
test(fv_blocked_by_stage_residual) :-
    make_case(t_rule, full_load, [x_v=90, p_1=44.94], []),
    \+ fault_rule(_, fv_valve, t_rule, _).
test(ft_blocked_by_casing_dt) :-
    make_case(t_rule, full_load, [p_in=54, dt_case=35], []),
    \+ fault_rule(_, ft_steam_condition, t_rule, _),
    fault_rule(m_fd_casing, fd_water_induction, t_rule, _).
test(ft_blocked_by_drain_alarm) :-
    make_case(t_rule, full_load, [p_in=54], [drain_alarm=true]),
    \+ fault_rule(_, ft_steam_condition, t_rule, _).

% Unknown or borderline exclusions do not block; they are reported.
test(unverified_missing) :-
    make_case(t_rule, full_load, [t_b=110, p_o=missing], []),
    fault_rule(m_fb_thermal, fb_bearing, t_rule, S),
    memberchk(unverified_exclusion(oil_pressure_low), S).
test(unverified_borderline) :-
    make_case(t_rule, full_load, [t_b=110, p_o=1.2], []),
    fault_rule(m_fb_thermal, fb_bearing, t_rule, S),
    memberchk(unverified_exclusion(oil_pressure_low), S),
    \+ memberchk(unverified_exclusion(oil_temp_high), S).
test(unverified_missing_flag) :-
    make_case(t_rule, full_load, [p_in=54], [drain_alarm=missing]),
    fault_rule(m_ft_inlet, ft_steam_condition, t_rule, S),
    memberchk(unverified_exclusion(drain_alarm), S).

% A transient symptom (d2) does not fire a rule.
test(transient_does_not_fire) :-
    make_case(t_rule, startup, [n_r=1800, v_rms=5, v_rms_2=5, f_v=1.0], []),
    \+ fault_rule(m_fr_sync, _, t_rule, _),
    fault_rule(m_fr_sync, fr_rotor, t_rule, [defaults(off)], _).

:- end_tests(rules).
