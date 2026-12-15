/** <module> Web interface for testing the expert system

    swipl web/server.pl                 (listens on $PORT, default 8080)

A thin HTTP layer over the frozen engine. It calls engine:diagnose/3,
explain:print_explanation/1, planner output and the SLD tracer exactly as the
command-line interface does; it adds no diagnostic knowledge and changes no
rule, threshold, weight or result.

Endpoints (JSON):
  GET  /api/health                 liveness check
  GET  /api/schema                 variables, regimes, configurations, scenarios
  GET  /api/cases                  every stored case with regime, tags and label
  GET  /api/case?id=hm_05          the observations and flags of one case
  POST /api/diagnose               {"case":"hm_05","config":"c5"}
                                   or {"custom":{regime, obs, flags},"config":"c5"}
  POST /api/sld                    same input; SLD derivations of fault_rule/4

Custom observations are validated here before they reach the engine: only
known variables, numeric values and stated regimes are accepted (the engine
itself raises an exception on a non-numeric reading, gap G40). A custom case
is asserted under a fresh identifier, diagnosed and retracted.
*/

:- ensure_loaded('../src/main').
:- use_module('../experiments/configs').
:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_parameters)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(time)).

:- dynamic web_dir/1, ui_counter/1.
:- prolog_load_context(directory, D), retractall(web_dir(_)), assertz(web_dir(D)).
ui_counter(0).

:- http_handler(root(.),              serve_index, []).
:- http_handler(root(api/health),     api_health,  []).
:- http_handler(root(api/schema),     api_schema,  []).
:- http_handler(root(api/cases),      api_cases,   []).
:- http_handler(root(api/case),       api_case,    []).
:- http_handler(root(api/diagnose),   api_diagnose, [method(post)]).
:- http_handler(root(api/sld),        api_sld,     [method(post)]).

:- initialization(main, main).

main :-
    (   getenv('PORT', P), atom_number(P, Port) -> true ; Port = 8080 ),
    http_server(http_dispatch, [port(Port), workers(4)]),
    format(user_error, "turbine_es web interface on port ~w~n", [Port]),
    thread_get_message(_).                       % keep the main thread alive

% ------------------------------------------------------------------ pages

serve_index(Req) :-
    web_dir(D),
    directory_file_path(D, 'index.html', F),
    http_reply_file(F, [unsafe(true), cache(false)], Req).

api_health(_) :-
    reply_json_dict(_{status:ok}).

% ------------------------------------------------------------------ schema

api_schema(_) :-
    findall(_{id:V, symbol:S, name:N, unit:U, kind:K, core:Co, lo:Lo, hi:Hi, design:Dv},
            ( variable(V, S, N, U, K),
              ( core_variable(V) -> Co = true ; Co = false ),
              physical_range(V, Lo, Hi),
              ( obs(hm_00, V, Dv0) -> Dv = Dv0 ; Dv = null ) ),
            Vars),
    findall(_{id:F, name:FN, component:FC}, fault_class(F, FN, FC), Faults),
    findall(R, regime(R), Regs),
    findall(_{id:I, description:De}, configs:config(I, De, _), Cfgs),
    findall(_{id:Id, case:C, config:Cf, title:T, expected:E,
              expected_status:ES, expected_diagnoses:ED},
            scenario(Id, C, Cf, T, E, ES, ED),
            Scs),
    reply_json_dict(_{variables:Vars, faults:Faults, regimes:Regs, configs:Cfgs, scenarios:Scs}).

% scenario(Id, Case, Config, Title, ExpectedBehaviour, ExpectedStatus, ExpectedDiagnoses)
% Expected behaviour as checked by tests/test_end_to_end.pl and the report (Tables 5.4, B.2).
scenario(s01, hm_00, c5, 'Design point, full load',
         'No symptom present and coverage sufficient: normal operation, no plan.',
         normal, [[fn_normal]]).
scenario(s02, hm_01, c5, 'Borderline bearing temperature (98 degC)',
         'Normal operation; bearing_temp_high listed as a watch item, not an alarm.',
         normal, [[fn_normal]]).
scenario(s03, hm_02, c5, 'Start-up through the critical speed before vacuum',
         'Defaults d2 and d3: vibration transient, exhaust symptoms expected; normal operation.',
         normal, [[fn_normal]]).
scenario(s04, hm_05, c5, 'Hot bearing with low oil pressure',
         'Bearing rule blocked by its exclusion (oil pressure low); lubrication fault diagnosed.',
         diagnosed, [[fl_lubrication]]).
scenario(s05, hm_07, c1, 'Two simultaneous faults, deduction only (C1)',
         'Each Horn rule proposes one fault: two tied single-fault alternatives, no joint set.',
         diagnosed, [[fc_condenser], [fl_lubrication]]).
scenario(s06, hm_07, c5, 'Two simultaneous faults, full system (C5)',
         'Abduction and consistency form the joint set; singletons rejected as unexplained.',
         diagnosed, [[fc_condenser, fl_lubrication]]).
