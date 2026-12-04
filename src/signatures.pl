:- module(signatures,
          [ mechanism/3,
            role/3,
            causes/2,
            excludes/2,
            weight/3,
            safety_class/1
          ]).

/** <module> Fault signatures (ENGINEERING_DICTIONARY.md section 6)

The single source of the mechanism groups (6.1) and of the M/s/x table (6.2).
rules_deductive.pl, and later abduction.pl, consistency.pl and evidence.pl,
read these facts; none of them restates the table.
*/

%! mechanism(?Mech, ?Fault, ?Symptoms) is nondet.
%  Mechanism group Mech of Fault: every symptom in Symptoms must be present
%  (dictionary 6.1). Each group is one fault_rule/5 clause with RuleId = Mech.
%  Example: mechanism(m_fl_cooling, F, S) gives F = fl_lubrication, S = [oil_temp_high].
mechanism(m_fv_response,  fv_valve,           [valve_flow_residual_high]).
mechanism(m_fb_thermal,   fb_bearing,         [bearing_temp_high]).
mechanism(m_fb_damage,    fb_bearing,         [hf_accel_high]).
mechanism(m_fl_pressure,  fl_lubrication,     [oil_pressure_low]).
mechanism(m_fl_cooling,   fl_lubrication,     [oil_temp_high]).
mechanism(m_fl_flow,      fl_lubrication,     [oil_temp_rise_high]).
mechanism(m_fs_water,     fs_seal,            [water_in_oil_high]).
mechanism(m_fs_gland,     fs_seal,            [gland_pressure_abnormal]).
mechanism(m_fg_hunting,   fg_governor,        [speed_hunting]).
mechanism(m_fg_offset,    fg_governor,        [speed_offset]).
mechanism(m_fr_sync,      fr_rotor,           [vibration_high_1x_2x]).
mechanism(m_fc_vacuum,    fc_condenser,       [exhaust_pressure_high]).
mechanism(m_fe_deposit,   fe_fouling,         [efficiency_drop, stage_pressure_residual_high]).
mechanism(m_fe_erosion,   fe_fouling,         [efficiency_drop, stage_pressure_residual_low]).
mechanism(m_ft_superheat, ft_steam_condition, [low_superheat]).
mechanism(m_ft_inlet,     ft_steam_condition, [inlet_out_of_range]).
mechanism(m_fd_casing,    fd_water_induction, [casing_dt_high]).
mechanism(m_fd_drain,     fd_water_induction, [drain_alarm]).
mechanism(m_fi_disagree,  fi_instrument,      [sensor_disagreement]).
mechanism(m_fi_power,     fi_instrument,      [power_residual_high]).
mechanism(m_fi_range,     fi_instrument,      [impossible_value]).
mechanism(m_fi_frozen,    fi_instrument,      [frozen]).
mechanism(m_fo_speed,     fo_overspeed,       [overspeed]).
mechanism(m_fo_trip,      fo_overspeed,       [trip_not_effective]).

