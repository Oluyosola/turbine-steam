:- module(ontology,
          [ fault_class/3,
            fault/1,
            component/1,
            part_of/2,
            regime/1,
            variable/5,
            measures/2,
            steady_regime/1
          ]).

/** <module> Ontology: components, regimes, variables and fault classes

Universal knowledge only. Nothing here depends on a particular case.
Source: ENGINEERING_DICTIONARY.md sections 1-3.
*/

%! fault_class(?Fault, ?Name, ?Component) is nondet.
%  The 13 fault classes (dictionary section 2) and the component each one belongs to.
%  Example: fault_class(fl_lubrication, N, C) gives C = lube_system.
fault_class(fv_valve,           'Valve / governing-valve fault',          control_valve).
fault_class(fb_bearing,         'Bearing fault',                          journal_bearing).
fault_class(fl_lubrication,     'Lubrication fault',                      lube_system).
fault_class(fs_seal,            'Seal / gland fault',                     gland_seal).
fault_class(fg_governor,        'Governor / control fault',               governor).
fault_class(fr_rotor,           'Rotor / shaft fault',                    rotor).
fault_class(fc_condenser,       'Condenser / exhaust-side abnormality',   condenser).
fault_class(fe_fouling,         'Erosion / deposition / fouling',         steam_path).
fault_class(ft_steam_condition, 'Thermal / steam-condition abnormality',  steam_supply).
fault_class(fd_water_induction, 'Drainage / water-induction abnormality', casing_drains).
fault_class(fi_instrument,      'Instrumentation fault',                  instrumentation).
fault_class(fo_overspeed,       'Overspeed / trip-protection abnormality', overspeed_protection).
fault_class(fn_normal,          'Normal operation',                       none).

%! fault(?Fault) is nondet.
%  Fault is one of the 12 abnormal classes (F_N excluded).
fault(F) :-
    fault_class(F, _, C),
    C \== none.

%! component(?C) is nondet.
component(turbine_train).
component(C) :- part_of(C, _).

%! part_of(?Sub, ?Whole) is nondet.
part_of(steam_supply,         turbine_train).
part_of(control_valve,        turbine_train).
part_of(governor,             turbine_train).
part_of(steam_path,           turbine_train).
part_of(rotor,                turbine_train).
part_of(journal_bearing,      turbine_train).
part_of(thrust_bearing,       turbine_train).
part_of(lube_system,          turbine_train).
part_of(gland_seal,           turbine_train).
part_of(casing_drains,        turbine_train).
part_of(condenser,            turbine_train).
part_of(overspeed_protection, turbine_train).
part_of(instrumentation,      turbine_train).

%! regime(?R) is nondet.
%  Operating regimes (dictionary section 1). A case always states its regime.
regime(startup).
regime(part_load).
regime(full_load).
regime(shutdown).
regime(trip_test).

%! steady_regime(?R) is nondet.
%  Synchronised, steady regimes where the speed, valve, efficiency and
%  power-residual indicators are meaningful (dictionary section 4.8).
steady_regime(part_load).
steady_regime(full_load).

%! variable(?Var, ?Symbol, ?Name, ?Unit, ?Kind) is nondet.
%  Kind: m = measured, c = calculated upstream and supplied as an observation.
variable(p_in,    'P_in',     'Inlet (throttle) steam pressure',          'bar(a)', m).
variable(t_in,    'T_in',     'Inlet steam temperature',                  'degC',   m).
variable(p_1,     'P_1',      'First-stage (wheel-chamber) pressure',     'bar(a)', m).
variable(p_ex,    'P_ex',     'Exhaust (condenser) pressure',             'kPa(a)', m).
variable(t_ex,    'T_ex',     'Exhaust temperature',                      'degC',   m).
variable(m_s,     'm_s',      'Steam mass flow',                          'kg/s',   m).
variable(n_r,     'N_r',      'Rotational speed',                         'rpm',    m).
variable(p_sh,    'P_sh',     'Measured shaft power',                     'MW',     m).
variable(p_o,     'P_o',      'Lube-oil header pressure',                 'bar(g)', m).
variable(t_b,     'T_b',      'Bearing metal temperature (hottest pad)',  'degC',   m).
variable(t_l_in,  'T_l,in',   'Oil supply temperature',                   'degC',   m).
variable(t_l_out, 'T_l,out',  'Oil drain temperature',                    'degC',   m).
variable(dp_v,    'dP_v',     'Control-valve pressure drop',              'bar',    m).
variable(x_v,     'x_v',      'Valve command / opening',                  '%',      m).
variable(e_g,     'e_g',      'Governor speed-error signal',              '%',      m).
variable(sigma_n, 'sigma_N',  'Standard deviation of speed over a window','rpm',    c).
variable(v_rms,   'V_rms',    'Bearing-housing vibration velocity (RMS)', 'mm/s',   m).
variable(v_rms_2, 'V_rms,2',  'Redundant vibration probe',                'mm/s',   m).
variable(a_rms,   'a_rms',    'High-frequency acceleration (RMS)',        'm/s^2',  m).
variable(f_v,     'f_v',      'Dominant vibration order',                 'order',  c).
variable(eta_t,   'eta_t',    'Isentropic efficiency',                    '-',      c).
variable(dt_case, 'dT_case',  'Top-bottom casing temperature difference', 'K',      m).
variable(z_ax,    'z_ax',     'Rotor axial (thrust) position',            'mm',     m).
variable(w_oil,   'w_oil',    'Water content of lube oil',                'ppm',    m).
variable(p_gl,    'P_gl',     'Gland-steam header pressure',              'kPa(g)', m).

%! measures(?Sensor, ?Var) is nondet.
%  Each measured variable has one sensor; v_rms has a redundant second probe.
measures(sensor(V), V) :-
    variable(V, _, _, _, _).
