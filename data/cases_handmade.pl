% Handmade cases for unit tests and the report's worked examples.
% Synthetic values built around the reference machine (dictionary section 1).
% They are not plant measurements.

% hm_00: design point, full load, every core variable at its reference value.
case(hm_00, full_load, [normal]).
obs(hm_00, p_in,    60).
obs(hm_00, t_in,    480).
obs(hm_00, p_1,     42).
obs(hm_00, p_ex,    8).
obs(hm_00, t_ex,    41.5).
obs(hm_00, m_s,     24).
obs(hm_00, n_r,     3000).
obs(hm_00, p_sh,    24.28).
obs(hm_00, p_o,     1.5).
obs(hm_00, t_b,     85).
obs(hm_00, t_l_in,  45).
obs(hm_00, t_l_out, 60).
obs(hm_00, dp_v,    2.5).
obs(hm_00, x_v,     80).
obs(hm_00, e_g,     0).
obs(hm_00, sigma_n, 1.0).
obs(hm_00, v_rms,   1.8).
obs(hm_00, v_rms_2, 1.8).
obs(hm_00, a_rms,   4.0).
obs(hm_00, f_v,     1.0).
obs(hm_00, eta_t,   0.84).
obs(hm_00, dt_case, 10).
obs(hm_00, z_ax,    0.05).
obs(hm_00, w_oil,   40).
obs(hm_00, p_gl,    20).
flag(hm_00, trip_cmd,    false).
flag(hm_00, drain_alarm, false).
flag(hm_00, frozen_vars, []).
label(hm_00, [fn_normal]).
expected_actions(hm_00, []).
provenance(hm_00, handmade(design_point)).

% hm_empty: no observations at all (must never be concluded normal).
case(hm_empty, full_load, [incomplete]).
label(hm_empty, [fn_normal]).
provenance(hm_empty, handmade(all_missing)).

% hm_01: part load, normal; bearing temperature borderline (watch item)
case(hm_01, part_load, [normal]).
obs(hm_01, p_in, 60).
obs(hm_01, t_in, 480).
obs(hm_01, p_1, 25.2).
obs(hm_01, p_ex, 8).
obs(hm_01, t_ex, 41.5).
obs(hm_01, m_s, 14.4).
obs(hm_01, n_r, 3002).
obs(hm_01, p_o, 1.5).
obs(hm_01, t_l_in, 45).
obs(hm_01, t_l_out, 60).
obs(hm_01, dp_v, 24.5).
obs(hm_01, x_v, 22.878).
obs(hm_01, e_g, 0).
obs(hm_01, sigma_n, 1).
obs(hm_01, v_rms, 1.8).
obs(hm_01, v_rms_2, 1.8).
obs(hm_01, a_rms, 4).
obs(hm_01, f_v, 1).
obs(hm_01, eta_t, 0.84).
obs(hm_01, dt_case, 10).
obs(hm_01, z_ax, 0.05).
obs(hm_01, w_oil, 40).
obs(hm_01, p_gl, 20).
obs(hm_01, t_b, 98).
obs(hm_01, p_sh, 14.567).
flag(hm_01, trip_cmd, false).
flag(hm_01, drain_alarm, false).
flag(hm_01, frozen_vars, []).
label(hm_01, [fn_normal]).
expected_actions(hm_01, []).
provenance(hm_01, handmade('part load, normal; bearing temperature borderline (watch item)')).

% hm_02: startup through the critical-speed band before vacuum is established: vibration transient (d2), exhaust pressure expected (d3)
case(hm_02, startup, [normal]).
obs(hm_02, p_in, 60).
obs(hm_02, t_in, 480).
obs(hm_02, p_1, 3.36).
obs(hm_02, m_s, 1.92).
obs(hm_02, n_r, 1850).
obs(hm_02, p_o, 1.5).
obs(hm_02, t_b, 85).
obs(hm_02, t_l_in, 45).
obs(hm_02, t_l_out, 60).
obs(hm_02, dp_v, 53.1).
obs(hm_02, x_v, 2.17).
obs(hm_02, e_g, 0).
obs(hm_02, a_rms, 4).
obs(hm_02, f_v, 1).
obs(hm_02, eta_t, 0.84).
obs(hm_02, dt_case, 10).
obs(hm_02, z_ax, 0.05).
obs(hm_02, w_oil, 40).
obs(hm_02, p_gl, 20).
obs(hm_02, sigma_n, 40).
obs(hm_02, v_rms, 5.6).
obs(hm_02, v_rms_2, 5.5).
obs(hm_02, p_ex, 17).
obs(hm_02, t_ex, 56.5).
obs(hm_02, p_sh, 0.728).
flag(hm_02, trip_cmd, false).
flag(hm_02, drain_alarm, false).
flag(hm_02, frozen_vars, []).
flag(hm_02, vacuum_established, false).
label(hm_02, [fn_normal]).
expected_actions(hm_02, []).
provenance(hm_02, handmade('startup through the critical-speed band before vacuum is established: vibration transient (d2), exhaust pressure expected (d3)')).

