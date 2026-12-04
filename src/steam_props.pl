:- module(steam_props,
          [ sat_low_pressure/6,
            tsat_high_pressure/2,
            superheated/4,
            isentropic_exhaust_enthalpy/4
          ]).

/** <module> Small steam-property tables with linear interpolation (eqs. 45, 46)

Values are IAPWS-IF97 table values as printed in standard thermodynamics
steam tables (saturated water by pressure; superheated steam at 5, 6 and
7 MPa). Only the ranges the reference machine needs are tabulated. Lookups
outside the tables fail, so the indicators that depend on them become
unknown rather than extrapolated.

Units: pressure in kPa (low-pressure table) or MPa (high-pressure tables),
temperature in degC, enthalpy in kJ/kg, entropy in kJ/(kg K).
*/

:- use_module(numeric).
:- use_module(library(lists)).

%  sat_lp(P_kPa, Tsat, Hf, Hfg, Sf, Sfg): saturated water, by pressure.
sat_lp(5,  32.87, 137.75, 2423.0, 0.4762, 7.9176).
sat_lp(8,  41.51, 173.85, 2403.1, 0.5925, 7.6348).
sat_lp(10, 45.81, 191.81, 2392.1, 0.6492, 7.4996).
sat_lp(15, 53.97, 225.94, 2372.3, 0.7549, 7.2522).
sat_lp(20, 60.06, 251.42, 2357.5, 0.8320, 7.0752).
sat_lp(25, 64.96, 271.96, 2345.5, 0.8932, 6.9370).
sat_lp(30, 69.09, 289.27, 2335.3, 0.9441, 6.8234).
sat_lp(40, 75.86, 317.62, 2318.4, 1.0261, 6.6430).
sat_lp(50, 81.32, 340.54, 2304.7, 1.0912, 6.5019).

%  sat_hp(P_MPa, Tsat): saturation temperature at boiler-side pressures.
sat_hp(4.0, 250.35).
sat_hp(5.0, 263.94).
sat_hp(6.0, 275.59).
sat_hp(7.0, 285.83).
sat_hp(8.0, 295.01).

%  sh(P_MPa, T, H, S): superheated steam.
sh(5.0, 300, 2925.7, 6.2111).
sh(5.0, 350, 3069.3, 6.4516).
sh(5.0, 400, 3196.7, 6.6483).
sh(5.0, 450, 3317.2, 6.8210).
sh(5.0, 500, 3434.7, 6.9781).
sh(5.0, 600, 3666.9, 7.2605).
sh(6.0, 300, 2885.6, 6.0703).
sh(6.0, 350, 3043.9, 6.3357).
sh(6.0, 400, 3178.3, 6.5432).
sh(6.0, 450, 3302.9, 6.7219).
sh(6.0, 500, 3423.1, 6.8826).
sh(6.0, 600, 3658.8, 7.1693).
sh(7.0, 300, 2839.9, 5.9337).
sh(7.0, 350, 3017.0, 6.2305).
sh(7.0, 400, 3159.2, 6.4502).
sh(7.0, 450, 3288.3, 6.6353).
sh(7.0, 500, 3411.4, 6.8000).
sh(7.0, 600, 3650.6, 7.0910).

%! sat_low_pressure(+P_kPa, -Tsat, -Hf, -Hfg, -Sf, -Sfg) is semidet.
%  Saturation properties at a condenser-side pressure (5-50 kPa).
%  Example: sat_low_pressure(8, T, _, _, _, _) gives T = 41.51.
sat_low_pressure(P, Tsat, Hf, Hfg, Sf, Sfg) :-
    findall(Pk-[T,H1,H2,S1,S2], sat_lp(Pk,T,H1,H2,S1,S2), Rows),
    interp_rows(Rows, P, [Tsat,Hf,Hfg,Sf,Sfg]).

%! tsat_high_pressure(+P_MPa, -Tsat) is semidet.
%  Saturation temperature at 4-8 MPa (eq. 46).
%  Example: tsat_high_pressure(6.0, T) gives T = 275.59.
tsat_high_pressure(P, Tsat) :-
    findall(Pk-T, sat_hp(Pk, T), Pairs),
    interp_pairs(Pairs, P, Tsat).

%! superheated(+P_MPa, +T, -H, -S) is semidet.
%  Bilinear interpolation in the superheated table (5-7 MPa, 300-600 degC).
%  Example: superheated(6.0, 480, H, S) gives H = 3375.02, S = 6.81832 (approx.).
superheated(P, T, H, S) :-
    findall(Pk, sh(Pk, 300, _, _), Ps0),
    sort(Ps0, Ps),
    findall(Pk-Pk, member(Pk, Ps), PP),
    bracket(PP, P, P0, P1),
    at_pressure(P0, T, H0, S0),
    at_pressure(P1, T, H1, S1),
    (   P1 =:= P0
    ->  H = H0, S = S0
    ;   lerp(P0, H0, P1, H1, P, H),
        lerp(P0, S0, P1, S1, P, S)
    ).

at_pressure(P, T, H, S) :-
    findall(Tk-[Hk,Sk], sh(P, Tk, Hk, Sk), Rows),
    interp_rows(Rows, T, [H,S]).

bracket([X0-_, X1-_|_], X, X0, X1) :-
    X >= X0, X =< X1, !.                % CUT: green — neighbouring brackets give the same value at a shared end point
bracket([_|Rest], X, X0, X1) :-
    bracket(Rest, X, X0, X1).

%! isentropic_exhaust_enthalpy(+S_in, +Pex_kPa, -H_ex_s, -X_s) is semidet.
%  Eq. 45: h_ex,s = h_f + x_s h_fg with x_s = (s_in - s_f)/s_fg.
%  Fails if the expansion ends outside the wet region (x_s > 1).
%  Example: isentropic_exhaust_enthalpy(6.8183, 8, H, X) gives H = 2133.5, X = 0.8155 (approx.).
isentropic_exhaust_enthalpy(Sin, Pex, Hs, Xs) :-
    sat_low_pressure(Pex, _, Hf, Hfg, Sf, Sfg),
    Xs is (Sin - Sf) / Sfg,
    Xs =< 1.0,
    Hs is Hf + Xs * Hfg.
