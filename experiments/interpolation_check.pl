/** <module> Internal hold-out check of the steam-table interpolation

    swipl -g interpolation_check -t halt experiments/interpolation_check.pl

For every interior point of the tables in src/steam_props.pl, the value is
re-estimated by linear interpolation between its two neighbours (the point
itself held out) and compared with the tabulated value. This measures the
linear-interpolation error of the tables at twice their spacing; it is an
internal consistency check of the interpolation scheme, NOT an independent
validation against IAPWS-IF97 reference software (none was performed).

Writes results/v2/analysis/interpolation_holdout.csv.
*/

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/..', Root),
   working_directory(_, Root).

:- use_module('../src/steam_props').
:- use_module('../src/numeric').
:- use_module(library(lists)).
:- use_module(library(csv)).

%  holdout(+Rows, -Errors): Rows is a list X-Y sorted by X; for each interior
%  index i, Y_i is predicted from (X_{i-1}, Y_{i-1}) and (X_{i+1}, Y_{i+1}).
holdout(Rows, Errors) :-
    findall(X1-Y1-Yp,
            ( append(_, [X0-Y0, X1-Y1, X2-Y2|_], Rows),
              lerp(X0, Y0, X2, Y2, X1, Yp) ),
            Errors).

row_out(Table, Prop, X1-Y1-Yp, row(Table, Prop, X1, Y1, Yp1, Abs, Rel)) :-
    Yp1 is round(Yp * 10000) / 10000,
    Abs0 is abs(Yp - Y1), Abs is round(Abs0 * 10000) / 10000,
    Rel0 is 100 * Abs0 / abs(Y1), Rel is round(Rel0 * 10000) / 10000.

interpolation_check :-
    findall(R,
            ( % saturated water by pressure (kPa): T_sat, h_f, h_fg, s_f, s_fg
              member(I-Prop, [1-t_sat, 2-h_f, 3-h_fg, 4-s_f, 5-s_fg]),
              findall(P-V, ( steam_props:sat_lp(P, A, B, C, D, E), nth1(I, [A, B, C, D, E], V) ), Rows),
              holdout(Rows, Es), member(Er, Es),
              row_out(sat_low_pressure_kPa, Prop, Er, R)
            ; findall(P-T, steam_props:sat_hp(P, T), Rows),
              holdout(Rows, Es), member(Er, Es),
              row_out(sat_high_pressure_MPa, t_sat, Er, R)
            ; % superheated steam along temperature at each tabulated pressure
              member(P, [5.0, 6.0, 7.0]),
              member(J-Prop, [1-h, 2-s]),
              format(atom(Tab), 'superheated_~w_MPa_vs_T', [P]),
              findall(T-V, ( steam_props:sh(P, T, H, S), nth1(J, [H, S], V) ), Rows),
              holdout(Rows, Es), member(Er, Es),
              row_out(Tab, Prop, Er, R)
            ; % superheated steam along pressure: 6 MPa from 5 and 7 MPa
              member(T, [300, 350, 400, 450, 500, 600]),
              member(J-Prop, [1-h, 2-s]),
              format(atom(Tab), 'superheated_~w_C_vs_P', [T]),
              findall(P-V, ( steam_props:sh(P, T, H, S), nth1(J, [H, S], V) ), Rows),
              holdout(Rows, Es), member(Er, Es),
              row_out(Tab, Prop, Er, R)
            ),
            All),
    make_directory_path('results/v2/analysis'),
    csv_write_file('results/v2/analysis/interpolation_holdout.csv',
                   [row(table, property, held_out_x, tabulated, interpolated, abs_error, rel_error_pct)|All]),
    length(All, N),
    format("wrote ~w hold-out comparisons to results/v2/analysis/interpolation_holdout.csv~n", [N]).