% hm_03: part load, loss of condenser vacuum
case(hm_03, part_load, [single]).
obs(hm_03, p_in, 60).
obs(hm_03, t_in, 480).
obs(hm_03, p_1, 25.2).
obs(hm_03, m_s, 14.4).
obs(hm_03, n_r, 2998).
obs(hm_03, p_o, 1.5).
obs(hm_03, t_b, 85).
obs(hm_03, t_l_in, 45).
obs(hm_03, t_l_out, 60).
obs(hm_03, dp_v, 24.5).
obs(hm_03, x_v, 22.878).
obs(hm_03, e_g, 0).
obs(hm_03, sigma_n, 1).
obs(hm_03, v_rms, 1.8).
obs(hm_03, v_rms_2, 1.8).
obs(hm_03, a_rms, 4).
obs(hm_03, f_v, 1).
obs(hm_03, eta_t, 0.84).
obs(hm_03, dt_case, 10).
obs(hm_03, z_ax, 0.05).
obs(hm_03, w_oil, 40).
obs(hm_03, p_gl, 20).
obs(hm_03, p_ex, 20).
obs(hm_03, t_ex, 61).
obs(hm_03, p_sh, 13.246).
flag(hm_03, trip_cmd, false).
flag(hm_03, drain_alarm, false).
flag(hm_03, frozen_vars, []).
label(hm_03, [fc_condenser]).
expected_actions(hm_03, [a_fc_check,a_fc_correct]).
provenance(hm_03, handmade('part load, loss of condenser vacuum')).

% hm_04: overspeed trip test: trip command given but the valve stays 25 % open
case(hm_04, trip_test, [single]).
obs(hm_04, p_in, 60).
obs(hm_04, t_in, 480).
obs(hm_04, p_1, 2.1).
obs(hm_04, p_ex, 8).
obs(hm_04, t_ex, 41.5).
obs(hm_04, m_s, 1.2).
obs(hm_04, n_r, 3280).
obs(hm_04, p_o, 1.5).
obs(hm_04, t_b, 85).
obs(hm_04, t_l_in, 45).
obs(hm_04, t_l_out, 60).
obs(hm_04, dp_v, 54.75).
obs(hm_04, e_g, 0).
obs(hm_04, sigma_n, 1).
obs(hm_04, v_rms, 1.8).
obs(hm_04, v_rms_2, 1.8).
obs(hm_04, a_rms, 4).
obs(hm_04, f_v, 1).
obs(hm_04, eta_t, 0.84).
obs(hm_04, dt_case, 10).
obs(hm_04, z_ax, 0.05).
obs(hm_04, w_oil, 40).
obs(hm_04, p_gl, 20).
obs(hm_04, x_v, 25).
obs(hm_04, p_sh, 0.728).
flag(hm_04, drain_alarm, false).
flag(hm_04, frozen_vars, []).
flag(hm_04, trip_cmd, true).
label(hm_04, [fo_overspeed]).
expected_actions(hm_04, [a_fo_test,a_fo_trip]).
provenance(hm_04, handmade('overspeed trip test: trip command given but the valve stays 25 % open')).

% hm_05: bearing versus lubrication: hot bearing with low oil pressure
case(hm_05, full_load, [single]).
obs(hm_05, p_in, 60).
obs(hm_05, t_in, 480).
obs(hm_05, p_1, 42).
obs(hm_05, p_ex, 8).
obs(hm_05, t_ex, 41.5).
obs(hm_05, m_s, 24).
obs(hm_05, n_r, 3000).
obs(hm_05, t_l_in, 45).
obs(hm_05, t_l_out, 60).
obs(hm_05, dp_v, 2.5).
obs(hm_05, x_v, 80).
obs(hm_05, e_g, 0).
obs(hm_05, sigma_n, 1).
obs(hm_05, v_rms, 1.8).
obs(hm_05, v_rms_2, 1.8).
obs(hm_05, a_rms, 4).
obs(hm_05, f_v, 1).
obs(hm_05, eta_t, 0.84).
obs(hm_05, dt_case, 10).
obs(hm_05, z_ax, 0.05).
obs(hm_05, w_oil, 40).
obs(hm_05, p_gl, 20).
obs(hm_05, t_b, 112).
obs(hm_05, p_o, 0.85).
obs(hm_05, p_sh, 24.279).
flag(hm_05, trip_cmd, false).
flag(hm_05, drain_alarm, false).
flag(hm_05, frozen_vars, []).
label(hm_05, [fl_lubrication]).
expected_actions(hm_05, [a_fl_check,a_fl_correct]).
provenance(hm_05, handmade('bearing versus lubrication: hot bearing with low oil pressure')).

