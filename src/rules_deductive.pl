:- module(rules_deductive,
          [ fault_rule/4,
            fault_rule/5,
            exclusions_clear/4,
            present/4
          ]).

/** <module> Deductive diagnosis rules (SPEC 3.4, dictionary 6.1 and 6.3 rule 1)

One Horn clause per mechanism group; the RuleId is the mechanism id and the
body requires every symptom of the group (signatures:mechanism/3) to be
present. test_rules.pl checks that the clause bodies and mechanism/3 agree.

Exclusions are checked by exclusions_clear/4, which reads each status and
tests its value. It never applies \+ to a symptom that may be unknown.
*/

:- use_module(symptoms).
:- use_module(signatures).
:- use_module(library(lists)).

%! fault_rule(?RuleId, ?Fault, +Case, -Support) is nondet.
%  fault_rule/5 with the default options.
%  Example: with obs(C, t_l_in, 55) and every exclusion of fl_lubrication observed,
%  fault_rule(m_fl_cooling, F, C, S) gives F = fl_lubrication,
%  S = [symptom(oil_temp_high, present(warn))].
fault_rule(R, F, C, Support) :-
    fault_rule(R, F, C, [], Support).

%! fault_rule(?RuleId, ?Fault, +Case, +Opts, -Support) is nondet.
%  Rule RuleId concludes Fault for Case under Opts. Support lists the present
%  symptoms used, then an unverified_exclusion(S) for each exclusion of Fault
%  whose status is unknown, borderline, transient or expected.
fault_rule(m_fv_response, fv_valve, C, Opts, Support) :-
    present(C, valve_flow_residual_high, Opts, S1),
    exclusions_clear(fv_valve, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fb_thermal, fb_bearing, C, Opts, Support) :-
    present(C, bearing_temp_high, Opts, S1),
    exclusions_clear(fb_bearing, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fb_damage, fb_bearing, C, Opts, Support) :-
    present(C, hf_accel_high, Opts, S1),
    exclusions_clear(fb_bearing, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fl_pressure, fl_lubrication, C, Opts, Support) :-
    present(C, oil_pressure_low, Opts, S1),
    exclusions_clear(fl_lubrication, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fl_cooling, fl_lubrication, C, Opts, Support) :-
    present(C, oil_temp_high, Opts, S1),
    exclusions_clear(fl_lubrication, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fl_flow, fl_lubrication, C, Opts, Support) :-
    present(C, oil_temp_rise_high, Opts, S1),
    exclusions_clear(fl_lubrication, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fs_water, fs_seal, C, Opts, Support) :-
    present(C, water_in_oil_high, Opts, S1),
    exclusions_clear(fs_seal, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fs_gland, fs_seal, C, Opts, Support) :-
    present(C, gland_pressure_abnormal, Opts, S1),
    exclusions_clear(fs_seal, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fg_hunting, fg_governor, C, Opts, Support) :-
    present(C, speed_hunting, Opts, S1),
    exclusions_clear(fg_governor, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fg_offset, fg_governor, C, Opts, Support) :-
    present(C, speed_offset, Opts, S1),
    exclusions_clear(fg_governor, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fr_sync, fr_rotor, C, Opts, Support) :-
    present(C, vibration_high_1x_2x, Opts, S1),
    exclusions_clear(fr_rotor, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fc_vacuum, fc_condenser, C, Opts, Support) :-
    present(C, exhaust_pressure_high, Opts, S1),
    exclusions_clear(fc_condenser, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fe_deposit, fe_fouling, C, Opts, Support) :-
    present(C, efficiency_drop, Opts, S1),
    present(C, stage_pressure_residual_high, Opts, S2),
    exclusions_clear(fe_fouling, C, Opts, U),
    append([S1, S2], U, Support).
fault_rule(m_fe_erosion, fe_fouling, C, Opts, Support) :-
    present(C, efficiency_drop, Opts, S1),
    present(C, stage_pressure_residual_low, Opts, S2),
    exclusions_clear(fe_fouling, C, Opts, U),
    append([S1, S2], U, Support).
fault_rule(m_ft_superheat, ft_steam_condition, C, Opts, Support) :-
    present(C, low_superheat, Opts, S1),
    exclusions_clear(ft_steam_condition, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_ft_inlet, ft_steam_condition, C, Opts, Support) :-
    present(C, inlet_out_of_range, Opts, S1),
    exclusions_clear(ft_steam_condition, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fd_casing, fd_water_induction, C, Opts, Support) :-
    present(C, casing_dt_high, Opts, S1),
    exclusions_clear(fd_water_induction, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fd_drain, fd_water_induction, C, Opts, Support) :-
    present(C, drain_alarm, Opts, S1),
    exclusions_clear(fd_water_induction, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fi_disagree, fi_instrument, C, Opts, Support) :-
    present(C, sensor_disagreement, Opts, S1),
    exclusions_clear(fi_instrument, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fi_power, fi_instrument, C, Opts, Support) :-
    present(C, power_residual_high, Opts, S1),
    exclusions_clear(fi_instrument, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fi_range, fi_instrument, C, Opts, Support) :-
    present(C, impossible_value, Opts, S1),
    exclusions_clear(fi_instrument, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fi_frozen, fi_instrument, C, Opts, Support) :-
    present(C, frozen, Opts, S1),
    exclusions_clear(fi_instrument, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fo_speed, fo_overspeed, C, Opts, Support) :-
    present(C, overspeed, Opts, S1),
    exclusions_clear(fo_overspeed, C, Opts, U),
    append([S1], U, Support).
fault_rule(m_fo_trip, fo_overspeed, C, Opts, Support) :-
    present(C, trip_not_effective, Opts, S1),
    exclusions_clear(fo_overspeed, C, Opts, U),
    append([S1], U, Support).

%! present(+Case, +Symptom, +Opts, -Support) is semidet.
%  Symptom is present(L) for Case; Support = symptom(Symptom, present(L)).
present(C, S, Opts, symptom(S, present(L))) :-
    symptom(C, S, Opts, present(L)).

%! exclusions_clear(+Fault, +Case, +Opts, -Unverified) is semidet.
%  Dictionary 6.3 rule 1. Fails if an exclusion symptom of Fault is present.
%  Otherwise Unverified lists unverified_exclusion(S) for every exclusion whose
%  status is not absent. A symptom not evaluated in the regime is neither.
%  Example: bearing case with P_o missing gives
%  Unverified = [unverified_exclusion(oil_pressure_low)].
exclusions_clear(F, C, Opts, Unverified) :-
    findall(S-St, ( excludes(F, S), symptom(C, S, Opts, St) ), Pairs),
    \+ memberchk(_-present(_), Pairs),          % closed, fully computed list
    findall(unverified_exclusion(S),
            ( member(S-St, Pairs), St \== absent ),
            Unverified).
