:- module(thresholds,
          [ limit/8,
            classify/4,
            classify/5,
            band/7,
            regime_selected/2,
            status_rank/2,
            physical_range/3,
            core_variable/1,
            ref/2,
            valve_cv/2,
            regime_lambda/4,
            order_window/3,
            critical_speed_band/2
          ]).

/** <module> Thresholds, bands, reference values and tables

Every number here comes from ENGINEERING_DICTIONARY.md section 4. Status
codes: s = standard, l = to be backed by literature, a = engineering
assumption. No assumed value is a plant measurement.
*/

:- use_module(ontology).
:- use_module(library(lists)).
:- use_module(library(aggregate)).

%! limit(?Key, ?RegimeSel, ?Dir, ?Normal, ?Warn, ?Severe, ?Status, ?Source) is nondet.
%  One row of the band table (dictionary 4.0 and 4.1).
%  Key       indicator or variable name the row applies to
%  RegimeSel all | only(Regimes) | except(Regimes)
%  Dir       high | low | abs_high
%  Normal    normal-range edge; Warn, Severe the alarm limits
%  Example: limit(t_b, all, high, 95, 105, 115, a, _).
limit(v_rms,              all,                 high,     2.3,   4.5,   7.1,  s, iso_20816_3).
limit(n_r,                except([trip_test]), high,     3015,  3150,  3300, s, api_612).
limit(n_r,                only([trip_test]),   high,     3333,  3333,  3333, a, trip_setpoint).
limit(p_in,               all,                 high,     63,    65,    66,   a, assumption).
limit(p_in,               all,                 low,      57,    55,    50,   a, assumption).
limit(t_in,               all,                 high,     490,   495,   505,  a, assumption).
limit(t_in,               all,                 low,      470,   465,   450,  a, assumption).
limit(p_gl,               all,                 high,     30,    40,    60,   a, assumption).
limit(p_gl,               all,                 low,      10,    5,     2,    a, assumption).
limit(t_b,                all,                 high,     95,    105,   115,  a, assumption).
limit(p_o,                all,                 low,      1.3,   1.0,   0.7,  a, assumption).
limit(t_l_in,             all,                 high,     50,    52,    60,   a, assumption).
limit(oil_temp_rise,      all,                 high,     20,    25,    30,   a, assumption).
limit(p_ex,               all,                 high,     10,    15,    25,   a, assumption).
limit(t_ex,               all,                 high,     46,    55,    70,   a, assumption).
limit(superheat,          all,                 low,      180,   150,   100,  a, assumption).
limit(dt_case,            all,                 high,     25,    30,    45,   a, assumption).
limit(valve_flow_residual,all,                 abs_high, 0.05,  0.10,  0.20, a, assumption).
limit(speed_error,        all,                 abs_high, 0.005, 0.01,  0.02, a, assumption).
limit(sigma_n,            all,                 high,     3,     5,     15,   a, assumption).
limit(efficiency_drop,    all,                 high,     0.01,  0.02,  0.04, a, assumption).
limit(stage_pressure_residual, all,            high,     0.02,  0.05,  0.10, a, assumption).
limit(stage_pressure_residual, all,            low,     -0.02, -0.05, -0.10, a, assumption).
limit(power_residual,     all,                 abs_high, 0.04,  0.08,  0.15, a, assumption).
limit(vib_disagreement,   all,                 high,     0.15,  0.30,  0.50, a, assumption).
limit(w_oil,              all,                 high,     100,   100,   200,  a, assumption).
limit(z_ax,               all,                 abs_high, 0.25,  0.25,  0.40, a, assumption).
limit(a_rms,              all,                 high,     10,    10,    20,   a, assumption).

%! classify(+Key, +Regime, +X, -Status) is semidet.
%  Band status of value X: absent, borderline, present(warn) or present(severe).
%  A limit value belongs to the less severe band. With two rows (high and low)
%  the worse status wins. Fails if no row applies to Key in Regime.
%  Example: classify(t_b, full_load, 105, S) gives S = borderline.
classify(Key, Regime, X, Status) :-
    classify(Key, Regime, X, 1.0, Status).

%! classify(+Key, +Regime, +X, +K, -Status) is semidet.
%  As classify/4 with the alarm limits scaled by K about the normal edge:
%  Warn' = N + K (Warn - N), Severe' = N + K (Severe - N). K > 1 is less sensitive.
%  Used only by the sensitivity study.
classify(Key, Regime, X, K, Status) :-
    band(Key, [high, low, abs_high], Regime, X, K, Status, _).

%! band(+Key, +Dirs, +Regime, +X, +K, -Status, -Threshold) is semidet.
%  As classify/5, restricted to the rows of Key whose direction is in Dirs,
%  and also returning the limit that decided the status:
%  Threshold = threshold(Key, Level, Limit, Source), Level in
%  {normal, normal_edge, warn, severe}. Limits are scaled by K as in classify/5.
%  With two rows the worse status wins; on a tie the first row is reported.
%  Example: band(stage_pressure_residual, [low], full_load, -0.07, 1.0, S, T)
%  gives S = present(warn), T = threshold(stage_pressure_residual, warn, -0.05, assumption).
band(Key, Dirs, Regime, X, K, Status, threshold(Key, Level, Limit, Source)) :-
    findall(row(Rank, St, Level0, Limit0, Source0),
            ( limit(Key, Sel, Dir, N, W, S, _, Source0),
              memberchk(Dir, Dirs),
              regime_selected(Sel, Regime),
              W1 is N + K * (W - N),
              S1 is N + K * (S - N),
              row_status(Dir, N, W1, S1, X, St),
              status_rank(St, Rank),
              band_limit(St, N, W1, S1, Level0, Limit0)
            ),
            Rows),
    Rows \== [],
    aggregate_all(max(R), member(row(R, _, _, _, _), Rows), Max),
    memberchk(row(Max, Status, Level, Limit, Source), Rows).