% hm_06: water induction: casing top-bottom difference and drain alarm, inlet temperature low
case(hm_06, full_load, [single]).
obs(hm_06, p_in, 60).
obs(hm_06, p_1, 42).
obs(hm_06, p_ex, 8).
obs(hm_06, t_ex, 41.5).
obs(hm_06, m_s, 24).
obs(hm_06, n_r, 3000).
obs(hm_06, p_o, 1.5).
obs(hm_06, t_b, 85).
obs(hm_06, t_l_in, 45).
obs(hm_06, t_l_out, 60).
obs(hm_06, dp_v, 2.5).
obs(hm_06, x_v, 80).
obs(hm_06, e_g, 0).
obs(hm_06, sigma_n, 1).
obs(hm_06, v_rms, 1.8).
obs(hm_06, v_rms_2, 1.8).
obs(hm_06, a_rms, 4).
obs(hm_06, f_v, 1).
obs(hm_06, eta_t, 0.84).
obs(hm_06, z_ax, 0.05).
obs(hm_06, w_oil, 40).
obs(hm_06, p_gl, 20).
obs(hm_06, dt_case, 38).
obs(hm_06, t_in, 455).
obs(hm_06, p_sh, 23.598).
flag(hm_06, trip_cmd, false).
flag(hm_06, frozen_vars, []).
flag(hm_06, drain_alarm, true).
label(hm_06, [fd_water_induction]).
expected_actions(hm_06, [a_fd_drains,a_fd_hold]).
provenance(hm_06, handmade('water induction: casing top-bottom difference and drain alarm, inlet temperature low')).

% hm_07: two simultaneous faults: low oil pressure and loss of vacuum
case(hm_07, full_load, [multi]).
obs(hm_07, p_in, 60).
obs(hm_07, t_in, 480).
obs(hm_07, p_1, 42).
obs(hm_07, m_s, 24).
obs(hm_07, n_r, 3000).
obs(hm_07, t_b, 85).
obs(hm_07, t_l_in, 45).
obs(hm_07, t_l_out, 60).
obs(hm_07, dp_v, 2.5).
obs(hm_07, x_v, 80).
obs(hm_07, e_g, 0).
obs(hm_07, sigma_n, 1).
obs(hm_07, v_rms, 1.8).
obs(hm_07, v_rms_2, 1.8).
obs(hm_07, a_rms, 4).
obs(hm_07, f_v, 1).
obs(hm_07, eta_t, 0.84).
obs(hm_07, dt_case, 10).
obs(hm_07, z_ax, 0.05).
obs(hm_07, w_oil, 40).
obs(hm_07, p_gl, 20).
obs(hm_07, p_o, 0.9).
obs(hm_07, p_ex, 18).
obs(hm_07, t_ex, 58.5).
obs(hm_07, p_sh, 22.366).
flag(hm_07, trip_cmd, false).
flag(hm_07, drain_alarm, false).
flag(hm_07, frozen_vars, []).
label(hm_07, [fc_condenser,fl_lubrication]).
expected_actions(hm_07, [a_fc_check,a_fc_correct,a_fl_check,a_fl_correct]).
provenance(hm_07, handmade('two simultaneous faults: low oil pressure and loss of vacuum')).