scenario(s07, hm_08, c5, 'Six core variables missing',
         'Coverage 17/23 = 0.74 < 0.80: insufficient evidence, never normal.',
         insufficient_evidence, []).
scenario(s08, hm_09, c5, 'Redundant vibration probes disagree',
         'Both probes discounted (eq. 50); instrumentation fault diagnosed.',
         diagnosed, [[fi_instrument]]).
scenario(s09, hm_10, c5, 'Hot bearing, lube-oil readings missing',
         'Bearing rule fires with unverified exclusions; lubrication remains second-ranked.',
         diagnosed, [[fb_bearing]]).
scenario(s10, hm_04, c5, 'Overspeed trip test, valve still open',
         'Trip test fails; overspeed fault at priority p1_immediate.',
         diagnosed, [[fo_overspeed]]).
scenario(s11, hm_06, c5, 'Water induction (casing dT, drain alarm)',
         'Water-induction fault; steam-condition rule blocked by its exclusions.',
         diagnosed, [[fd_water_induction]]).
scenario(s12, lk_0200, c5, 'Tied hypotheses (locked case)',
         'Ambiguous: {F_B,F_O} or {F_L,F_O}; overspeed planned now, corrections conditional.',
         diagnosed, [[fb_bearing, fo_overspeed], [fl_lubrication, fo_overspeed]]).
scenario(s13, lk_0176, c5, 'Known multi-fault failure (locked case)',
         'Label {F_G,F_V}; subset-minimality concludes {F_V} only (one of the 13 Test C failures).',
         diagnosed, [[fv_valve]]).

% ------------------------------------------------------------------ cases

api_cases(_) :-
    findall(_{id:C, regime:R, tags:Ts, set:Set, label:L},
            ( case(C, R, Ts), case_set(C, Set),
              ( label(C, L0) -> L = L0 ; L = [] ) ),
            Cs),
    reply_json_dict(_{cases:Cs}).

case_set(C, handmade) :- sub_atom(C, 0, _, _, hm_), !.  % CUT: green - prefixes are disjoint
case_set(C, locked)   :- sub_atom(C, 0, _, _, lk_), !.  % CUT: green
case_set(C, dev)      :- \+ sub_atom(C, 0, _, _, ui_).

api_case(Req) :-
    catch(( http_parameters(Req, [id(S, [string])]),
            known_case(S, C),
            case(C, R, _),
            findall(_{var:V, value:X}, obs(C, V, X), Obs),
            findall(_{flag:F, value:Vj}, ( flag(C, F, V0), json_flag(V0, Vj) ), Fl),
            reply_json_dict(_{id:C, regime:R, obs:Obs, flags:Fl}) ),
          E, reply_error(E)).

json_flag(true, true).
json_flag(false, false).
json_flag(L, L) :- is_list(L).

known_case(S, C) :-
    (   case(C, _, _), \+ sub_atom(C, 0, _, _, ui_), atom_string(C, S)
    ->  true
    ;   throw(ui_error("Unknown case identifier"))
    ).

% ------------------------------------------------------------------ diagnose

api_diagnose(Req) :-
    catch(( read_input(Req, In),
            input_config(In, Cfg, CfgId),
            with_input_case(In, C, run_case_json(C, Cfg, CfgId, Out)),
            reply_json_dict(Out) ),
          E, reply_error(E)).

api_sld(Req) :-
    catch(( read_input(Req, In),
            with_input_case(In, C, sld_text(C, Text)),
            reply_json_dict(_{trace:Text}) ),
          E, reply_error(E)).

read_input(Req, In) :-
    (   memberchk(content_length(Len), Req), Len > 20000
    ->  throw(ui_error("Request too large"))
    ;   catch(http_read_json_dict(Req, In, [value_string_as(string)]), _,
              throw(ui_error("The request body must be JSON")))
    ).

input_config(In, Cfg, Id) :-
    (   get_dict(config, In, S) -> true ; S = "c5" ),
    (   configs:config(Id, _, Cfg), atom_string(Id, S)
    ->  true
    ;   throw(ui_error("Unknown configuration: use c1 to c7"))
    ).

with_input_case(In, C, Goal) :-
    (   get_dict(case, In, S)
    ->  known_case(S, C),
        limited(Goal)
    ;   get_dict(custom, In, Cu)
    ->  parse_custom(Cu, Regime, Obs, Flags),
        next_id(C),
        setup_call_cleanup(assert_custom(C, Regime, Obs, Flags),
                           limited(Goal),
                           retract_custom(C))
    ;   throw(ui_error("Give a stored case or custom observations"))
    ).

limited(Goal) :-
    catch(call_with_time_limit(20, Goal), time_limit_exceeded,
          throw(ui_error("Time limit exceeded"))).