band_limit(absent,          N, _, _, normal,      N).
band_limit(borderline,      N, _, _, normal_edge, N).
band_limit(present(warn),   _, W, _, warn,        W).
band_limit(present(severe), _, _, S, severe,      S).

%! regime_selected(+Selector, +Regime) is semidet.
%  Regime is covered by a limit row selector: all, only(Rs) or except(Rs).
regime_selected(all, _).
regime_selected(only(Rs), R)   :- memberchk(R, Rs).
regime_selected(except(Rs), R) :- atom(R), \+ memberchk(R, Rs).   % closed list; an unrecognised regime uses the general row

row_status(high, N, W, S, X, St) :-
    (   X > S -> St = present(severe)
    ;   X > W -> St = present(warn)
    ;   X > N -> St = borderline
    ;   St = absent
    ).
row_status(low, N, W, S, X, St) :-
    (   X < S -> St = present(severe)
    ;   X < W -> St = present(warn)
    ;   X < N -> St = borderline
    ;   St = absent
    ).
row_status(abs_high, N, W, S, X, St) :-
    A is abs(X),
    row_status(high, N, W, S, A, St).

%! status_rank(?Status, ?Rank) is semidet.
%  Severity order used to combine statuses. unknown is not ranked here.
status_rank(absent,          0).
status_rank(borderline,      1).
status_rank(present(warn),   2).
status_rank(present(severe), 3).

%! physical_range(?Var, ?Lo, ?Hi) is nondet.
%  Bounds outside which a value cannot be a real process value (dictionary 4.3).
physical_range(p_in,    0,    120).
physical_range(t_in,    0,    600).
physical_range(p_1,     0,    80).
physical_range(p_ex,    1,    110).
physical_range(t_ex,    0,    150).
physical_range(m_s,     0,    40).
physical_range(n_r,     0,    4000).
physical_range(p_sh,   -1,    35).
physical_range(p_o,     0,    5).
physical_range(t_b,     0,    200).
physical_range(t_l_in,  0,    120).
physical_range(t_l_out, 0,    150).
physical_range(dp_v,    0,    70).
physical_range(x_v,     0,    100).
physical_range(e_g,  -100,    100).
physical_range(sigma_n, 0,    500).
physical_range(v_rms,   0,    50).
physical_range(v_rms_2, 0,    50).
physical_range(a_rms,   0,    500).
physical_range(f_v,     0,    20).
physical_range(eta_t,   0.30, 0.95).
physical_range(dt_case,-20,   150).
physical_range(z_ax,   -3,    3).
physical_range(w_oil,   0,    20000).
physical_range(p_gl,  -50,    200).

%! core_variable(?Var) is nondet.
%  The 23 variables counted in observation coverage kappa (eq. 55, dictionary 4.7).
core_variable(V) :-
    member(V, [p_in, t_in, p_1, p_ex, t_ex, m_s, n_r, p_sh, p_o, t_b,
               t_l_in, t_l_out, dp_v, x_v, sigma_n, v_rms, a_rms, f_v,
               eta_t, dt_case, z_ax, w_oil, p_gl]).

%! ref(?Name, ?Value) is nondet.
%  Fixed reference values (dictionary 1, 4.2, 4.4, 4.5).
ref(n_ref,              3000).      % rpm
ref(n_trip,             3300).      % rpm, 1.10 N_ref
ref(t_b_ref,            85).        % degC
ref(p_o_ref,            1.5).       % bar(g)
ref(t_l_in_ref,         45).        % degC
ref(dt_l_ref,           15).        % K
ref(v_ref,              2.3).       % mm/s, ISO 20816-3 zone A/B
ref(eta_clean,          0.84).
ref(eta_m,              0.97).
ref(m_s_rated,          24).        % kg/s
ref(p1_per_flow_clean,  1.75).      % bar s/kg
ref(p_sh_rated,         24.28).     % MW
ref(dp_v_design,        2.5).       % bar
ref(dp_v_min,           1.5).       % bar
ref(dp_v_slope,         55).        % bar per unit of (1 - lambda)
ref(x_v_trip_closed,    2.0).       % %
ref(coverage_min,       0.80).
ref(epsilon,            1.0e-9).

%! valve_cv(?Phi, ?CvRel) is nondet.
%  Normalised valve characteristic for eq. 13 (dictionary 4.6).
valve_cv(0.0, 0.00).
valve_cv(0.2, 0.16).
valve_cv(0.4, 0.38).
valve_cv(0.6, 0.66).
valve_cv(0.8, 1.00).
valve_cv(1.0, 1.45).

%! regime_lambda(?Regime, ?Lo, ?Hi, ?Nominal) is nondet.
%  Load-fraction range per regime, used by the generator (dictionary 4.5).
regime_lambda(full_load, 0.80, 1.05, 1.00).
regime_lambda(part_load, 0.40, 0.80, 0.60).
regime_lambda(startup,   0.03, 0.15, 0.08).
regime_lambda(shutdown,  0.03, 0.15, 0.08).
regime_lambda(trip_test, 0.03, 0.08, 0.05).

%! order_window(?Name, ?Lo, ?Hi) is nondet.
%  Vibration-order windows (dictionary 4.9).
order_window(one_x,    0.90, 1.10).
order_window(two_x,    1.90, 2.10).
order_window(subsync,  0.42, 0.48).

%! critical_speed_band(?Lo, ?Hi) is det.
%  First lateral critical-speed band used by default d2 (dictionary 4.10).
critical_speed_band(1700, 2100).