% hm_08: incomplete: six core variables missing, nothing abnormal observed
case(hm_08, full_load, [incomplete]).
obs(hm_08, p_in, 60).
obs(hm_08, t_in, 480).
obs(hm_08, p_1, 42).
obs(hm_08, p_ex, 8).
obs(hm_08, t_ex, 41.5).
obs(hm_08, m_s, 24).
obs(hm_08, n_r, 3000).
obs(hm_08, p_o, 1.5).
obs(hm_08, t_b, 85).
obs(hm_08, t_l_in, 45).
obs(hm_08, t_l_out, 60).
obs(hm_08, dp_v, 2.5).
obs(hm_08, x_v, 80).
obs(hm_08, e_g, 0).
obs(hm_08, sigma_n, 1).
obs(hm_08, v_rms, 1.8).
obs(hm_08, v_rms_2, 1.8).
obs(hm_08, eta_t, 0.84).
obs(hm_08, p_sh, 24.279).
flag(hm_08, trip_cmd, false).
flag(hm_08, drain_alarm, false).
flag(hm_08, frozen_vars, []).
label(hm_08, [fn_normal]).
expected_actions(hm_08, []).
provenance(hm_08, handmade('incomplete: six core variables missing, nothing abnormal observed')).

% hm_09: conflicting sensors: the redundant vibration probe disagrees
case(hm_09, full_load, [conflicting, instrument]).
obs(hm_09, p_in, 60).
obs(hm_09, t_in, 480).
obs(hm_09, p_1, 42).
obs(hm_09, p_ex, 8).
obs(hm_09, t_ex, 41.5).
obs(hm_09, m_s, 24).
obs(hm_09, n_r, 3000).
obs(hm_09, p_o, 1.5).
obs(hm_09, t_b, 85).
obs(hm_09, t_l_in, 45).
obs(hm_09, t_l_out, 60).
obs(hm_09, dp_v, 2.5).
obs(hm_09, x_v, 80).
obs(hm_09, e_g, 0).
obs(hm_09, sigma_n, 1).
obs(hm_09, v_rms, 1.8).
obs(hm_09, a_rms, 4).
obs(hm_09, f_v, 1).
obs(hm_09, eta_t, 0.84).
obs(hm_09, dt_case, 10).
obs(hm_09, z_ax, 0.05).
obs(hm_09, w_oil, 40).
obs(hm_09, p_gl, 20).
obs(hm_09, v_rms_2, 4.2).
obs(hm_09, p_sh, 24.279).
flag(hm_09, trip_cmd, false).
flag(hm_09, drain_alarm, false).
flag(hm_09, frozen_vars, []).
label(hm_09, [fi_instrument]).
expected_actions(hm_09, [a_fi_replace,a_fi_validate]).
provenance(hm_09, handmade('conflicting sensors: the redundant vibration probe disagrees')).

% hm_10: ambiguous: hot bearing with the lube-oil measurements missing
case(hm_10, full_load, [ambiguous]).
obs(hm_10, p_in, 60).
obs(hm_10, t_in, 480).
obs(hm_10, p_1, 42).
obs(hm_10, p_ex, 8).
obs(hm_10, t_ex, 41.5).
obs(hm_10, m_s, 24).
obs(hm_10, n_r, 3000).
obs(hm_10, dp_v, 2.5).
obs(hm_10, x_v, 80).
obs(hm_10, e_g, 0).
obs(hm_10, sigma_n, 1).
obs(hm_10, v_rms, 1.8).
obs(hm_10, v_rms_2, 1.8).
obs(hm_10, a_rms, 4).
obs(hm_10, f_v, 1).
obs(hm_10, eta_t, 0.84).
obs(hm_10, dt_case, 10).
obs(hm_10, z_ax, 0.05).
obs(hm_10, w_oil, 40).
obs(hm_10, p_gl, 20).
obs(hm_10, t_b, 110).
obs(hm_10, p_sh, 24.279).
flag(hm_10, trip_cmd, false).
flag(hm_10, drain_alarm, false).
flag(hm_10, frozen_vars, []).
label(hm_10, [fb_bearing]).
expected_actions(hm_10, [a_fb_confirm,a_fb_replace]).
provenance(hm_10, handmade('ambiguous: hot bearing with the lube-oil measurements missing')).

% ---------------------------------------------------------------------------
% Demonstration cases added 2026-12-14 (data/handmade_builder.pl): one per fault
% class that had no worked example. Not part of the development or locked
% evaluation sets; not experimental evidence. Synthetic values, not plant data.

