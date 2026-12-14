/** <module> Builder for the demonstration cases hm_11 - hm_16

    swipl -g "build_handmade(user_output)" -t halt data/handmade_builder.pl

Prints the facts of the six demonstration cases added in the technical-
validation phase (one per fault class that had no worked example: F_V, F_S,
F_G, F_R, F_E, F_T). Each case starts from the reference operating point of
its regime (dictionary 4.5): m_s = 24 lambda, P_1 = 1.75 m_s, dP_v and x_v
from the reference curves, the other inputs at their references; then
applies the stated changes; then recomputes the shaft power as
eta_m x internal power (dictionary 7, step 3) unless P_sh itself is changed.

These are demonstration and verification cases. They are not part of the
development or locked evaluation sets and are not experimental evidence.
The printed facts were appended to data/cases_handmade.pl on 2026-12-14.
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module('../src/case_db').
:- use_module('../src/indicators').
:- use_module('../src/thresholds').
:- use_module('../src/planner').
:- use_module(library(lists)).

%  demo(Id, Regime, Lambda, Speed, Changes, Label, Description)
demo(hm_11, full_load, 1.0, 3000, [x_v=90], [fv_valve],
     'valve does not follow its command: opening 90 % where 80 % gives the measured flow').
demo(hm_12, part_load, 0.6, 3000, [w_oil=150], [fs_seal],
     'gland steam leaking into the bearing housing: water in oil 150 ppm').
demo(hm_13, full_load, 1.0, 3000, [sigma_n=9], [fg_governor],
     'governor hunting: speed standard deviation 9 rpm').
demo(hm_14, full_load, 1.0, 3000, [v_rms=6.2, v_rms_2=6.1, f_v=1.0], [fr_rotor],
     'rotor unbalance: 1X vibration 6.2 mm/s on both probes').
demo(hm_15, full_load, 1.0, 3000, [eta_t=0.81, p_1=44.94], [fe_fouling],
     'deposits: efficiency 0.81 and first-stage pressure 7 % above the clean value').
demo(hm_16, part_load, 0.6, 3000, [p_in=53], [ft_steam_condition],
     'low inlet pressure from the boiler: 53 bar(a)').

base(L, N, [p_in=60, t_in=480, p_1=P1, p_ex=8, t_ex=41.5, m_s=M, n_r=N, p_o=1.5, t_b=85,
            t_l_in=45, t_l_out=60, dp_v=Dp, x_v=Xv, e_g=Eg, sigma_n=1.0, v_rms=1.8,
            v_rms_2=1.8, a_rms=4.0, f_v=1.0, eta_t=0.84, dt_case=10, z_ax=0.05,
            w_oil=40, p_gl=20]) :-
    M is 24 * L,
    reference_at(L, p_1, P1),
    reference_at(L, dp_v, Dp),
    reference_at(L, x_v, Xv),
    Eg is 100 * (N - 3000) / 3000.

apply_changes(Vals, [], Vals).
apply_changes(Vals, [K=V|T], Out) :-
    (   selectchk(K=_, Vals, R) -> true ; R = Vals ),
    append(R, [K=V], V1),
    apply_changes(V1, T, Out).

%  with_power(+Id, +Changes, +Vals, -Vals2): add p_sh = 0.97 x internal power.
with_power(Id, Changes, Vals, Vals2) :-
    (   memberchk(p_sh=_, Changes)
    ->  Vals2 = Vals
    ;   retractall(case_db:case(Id, _, _)), retractall(case_db:obs(Id, _, _)),
        assertz(case_db:case(Id, full_load, [])),
        forall(member(K=X, Vals), assertz(case_db:obs(Id, K, X))),
        indicator(Id, internal_power, W),
        ref(eta_m, Em), P is Em * W,
        append(Vals, [p_sh=P], Vals2),
        retractall(case_db:case(Id, _, _)), retractall(case_db:obs(Id, _, _))
    ).

r3(X, Y) :- ( number(X) -> Y is round(X * 1000) / 1000 ; Y = X ).

%! build_handmade(+Stream) is det.
build_handmade(S) :-
    format(S, "~n% ---------------------------------------------------------------------------~n", []),
    format(S, "% Demonstration cases added 2026-12-14 (data/handmade_builder.pl): one per fault~n", []),
    format(S, "% class that had no worked example. Not part of the development or locked~n", []),
    format(S, "% evaluation sets; not experimental evidence. Synthetic values, not plant data.~n", []),
    forall(demo(Id, R, L, N, Ch, Label, Desc),
           ( base(L, N, B), apply_changes(B, Ch, V1), with_power(Id, Ch, V1, V2),
             format(S, "~n% ~w: ~w~n", [Id, Desc]),
             format(S, "case(~w, ~w, [single]).~n", [Id, R]),
             forall(member(K=X, V2), ( r3(X, Y), format(S, "obs(~w, ~w, ~w).~n", [Id, K, Y]) )),
             forall(member(F=X, [trip_cmd=false, drain_alarm=false, frozen_vars=[]]),
                    format(S, "flag(~w, ~w, ~q).~n", [Id, F, X])),
             format(S, "label(~w, ~q).~n", [Id, Label]),
             actions_for(Label, A),
             format(S, "expected_actions(~w, ~q).~n", [Id, A]),
             format(S, "provenance(~w, handmade(~q)).~n", [Id, Desc]) )).