%! role(?Fault, ?Symptom, ?Role) is nondet.
%  Role in {primary, supporting}: the M and s cells of dictionary 6.2.
%  Example: role(fl_lubrication, bearing_temp_high, R) gives R = supporting.
role(fv_valve,           valve_flow_residual_high,     primary).
role(fe_fouling,         valve_flow_residual_high,     supporting).
role(fv_valve,           speed_hunting,                supporting).
role(fg_governor,        speed_hunting,                primary).
role(fo_overspeed,       speed_hunting,                supporting).
role(fv_valve,           speed_offset,                 supporting).
role(fg_governor,        speed_offset,                 primary).
role(fo_overspeed,       speed_offset,                 supporting).
role(fb_bearing,         bearing_temp_high,            primary).
role(fl_lubrication,     bearing_temp_high,            supporting).
role(fr_rotor,           bearing_temp_high,            supporting).
role(fl_lubrication,     oil_pressure_low,             primary).
role(fl_lubrication,     oil_temp_high,                primary).
role(fb_bearing,         oil_temp_rise_high,           supporting).
role(fl_lubrication,     oil_temp_rise_high,           primary).
role(fb_bearing,         subsync_whirl,                supporting).
role(fl_lubrication,     subsync_whirl,                supporting).
role(fb_bearing,         hf_accel_high,                primary).
role(fl_lubrication,     hf_accel_high,                supporting).
role(fr_rotor,           hf_accel_high,                supporting).
role(fb_bearing,         vibration_high_1x_2x,         supporting).
role(fs_seal,            vibration_high_1x_2x,         supporting).
role(fr_rotor,           vibration_high_1x_2x,         primary).
role(fd_water_induction, vibration_high_1x_2x,         supporting).
role(fl_lubrication,     water_in_oil_high,            supporting).
role(fs_seal,            water_in_oil_high,            primary).
role(fl_lubrication,     gland_pressure_abnormal,      supporting).
role(fs_seal,            gland_pressure_abnormal,      primary).
role(fc_condenser,       exhaust_pressure_high,        primary).
role(fc_condenser,       exhaust_temp_high,            supporting).
role(fv_valve,           efficiency_drop,              supporting).
role(fs_seal,            efficiency_drop,              supporting).
role(fc_condenser,       efficiency_drop,              supporting).
role(fe_fouling,         efficiency_drop,              primary).
role(ft_steam_condition, efficiency_drop,              supporting).
role(fe_fouling,         stage_pressure_residual_high, primary).
role(fe_fouling,         stage_pressure_residual_low,  primary).
role(fb_bearing,         axial_shift,                  supporting).
role(fr_rotor,           axial_shift,                  supporting).
role(fe_fouling,         axial_shift,                  supporting).
role(fd_water_induction, axial_shift,                  supporting).
role(ft_steam_condition, low_superheat,                primary).
role(fd_water_induction, low_superheat,                supporting).
role(ft_steam_condition, inlet_out_of_range,           primary).
role(fd_water_induction, inlet_out_of_range,           supporting).
role(fr_rotor,           casing_dt_high,               supporting).
role(fd_water_induction, casing_dt_high,               primary).
role(fr_rotor,           drain_alarm,                  supporting).
role(fd_water_induction, drain_alarm,                  primary).
role(fg_governor,        overspeed,                    supporting).
role(fo_overspeed,       overspeed,                    primary).
role(fg_governor,        trip_not_effective,           supporting).
role(fo_overspeed,       trip_not_effective,           primary).
role(fi_instrument,      sensor_disagreement,          primary).
role(fi_instrument,      power_residual_high,          primary).
role(fi_instrument,      impossible_value,             primary).
role(fi_instrument,      frozen,                       primary).

%! excludes(?Fault, ?Symptom) is nondet.
%  The x cells of dictionary 6.2: a present Symptom argues against Fault as a
%  single fault. Set-level treatment is dictionary 6.3 rule 3.
excludes(fg_governor,        valve_flow_residual_high).
excludes(fb_bearing,         oil_pressure_low).
excludes(fb_bearing,         oil_temp_high).
excludes(fv_valve,           stage_pressure_residual_high).
excludes(ft_steam_condition, casing_dt_high).
excludes(ft_steam_condition, drain_alarm).

%! causes(?Fault, ?Symptom) is nondet.
%  Fault can produce Symptom (a primary or supporting role).
causes(F, S) :-
    role(F, S, _).

%! weight(?Fault, ?Symptom, ?W) is nondet.
%  Default evidence weight: 1.0 for primary, 0.5 for supporting (dictionary 6.2).
%  The sensitivity study varies these through its own configuration.
weight(F, S, 1.0) :- role(F, S, primary).
weight(F, S, 0.5) :- role(F, S, supporting).

%! safety_class(?Fault) is nondet.
%  Faults whose severe symptoms rank a candidate first (SPEC 4.5, item 2).
safety_class(fo_overspeed).
safety_class(fd_water_induction).
safety_class(fl_lubrication).