% hm_11: valve does not follow its command: opening 90 % where 80 % gives the measured flow
case(hm_11, full_load, [single]).
obs(hm_11, p_in, 60).
obs(hm_11, t_in, 480).
obs(hm_11, p_1, 42).
obs(hm_11, p_ex, 8).
obs(hm_11, t_ex, 41.5).
obs(hm_11, m_s, 24).
obs(hm_11, n_r, 3000).
obs(hm_11, p_o, 1.5).
obs(hm_11, t_b, 85).
obs(hm_11, t_l_in, 45).
obs(hm_11, t_l_out, 60).
obs(hm_11, dp_v, 2.5).
obs(hm_11, e_g, 0).
obs(hm_11, sigma_n, 1).
obs(hm_11, v_rms, 1.8).
obs(hm_11, v_rms_2, 1.8).
obs(hm_11, a_rms, 4).
obs(hm_11, f_v, 1).
obs(hm_11, eta_t, 0.84).
obs(hm_11, dt_case, 10).
obs(hm_11, z_ax, 0.05).
obs(hm_11, w_oil, 40).
obs(hm_11, p_gl, 20).
obs(hm_11, x_v, 90).
obs(hm_11, p_sh, 24.279).
flag(hm_11, trip_cmd, false).
flag(hm_11, drain_alarm, false).
flag(hm_11, frozen_vars, []).
label(hm_11, [fv_valve]).
expected_actions(hm_11, [a_fv_repair,a_fv_stroke_test]).
provenance(hm_11, handmade('valve does not follow its command: opening 90 % where 80 % gives the measured flow')).

% hm_12: gland steam leaking into the bearing housing: water in oil 150 ppm
case(hm_12, part_load, [single]).
obs(hm_12, p_in, 60).
obs(hm_12, t_in, 480).
obs(hm_12, p_1, 25.2).
obs(hm_12, p_ex, 8).
obs(hm_12, t_ex, 41.5).
obs(hm_12, m_s, 14.4).
obs(hm_12, n_r, 3000).
obs(hm_12, p_o, 1.5).
obs(hm_12, t_b, 85).
obs(hm_12, t_l_in, 45).
obs(hm_12, t_l_out, 60).
obs(hm_12, dp_v, 24.5).
obs(hm_12, x_v, 22.878).
obs(hm_12, e_g, 0).
obs(hm_12, sigma_n, 1).
obs(hm_12, v_rms, 1.8).
obs(hm_12, v_rms_2, 1.8).
obs(hm_12, a_rms, 4).
obs(hm_12, f_v, 1).
obs(hm_12, eta_t, 0.84).
obs(hm_12, dt_case, 10).
obs(hm_12, z_ax, 0.05).
obs(hm_12, p_gl, 20).
obs(hm_12, w_oil, 150).
obs(hm_12, p_sh, 14.567).
flag(hm_12, trip_cmd, false).
flag(hm_12, drain_alarm, false).
flag(hm_12, frozen_vars, []).
label(hm_12, [fs_seal]).
expected_actions(hm_12, [a_fs_check,a_fs_correct]).
provenance(hm_12, handmade('gland steam leaking into the bearing housing: water in oil 150 ppm')).

% hm_13: governor hunting: speed standard deviation 9 rpm
case(hm_13, full_load, [single]).
obs(hm_13, p_in, 60).
obs(hm_13, t_in, 480).
obs(hm_13, p_1, 42).
obs(hm_13, p_ex, 8).
obs(hm_13, t_ex, 41.5).
obs(hm_13, m_s, 24).
obs(hm_13, n_r, 3000).
obs(hm_13, p_o, 1.5).
obs(hm_13, t_b, 85).
obs(hm_13, t_l_in, 45).
obs(hm_13, t_l_out, 60).
obs(hm_13, dp_v, 2.5).
obs(hm_13, x_v, 80).
obs(hm_13, e_g, 0).
obs(hm_13, v_rms, 1.8).
obs(hm_13, v_rms_2, 1.8).
obs(hm_13, a_rms, 4).
obs(hm_13, f_v, 1).
obs(hm_13, eta_t, 0.84).
obs(hm_13, dt_case, 10).
obs(hm_13, z_ax, 0.05).
obs(hm_13, w_oil, 40).
obs(hm_13, p_gl, 20).
obs(hm_13, sigma_n, 9).
obs(hm_13, p_sh, 24.279).
flag(hm_13, trip_cmd, false).
flag(hm_13, drain_alarm, false).
flag(hm_13, frozen_vars, []).
label(hm_13, [fg_governor]).
expected_actions(hm_13, [a_fg_check,a_fg_retune]).
provenance(hm_13, handmade('governor hunting: speed standard deviation 9 rpm')).

