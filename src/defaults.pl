:- module(defaults,
          [ default_rule/2,
            normally/2,
            default_exception/3,
            governs/3,
            apply_exceptions/6,
            suspect_sensor/3,
            suspect_sensor/4,
            suspects/4,
            defaults_on/1
          ]).

/** <module> Defaults and their exceptions (SPEC 3.5, dictionary 4.10)

A default holds normally(Id, Case) unless default_exception(Id, Case, Reason) is
positively established. A missing observation or flag never establishes an
exception, and an unrecognised regime matches no exception.

Safety rule: an exception may lower present(warn) to transient (d2) or
expected (d3). It never changes present(severe). apply_exceptions/6 is the
only place where a status is lowered; test_defaults.pl checks the rule.

d5 (sensor trust) does not lower levels. Its exception, suspect_sensor/4,
is read by the symptom layer, which turns a symptom whose input is suspect
into unknown, except that a present(severe) reading is kept and noted
(symptoms.pl, discount/7).
*/

:- use_module(case_db).
:- use_module(ontology).
:- use_module(thresholds).
:- use_module(indicators).
:- use_module(library(lists)).
:- use_module(library(option)).

%! default_rule(?Id, ?Text) is nondet.
%  The defaults of SPEC 3.5 (d4 was replaced by the trip-test threshold rows).
default_rule(d1, 'Low steam flow or shaft power relative to the full-load reference is abnormal').
default_rule(d2, 'Vibration above the alarm limit indicates a mechanical symptom').
default_rule(d3, 'High exhaust pressure indicates a condenser fault').
default_rule(d5, 'A sensor reading is trusted').

%! defaults_on(+Opts) is semidet.
%  True unless Opts contains defaults(off).
defaults_on(Opts) :-
    option(defaults(on), Opts, on).

%! normally(?Id, +Case) is nondet.
%  Default Id holds for Case: no exception to it is positively established.
%  Example: normally(d3, hm_00) is true (full load, so d3 has no exception).
normally(Id, C) :-
    default_rule(Id, _),
    \+ default_exception(Id, C, _).            % default_exception/3 is decided by recorded facts only

%! default_exception(?Id, +Case, -Reason) is nondet.
%  Positive evidence that default Id does not hold for Case.
%  d1: the regime calls for the load-scaled references of eq. 44. Every
%      reference in indicators.pl is already a function of lambda, so d1 only
%      changes what the trace reports.
%  d2: startup or shutdown with N_r observed, trusted and inside the
%      critical-speed band (dictionary 4.10).
%  d3: startup with flag(C, vacuum_established, false).
%  d5: a suspect sensor (see suspect_sensor/3).
%  Example: a startup case with obs(C, n_r, 1800) gives
%  default_exception(d2, C, critical_speed_band(1800)).
default_exception(d1, C, scaled_reference(R)) :-
    regime_of(C, R),
    memberchk(R, [part_load, startup, shutdown]).
default_exception(d2, C, critical_speed_band(N)) :-
    regime_of(C, R),
    memberchk(R, [startup, shutdown]),
    obs(C, n_r, N),
    critical_speed_band(Lo, Hi),
    N >= Lo, N =< Hi,
    \+ suspect_sensor(C, n_r, _).      % suspect_sensor/3 is decided by recorded facts only
default_exception(d3, C, vacuum_not_established) :-
    regime_of(C, startup),
    flag(C, vacuum_established, false).
default_exception(d5, C, suspect(Var, Reason)) :-
    suspect_sensor(C, Var, Reason).

%! governs(?Id, ?Symptom, ?Lowered) is nondet.
%  Default Id can lower present(warn) of Symptom to the status Lowered.
governs(d2, vibration_high_1x_2x, transient).
governs(d2, subsync_whirl,        transient).
governs(d3, exhaust_pressure_high, expected).
governs(d3, exhaust_temp_high,     expected).      % dictionary 8.16

%! apply_exceptions(+Case, +Symptom, +Opts, +Status0, -Status, -Notes) is det.
%  Applies d2 and d3 to a symptom status. Only present(warn) is lowered.
%  Notes lists exception(Id, Reason) for each lowering and severe_kept(Id, Reason)
%  where an exception holds but the status is severe. With defaults(off) the
%  status is unchanged and Notes = [].
%  Example: startup, N_r = 1800, Status0 = present(warn) for
%  vibration_high_1x_2x gives Status = transient.
apply_exceptions(C, S, Opts, St0, St, Notes) :-
    (   defaults_on(Opts)
    ->  findall(Id-Low-Reason,
                ( governs(Id, S, Low), default_exception(Id, C, Reason) ),
                Hits),
        lower(Hits, St0, St, Notes)
    ;   St = St0,
        Notes = []
    ).

lower([], St, St, []).
lower([Id-Low-Reason|_], present(warn), Low, [exception(Id, Reason)]).
lower([Id-_-Reason|_], present(severe), present(severe), [severe_kept(Id, Reason)]).
lower([_|_], St, St, []) :-
    St \= present(_).

%! suspect_sensor(+Case, ?Var, -Reason) is nondet.
%  suspect_sensor/4 with the default options.
suspect_sensor(C, Var, Reason) :-
    suspect_sensor(C, Var, [], Reason).

%! suspect_sensor(+Case, ?Var, +Opts, -Reason) is nondet.
%  The reading of Var cannot be trusted (SPEC 4.4). Reasons:
%  frozen; impossible(X, Lo-Hi) (dictionary 4.3); implausible(oil_drain_colder_than_supply);
%  disagreement(Delta) (eq. 50, at or above the warn level); power_residual(R)
%  (eq. 47, steady regimes only; the shaft-power channel is the one discounted).
%  Opts may carry threshold_scale(K). Independent of defaults(on|off): the
%  check is always made, and the defaults option decides whether it discounts.
%  Example: flag(C, frozen_vars, [t_b]) gives suspect_sensor(C, t_b, frozen).
suspect_sensor(C, Var, _, frozen) :-
    flag(C, frozen_vars, Vars),
    is_list(Vars),
    member(Var, Vars).
suspect_sensor(C, Var, _, impossible(X, Lo-Hi)) :-
    obs(C, Var, X),
    physical_range(Var, Lo, Hi),
    ( X < Lo ; X > Hi ).
suspect_sensor(C, Var, _, implausible(oil_drain_colder_than_supply)) :-
    obs(C, t_l_in, Ti),
    obs(C, t_l_out, To),
    To < Ti - 2,
    member(Var, [t_l_in, t_l_out]).
suspect_sensor(C, Var, Opts, disagreement(D)) :-
    option(threshold_scale(K), Opts, 1.0),
    indicator(C, vib_disagreement, D),
    regime_of(C, R),
    band(vib_disagreement, [high], R, D, K, present(_), _),
    member(Var, [v_rms, v_rms_2]).
suspect_sensor(C, p_sh, Opts, power_residual(Res)) :-
    regime_of(C, R),
    steady_regime(R),
    option(threshold_scale(K), Opts, 1.0),
    indicator(C, power_residual, Res),
    band(power_residual, [abs_high], R, Res, K, present(_), _).

%! suspects(+Case, +Vars, +Opts, -Suspects) is det.
%  The members of Vars whose sensor is suspect, as a sorted list of Var-Reason.
%  Empty when Opts contains defaults(off), since d5 is then not applied.
suspects(C, Vars, Opts, Suspects) :-
    (   defaults_on(Opts)
    ->  findall(V-R, ( member(V, Vars), suspect_sensor(C, V, Opts, R) ), L),
        sort(L, Suspects)
    ;   Suspects = []
    ).