run_case_json(C, Cfg, CfgId, Out) :-
    statistics(cputime, T0),
    diagnose(C, Cfg, R),
    statistics(cputime, T1),
    Ms is (T1 - T0) * 1000,
    R = result(C, St, Ds, Rk, _, Plan),
    with_output_to(string(Ex), print_explanation(R)),
    (   St == diagnosed
    ->  with_output_to(string(Pl), ( current_output(O), print_plan(O, Plan) ))
    ;   Pl = ""
    ),
    maplist(ranked_json, Rk, RkJ),
    (   Ds = [_, _|_] -> Amb = true ; Amb = false ),
    regime_of(C, Reg),
    (   label(C, L)
    ->  strict_match(St, Ds, L, Strict), LJ = L
    ;   LJ = null, Strict = null
    ),
    (   sub_atom(C, 0, _, _, ui_) -> Shown = custom ; Shown = C ),
    Out = _{case:Shown, regime:Reg, config:CfgId, status:St, diagnoses:Ds,
            ranked:RkJ, ambiguous:Amb, explanation:Ex, plan:Pl,
            label:LJ, strict_match:Strict, cpu_ms:Ms}.

ranked_json(S-H, _{score:SJ, set:H}) :-
    ( number(S) -> SJ = S ; SJ = null ).

% Strict exact match (eq. 70): one concluded set equal to the label.
strict_match(St, [D], L, true) :-
    memberchk(St, [diagnosed, normal]),
    sort(D, D1), sort(L, L1), D1 == L1, !.        % CUT: green - first clause decides true
strict_match(_, _, _, false).

sld_text(C, Text) :-
    findall(R-F-S-T, trace_sld:solve_traced(fault_rule(R, F, C, S), 20, T), Ds),
    with_output_to(string(Text),
        (   Ds == []
        ->  format("No deductive rule fires for this case, so there is no SLD derivation of fault_rule/4.~n")
        ;   forall(member(R-F-S-T, Ds),
                   ( format("--- derivation: R = ~w, F = ~w~n    Support = ~w~n", [R, F, S]),
                     print_trace(T), nl ))
        )).

% ------------------------------------------------------------------ custom cases

parse_custom(Cu, Regime, Obs, Flags) :-
    (   is_dict(Cu) -> true ; throw(ui_error("custom must be an object")) ),
    (   get_dict(regime, Cu, RS), regime(Regime), atom_string(Regime, RS)
    ->  true
    ;   throw(ui_error("Regime must be one of startup, part_load, full_load, shutdown, trip_test"))
    ),
    (   get_dict(obs, Cu, OD) -> true ; OD = _{} ),
    (   is_dict(OD) -> true ; throw(ui_error("obs must be an object")) ),
    dict_pairs(OD, _, OPairs),
    foldl(parse_obs, OPairs, [], Obs),
    (   get_dict(flags, Cu, FD) -> true ; FD = _{} ),
    (   is_dict(FD) -> true ; throw(ui_error("flags must be an object")) ),
    dict_pairs(FD, _, FPairs),
    foldl(parse_flag, FPairs, [], Flags).

parse_obs(K-V, Acc, Out) :-
    (   variable(K, _, _, _, _) -> true
    ;   format(string(M), "Unknown variable ~w", [K]), throw(ui_error(M))
    ),
    (   V == null
    ->  Out = Acc                                   % left empty: missing, i.e. unknown
    ;   number(V)
    ->  Out = [K-V|Acc]
    ;   format(string(M), "~w must be a number (leave it empty if not measured)", [K]),
        throw(ui_error(M))
    ).

parse_flag(K-V, Acc, Out) :-
    (   V == null
    ->  Out = Acc
    ;   memberchk(K, [trip_cmd, drain_alarm, vacuum_established])
    ->  (   V == true -> Out = [K-true|Acc]
        ;   V == false -> Out = [K-false|Acc]
        ;   format(string(M), "Flag ~w must be true, false or empty", [K]), throw(ui_error(M))
        )
    ;   K == frozen_vars
    ->  (   is_list(V) -> true ; throw(ui_error("frozen_vars must be a list")) ),
        maplist(frozen_var, V, Vs),
        Out = [frozen_vars-Vs|Acc]
    ;   format(string(M), "Unknown flag ~w", [K]), throw(ui_error(M))
    ).

frozen_var(S, V) :-
    (   variable(V, _, _, _, _), atom_string(V, S)
    ->  true
    ;   format(string(M), "Unknown variable in frozen_vars: ~w", [S]), throw(ui_error(M))
    ).

next_id(C) :-
    with_mutex(ui_counter,
               ( retract(ui_counter(N)), N1 is N + 1, assertz(ui_counter(N1)) )),
    format(atom(C), 'ui_~d', [N1]).

assert_custom(C, Regime, Obs, Flags) :-
    assertz(case_db:case(C, Regime, [custom])),
    forall(member(V-X, Obs), assertz(case_db:obs(C, V, X))),
    forall(member(F-X, Flags), assertz(case_db:flag(C, F, X))).

retract_custom(C) :-
    retractall(case_db:case(C, _, _)),
    retractall(case_db:obs(C, _, _)),
    retractall(case_db:flag(C, _, _)).

% ------------------------------------------------------------------ errors

reply_error(ui_error(M)) :- !,                     % CUT: green - selects the error kind
    reply_json_dict(_{error:M}, [status(400)]).
reply_error(E) :-
    format(string(Msg), "~p", [E]),
    reply_json_dict(_{error:Msg}, [status(500)]).