% hm_14: rotor unbalance: 1X vibration 6.2 mm/s on both probes
case(hm_14, full_load, [single]).
obs(hm_14, p_in, 60).
obs(hm_14, t_in, 480).
obs(hm_14, p_1, 42).
obs(hm_14, p_ex, 8).
obs(hm_14, t_ex, 41.5).
obs(hm_14, m_s, 24).
obs(hm_14, n_r, 3000).
obs(hm_14, p_o, 1.5).
obs(hm_14, t_b, 85).
obs(hm_14, t_l_in, 45).
obs(hm_14, t_l_out, 60).
obs(hm_14, dp_v, 2.5).
obs(hm_14, x_v, 80).
obs(hm_14, e_g, 0).
obs(hm_14, sigma_n, 1).
obs(hm_14, a_rms, 4).
obs(hm_14, eta_t, 0.84).
obs(hm_14, dt_case, 10).
obs(hm_14, z_ax, 0.05).
obs(hm_14, w_oil, 40).
obs(hm_14, p_gl, 20).
obs(hm_14, v_rms, 6.2).
obs(hm_14, v_rms_2, 6.1).
obs(hm_14, f_v, 1).
obs(hm_14, p_sh, 24.279).
flag(hm_14, trip_cmd, false).
flag(hm_14, drain_alarm, false).
flag(hm_14, frozen_vars, []).
label(hm_14, [fr_rotor]).
expected_actions(hm_14, [a_fr_analyse,a_fr_correct]).
provenance(hm_14, handmade('rotor unbalance: 1X vibration 6.2 mm/s on both probes')).

% hm_15: deposits: efficiency 0.81 and first-stage pressure 7 % above the clean value
case(hm_15, full_load, [single]).
obs(hm_15, p_in, 60).
obs(hm_15, t_in, 480).
obs(hm_15, p_ex, 8).
obs(hm_15, t_ex, 41.5).
obs(hm_15, m_s, 24).
obs(hm_15, n_r, 3000).
obs(hm_15, p_o, 1.5).
obs(hm_15, t_b, 85).
obs(hm_15, t_l_in, 45).
obs(hm_15, t_l_out, 60).
obs(hm_15, dp_v, 2.5).
obs(hm_15, x_v, 80).
obs(hm_15, e_g, 0).
obs(hm_15, sigma_n, 1).
obs(hm_15, v_rms, 1.8).
obs(hm_15, v_rms_2, 1.8).
obs(hm_15, a_rms, 4).
obs(hm_15, f_v, 1).
obs(hm_15, dt_case, 10).
obs(hm_15, z_ax, 0.05).
obs(hm_15, w_oil, 40).
obs(hm_15, p_gl, 20).
obs(hm_15, eta_t, 0.81).
obs(hm_15, p_1, 44.94).
obs(hm_15, p_sh, 23.412).
flag(hm_15, trip_cmd, false).
flag(hm_15, drain_alarm, false).
flag(hm_15, frozen_vars, []).
label(hm_15, [fe_fouling]).
expected_actions(hm_15, [a_fe_clean,a_fe_test]).
provenance(hm_15, handmade('deposits: efficiency 0.81 and first-stage pressure 7 % above the clean value')).

% hm_16: low inlet pressure from the boiler: 53 bar(a)
case(hm_16, part_load, [single]).
obs(hm_16, t_in, 480).
obs(hm_16, p_1, 25.2).
obs(hm_16, p_ex, 8).
obs(hm_16, t_ex, 41.5).
obs(hm_16, m_s, 14.4).
obs(hm_16, n_r, 3000).
obs(hm_16, p_o, 1.5).
obs(hm_16, t_b, 85).
obs(hm_16, t_l_in, 45).
obs(hm_16, t_l_out, 60).
obs(hm_16, dp_v, 24.5).
obs(hm_16, x_v, 22.878).
obs(hm_16, e_g, 0).
obs(hm_16, sigma_n, 1).
obs(hm_16, v_rms, 1.8).
obs(hm_16, v_rms_2, 1.8).
obs(hm_16, a_rms, 4).
obs(hm_16, f_v, 1).
obs(hm_16, eta_t, 0.84).
obs(hm_16, dt_case, 10).
obs(hm_16, z_ax, 0.05).
obs(hm_16, w_oil, 40).
obs(hm_16, p_gl, 20).
obs(hm_16, p_in, 53).
obs(hm_16, p_sh, 14.421).
flag(hm_16, trip_cmd, false).
flag(hm_16, drain_alarm, false).
flag(hm_16, frozen_vars, []).
label(hm_16, [ft_steam_condition]).
expected_actions(hm_16, [a_ft_boiler,a_ft_restrict]).
provenance(hm_16, handmade('low inlet pressure from the boiler: 53 bar(a)')).
