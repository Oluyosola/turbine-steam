:- module(case_builder,
          [ make_case/4,
            drop_case/1
          ]).

/** <module> Test helper: build cases from the design point (hm_00)

make_case(Id, Regime, ObsChanges, FlagChanges) copies every obs/3 and flag/3
fact of hm_00 into Id, applies Var=Value changes (Value = missing removes the
fact), and then recomputes p_sh = eta_m x internal power (dictionary 7, step 3)
unless p_sh itself is changed. Test cases therefore break the power relation
only when a test means to.
*/

:- use_module('../src/case_db').
:- use_module('../src/indicators').
:- use_module('../src/thresholds').
:- use_module(library(lists)).

%! make_case(+Id, +Regime, +ObsChanges, +FlagChanges) is det.
make_case(Id, Regime, ObsChanges, FlagChanges) :-
    drop_case(Id),
    assertz(case_db:case(Id, Regime, [test])),
    forall(obs(hm_00, V, X),
           (   memberchk(V=_, ObsChanges) -> true
           ;   assertz(case_db:obs(Id, V, X))
           )),
    forall(( member(V=X, ObsChanges), X \== missing ),
           assertz(case_db:obs(Id, V, X))),
    forall(flag(hm_00, F, X),
           (   memberchk(F=_, FlagChanges) -> true
           ;   assertz(case_db:flag(Id, F, X))
           )),
    forall(( member(F=X, FlagChanges), X \== missing ),
           assertz(case_db:flag(Id, F, X))),
    couple_power(Id, ObsChanges).

couple_power(Id, ObsChanges) :-
    (   memberchk(p_sh=_, ObsChanges)
    ->  true
    ;   indicator(Id, internal_power, W)
    ->  ref(eta_m, Em),
        P is Em * W,
        retractall(case_db:obs(Id, p_sh, _)),
        assertz(case_db:obs(Id, p_sh, P))
    ;   true
    ).

%! drop_case(+Id) is det.
drop_case(Id) :-
    retractall(case_db:case(Id, _, _)),
    retractall(case_db:obs(Id, _, _)),
    retractall(case_db:flag(Id, _, _)).
