:- module(configs,
          [ config/3,
            sensitivity_grid/3
          ]).

/** <module> Ablation and sensitivity configurations (SPEC 8)

config(Id, Description, config(Modes, Options)).
*/

%! config(?Id, ?Description, ?Config) is nondet.
config(c1, 'deductive only',
       config([deductive], [defaults(off), evidence(off)])).
config(c2, 'deductive + abductive',
       config([deductive, abductive], [defaults(off), evidence(off)])).
config(c3, 'deductive + abductive + consistency',
       config([deductive, abductive, consistency], [defaults(off), evidence(off)])).
config(c4, 'C3 + defaults',
       config([deductive, abductive, consistency], [defaults(on), evidence(off)])).
config(c5, 'C4 + evidence (full system)',
       config([deductive, abductive, consistency], [defaults(on), evidence(on)])).
config(c6, 'C5 with multi_fault(off)',
       config([deductive, abductive, consistency], [defaults(on), evidence(on), multi_fault(off)])).
config(c7, 'C5 with explain(off)',
       config([deductive, abductive, consistency], [defaults(on), evidence(on), explain(off)])).

%! sensitivity_grid(?K, ?Weights, ?Sigma) is nondet.
%  threshold_scale x weight scheme x noise level (SPEC 8, dictionary 8.7, 8.17).
sensitivity_grid(K, W, S) :-
    member(S, [0, 1, 2, 5]),
    member(K, [0.8, 0.9, 1.0, 1.1, 1.2]),
    member(W, [weights(1.0, 0.5), weights(1.0, 1.0), weights(1.0, 0.25)]).
