:- module(numeric,
          [ lerp/6,
            interp_pairs/3,
            inverse_interp_pairs/3,
            interp_rows/3
          ]).

/** <module> Numeric helpers: linear interpolation over tables

Used by steam_props.pl (steam tables) and indicators.pl (valve characteristic).
All predicates fail outside the table range: a value that cannot be looked up
is unknown, never extrapolated.
*/

:- use_module(library(lists)).
:- use_module(library(apply)).

%! lerp(+X0, +Y0, +X1, +Y1, +X, -Y) is det.
%  Linear interpolation of Y at X between (X0,Y0) and (X1,Y1).
%  Example: lerp(0, 0, 10, 100, 2.5, Y) gives Y = 25.0.
lerp(X0, Y0, X1, Y1, X, Y) :-
    Y is Y0 + (Y1 - Y0) * (X - X0) / (X1 - X0).

%! interp_pairs(+Pairs, +X, -Y) is semidet.
%  Pairs is a list X-Y sorted by increasing X. Fails if X is outside the range.
%  Example: interp_pairs([0-0, 1-10], 0.5, Y) gives Y = 5.0.
interp_pairs([X0-Y0, X1-Y1|_], X, Y) :-
    X >= X0, X =< X1, !,                % CUT: green — adjacent segments share only
    lerp(X0, Y0, X1, Y1, X, Y).         % their end point, which gives the same Y
interp_pairs([_|Rest], X, Y) :-
    interp_pairs(Rest, X, Y).

%! inverse_interp_pairs(+Pairs, +Y, -X) is semidet.
%  Inverse lookup on a table whose Y values strictly increase with X.
%  Example: inverse_interp_pairs([0-0, 1-10], 5, X) gives X = 0.5.
inverse_interp_pairs([X0-Y0, X1-Y1|_], Y, X) :-
    Y >= Y0, Y =< Y1, !,                % CUT: green — monotone table, same reason as above
    lerp(Y0, X0, Y1, X1, Y, X).
inverse_interp_pairs([_|Rest], Y, X) :-
    inverse_interp_pairs(Rest, Y, X).

%! interp_rows(+Rows, +X, -Values) is semidet.
%  Rows is a list X-[V1,...,Vn] sorted by X; interpolates every column.
%  Example: interp_rows([0-[0,1], 1-[10,3]], 0.5, Vs) gives Vs = [5.0, 2.0].
interp_rows([X0-V0, X1-V1|_], X, Vs) :-
    X >= X0, X =< X1, !,                % CUT: green — see interp_pairs/3
    maplist(lerp_col(X0, X1, X), V0, V1, Vs).
interp_rows([_|Rest], X, Vs) :-
    interp_rows(Rest, X, Vs).

lerp_col(X0, X1, X, Y0, Y1, Y) :-
    lerp(X0, Y0, X1, Y1, X, Y).
