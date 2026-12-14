:- module(generator,
          [ generate_set/1,
            case_plan/2,
            gen_case/5,
            gen_variant/4,
            gen_variant/5,
            generate_to/2,
            generator_version/1
          ]).

/** <module> Reproducible synthetic case generator (SPEC 5, dictionary 7 and 8.12-8.15)

    swipl -g "generate_set(dev)" -t halt data/generator.pl
    swipl -g "generate_set(locked)" -t halt data/generator.pl

Every case is labelled synthetic. Case i of a set uses the seed
Seed * 10000 + i for its structure and Seed * 10000 + 5000 + i for its noise,
so a case can be regenerated alone and the noise level can be changed without
changing the plant (gen_variant/4, used by the sensitivity study).

Order of construction for one case (dictionary 7):
  1. operating point (lambda, N_r) for the regime; independent inputs at reference
  2. fault effects: one mechanism per fault, supporting effects with p = 0.6
  3. recompute the coupled variables
  4. Gaussian noise (Box-Muller), sigma % of the pre-fault reference value
  5. deliberate breaks (instrument faults, conflicting cases)
  6. missingness
*/

:- use_module('../src/thresholds').
:- use_module('../src/indicators').
:- use_module('../src/steam_props').
:- use_module('../src/signatures').
:- use_module('../src/ontology').
:- use_module('../src/planner').
:- use_module('../src/numeric').
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(pairs)).

%! generator_version(-V) is det.
generator_version('gen-1.0').

set_seed(dev,    20261204).
set_seed(locked, 91517).

set_prefix(dev,    dev).
set_prefix(locked, lk).

set_file(dev,    'data/cases_dev.pl').
set_file(locked, 'data/cases_locked.pl').

%  ------------------------------------------------------------ distribution

%  counts(Set, Test, N)   SPEC 5.3 (locked) and about 37 % of it (dev).
counts(locked, a, 30). counts(locked, b, 144). counts(locked, c, 30).
counts(locked, d, 20). counts(locked, e, 24).  counts(locked, f, 24).
counts(locked, g, 16). counts(locked, h, 12).
counts(dev, a, 10). counts(dev, b, 48). counts(dev, c, 12).
counts(dev, d, 8).  counts(dev, e, 10). counts(dev, f, 10).
counts(dev, g, 6).  counts(dev, h, 4).

crossing_pairs([ [fb_bearing, fl_lubrication], [fg_governor, fv_valve],
                 [fe_fouling, fv_valve], [fd_water_induction, ft_steam_condition] ]).

%! case_plan(+Set, -Plan) is det.
%  The ordered list of case specifications of a set: spec(Test, Kind).
case_plan(Set, Plan) :-
    findall(Spec, ( member(T, [a, b, c, d, e, f, g, h]), test_specs(Set, T, Ss), member(Spec, Ss) ), Plan).

test_specs(Set, a, Ss) :-
    counts(Set, a, N), Per is N // 5,
    findall(spec(a, normal(R)), ( member(R, [full_load, part_load, startup, shutdown, trip_test]), between(1, Per, _) ), Ss).
test_specs(Set, b, Ss) :-
    counts(Set, b, N), Per is N // 12,
    findall(spec(b, single(F)), ( between(1, Per, _), fault(F) ), Ss).
test_specs(Set, c, Ss) :-
    counts(Set, c, N),
    crossing_pairs(CP),
    (   Set == locked -> Cross = 8, Triples = 6 ; Cross = 4, Triples = 2 ),
    C1 is Cross - 1,
    findall(spec(c, multi(crossing(P))), ( between(0, C1, I), J is I mod 4, nth0(J, CP, P) ), Xs),
    Random is N - Cross - Triples,
    findall(spec(c, multi(random(2))), between(1, Random, _), Rs),
    findall(spec(c, multi(random(3))), between(1, Triples, _), Ts),
    append([Xs, Rs, Ts], Ss).
test_specs(Set, d, Ss) :-
    counts(Set, d, N),
    findall(spec(d, ambiguous(P)), ( between(1, N, I), J is (I - 1) mod 6, ambiguous_pattern(J, P) ), Ss).
test_specs(Set, e, Ss) :-
    counts(Set, e, N),
    Low is N // 4,
    High is N - Low,
    findall(spec(e, incomplete(small)), between(1, High, _), S1),
    findall(spec(e, incomplete(large)), between(1, Low, _), S2),
    append(S1, S2, Ss).
test_specs(Set, f, Ss) :-
    counts(Set, f, N),
    findall(spec(f, noisy), between(1, N, _), Ss).
test_specs(Set, g, Ss) :-
    counts(Set, g, N),
    findall(spec(g, conflicting(B)), ( between(1, N, I), J is (I - 1) mod 3, nth0(J, [v_rms_2, oil_drain, p_sh], B) ), Ss).
test_specs(Set, h, Ss) :-
    counts(Set, h, N),
    findall(spec(h, instrument(M)), ( between(1, N, I), J is (I - 1) mod 4,
                                      nth0(J, [m_fi_frozen, m_fi_range, m_fi_disagree, m_fi_power], M) ), Ss).

ambiguous_pattern(0, amb(fb_bearing, m_fb_thermal, [p_o, t_l_in, t_l_out], [])).
ambiguous_pattern(1, amb(fe_fouling, eta_only, [p_1, p_in, t_in], [])).
ambiguous_pattern(2, amb(fr_rotor, m_fr_sync, [dt_case], [drain_alarm])).
ambiguous_pattern(3, amb(fg_governor, m_fg_hunting, [x_v], [])).
ambiguous_pattern(4, amb(ft_steam_condition, m_ft_superheat, [dt_case], [drain_alarm])).
ambiguous_pattern(5, amb(fs_seal, m_fs_water, [p_o, t_l_in, t_l_out], [])).

%  ------------------------------------------------------------ top level

%! generate_set(+Set) is det.
%  Generates the dev or locked set and writes it to its file. Refuses to
%  overwrite an existing locked file (SPEC 0 rule 3).
generate_set(Set) :-
    set_file(Set, File),
    (   Set == locked, exists_file(File)
    ->  throw(error(permission_error(overwrite, locked_set, File), _))
    ;   true
    ),
    write_set(Set, File).

%! generate_to(+Set, +File) is det.
%  Generates Set into File, which must not be one of the data files. Used to
%  check that the generator still reproduces a committed set byte for byte.
generate_to(Set, File) :-
    absolute_file_name(File, Abs),
    (   ( set_file(_, F0), absolute_file_name(F0, Abs0), Abs0 == Abs )
    ->  throw(error(permission_error(write, data_file, File), _))
    ;   write_set(Set, File)
    ).

write_set(Set, File) :-
    set_seed(Set, Seed),
    set_prefix(Set, Prefix),
    case_plan(Set, Plan),
    generator_version(V),
    setup_call_cleanup(
        open(File, write, Out),
        ( format(Out, "% Generated by data/generator.pl (~w), set ~w, seed ~w.~n", [V, Set, Seed]),
          format(Out, "% Synthetic cases built around the reference machine. Not plant measurements.~n", []),
          format(Out, "% Do not edit by hand.~n", []),
          forall(nth1(I, Plan, Spec),
                 ( case_id(Prefix, I, Id),
                   gen_case(Id, Spec, Seed, I, Facts),
                   format(Out, "~n", []),
                   forall(member(F, Facts), portray_clause(Out, F)) ))
        ),
        close(Out)),
    length(Plan, N),
    format("wrote ~w cases to ~w~n", [N, File]).

case_id(Prefix, I, Id) :-
    format(atom(Id), '~w_~|~`0t~d~4+', [Prefix, I]).

%! gen_case(+Id, +Spec, +Seed, +Index, -Facts) is det.
%  The case facts of one case.
gen_case(Id, Spec, Seed, I, Facts) :-
    S1 is Seed * 10000 + I,
    S2 is Seed * 10000 + 5000 + I,
    gen_structure(Spec, S1, Plant),
    Plant = plant(_, _, _, _, _, _, _),
    sigma_for(Spec, S1, Sigma),
    build(Id, Spec, Plant, Sigma, S1, S2, Seed, tolerance, Facts).

%! gen_variant(+Id, +SpecIndex, +Seed, +Sigma) is det.
%  As gen_case/5 with the noise level forced to Sigma; asserts the facts in
%  case_db (used by the sensitivity study). Id names the variant; SpecIndex is
%  Spec-Index. Uses the tolerance-scaled noise of dictionary 8.17.
gen_variant(Id, SpecIndex, Seed, Sigma) :-
    gen_variant(Id, SpecIndex, Seed, Sigma, tolerance).

%! gen_variant(+Id, +SpecIndex, +Seed, +Sigma, +NoiseModel) is det.
%  As gen_variant/4 with an explicit noise model: tolerance (dictionary 8.17)
%  or spec_reference (SPEC 5.2: standard deviation Sigma % of the reference
%  value). Used only by the noise-model review (docs/NOISE_MODEL_REVIEW.md);
%  the data files are generated with the tolerance model.
gen_variant(Id, Spec-I, Seed, Sigma, Model) :-
    S1 is Seed * 10000 + I,
    S2 is Seed * 10000 + 5000 + I,
    gen_structure(Spec, S1, Plant),
    build(Id, Spec, Plant, Sigma, S1, S2, Seed, Model, Facts),
    forall(member(F, Facts), assertz(case_db:F)).

sigma_for(spec(T, _), S1, Sigma) :-
    (   T == f
    ->  Sigma = 5
    ;   set_random(seed(S1)),
        random_member(Sigma, [0, 1, 2])
    ).

%  ------------------------------------------------------------ structure

%  plant(Regime, Faults, Mechs, Tags, Missing, Break, AmbHide)
gen_structure(spec(T, Kind), S1, Plant) :-
    S is S1 + 777,
    set_random(seed(S)),
    structure(T, Kind, Plant).

structure(a, normal(R), plant(R, [], [], [normal], none, none, none)).
structure(b, single(F), plant(R, [F], [M], [single], none, Brk, none)) :-
    pick_mechanism(F, M),
    pick_regime([M], R),
    fi_break(M, Brk).
structure(c, multi(crossing(Pair)), plant(R, Pair, Ms, [multi], none, Brks, none)) :-
    crossing_mechanisms(Pair, Ms),
    pick_regime(Ms, R),
    multi_breaks(Ms, Brks).
structure(c, multi(random(K)), plant(R, Fs, Ms, [multi], none, Brks, none)) :-
    pick_multi(K, Fs, Ms),
    pick_regime(Ms, R),
    multi_breaks(Ms, Brks).
structure(d, ambiguous(amb(F, M, Hide, HideFlags)), plant(R, [F], [M], [ambiguous], none, none, hide(Hide, HideFlags))) :-
    pick_regime([M], R).
structure(e, incomplete(Size), plant(R, Fs, Ms, [incomplete], missing(K), Brk, none)) :-
    (   Size == small -> random_between(1, 3, K) ; random_between(5, 8, K) ),
    base_normal_or_single(2, R, Fs, Ms, Brk).
structure(f, noisy, plant(R, Fs, Ms, [noisy], none, Brk, none)) :-
    base_normal_or_single(3, R, Fs, Ms, Brk).
structure(g, conflicting(B0), plant(R, Fs1, Ms, [conflicting], none, conflict(B), none)) :-
    base_normal_or_single_plant(R, Fs, Ms),
    (   B0 == p_sh, \+ steady_regime(R) -> B = v_rms_2 ; B = B0 ),
    append(Fs, [fi_instrument], Fs0),
    sort(Fs0, Fs1).
structure(h, instrument(M), plant(R, [fi_instrument], [M], [instrument], none, break(M), none)) :-
    pick_regime([M], R).

%  One in N bases is normal; the rest are single faults.
base_normal_or_single(N, R, Fs, Ms, Brk) :-
    random_between(1, N, X),
    (   X == 1
    ->  random_member(R, [full_load, part_load, startup, shutdown]),
        Fs = [], Ms = [], Brk = none
    ;   random_member(F, [fv_valve, fb_bearing, fl_lubrication, fs_seal, fg_governor, fr_rotor,
                          fc_condenser, fe_fouling, ft_steam_condition, fd_water_induction,
                          fi_instrument, fo_overspeed]),
        pick_mechanism(F, M),
        pick_regime([M], R),
        Fs = [F], Ms = [M],
        fi_break(M, Brk)
    ).

%  Conflicting cases: a normal plant or a single plant fault other than F_I.
base_normal_or_single_plant(R, Fs, Ms) :-
    random_between(1, 2, X),
    (   X == 1
    ->  random_member(R, [full_load, part_load]),
        Fs = [], Ms = []
    ;   random_member(F, [fv_valve, fb_bearing, fl_lubrication, fs_seal, fg_governor, fr_rotor,
                          fc_condenser, fe_fouling, ft_steam_condition, fd_water_induction, fo_overspeed]),
        pick_mechanism(F, M),
        pick_regime([M], R0),
        ( steady_regime(R0) -> R = R0 ; R = full_load ),
        Fs = [F], Ms = [M]
    ).

pick_mechanism(F, M) :-
    findall(M0, mechanism(M0, F, _), Ms),
    random_member(M, Ms).

fi_break(M, B) :-
    (   sensor_mechanism(M) -> B = break(M) ; B = none ).

sensor_mechanism(m_fi_disagree).
sensor_mechanism(m_fi_power).
sensor_mechanism(m_fi_range).
sensor_mechanism(m_fi_frozen).

multi_breaks(Ms, Brk) :-
    (   member(M, Ms), sensor_mechanism(M) -> Brk = break(M) ; Brk = none ).

%  Regimes allowed for a set of mechanisms (their intersection, dictionary 8.12).
mech_regimes(M, Rs) :-
    (   memberchk(M, [m_fv_response, m_fg_hunting, m_fg_offset, m_fe_deposit, m_fe_erosion, m_fi_power, eta_only])
    ->  Rs = [full_load, part_load]
    ;   memberchk(M, [m_fo_speed, m_fo_trip])
    ->  Rs = [full_load, part_load, trip_test]
    ;   Rs = [full_load, part_load, startup, shutdown]
    ).

pick_regime(Ms, R) :-
    findall(Rs, ( member(M, Ms), mech_regimes(M, Rs) ), Rss),
    foldl([A, B0, B]>>intersection(B0, A, B), Rss, [full_load, part_load, startup, shutdown, trip_test], Common),
    Common = [_|_],
    random_member(R, Common).

crossing_mechanisms([fb_bearing, fl_lubrication], [MB, ML]) :-
    random_member(MB, [m_fb_thermal, m_fb_damage]),
    random_member(ML, [m_fl_pressure, m_fl_cooling]).
crossing_mechanisms([fg_governor, fv_valve], [MG, m_fv_response]) :-
    random_member(MG, [m_fg_hunting, m_fg_offset]).
crossing_mechanisms([fe_fouling, fv_valve], [m_fe_deposit, m_fv_response]).
crossing_mechanisms([fd_water_induction, ft_steam_condition], [MD, MT]) :-
    random_member(MD, [m_fd_casing, m_fd_drain]),
    random_member(MT, [m_ft_superheat, m_ft_inlet]).

%  K distinct faults whose mechanisms touch different variables and share a regime.
pick_multi(K, Fs, Ms) :-
    findall(F, fault(F), All),
    random_permutation(All, Perm),
    length(Fs0, K), append(Fs0, _, Perm),
    maplist(pick_mechanism, Fs0, Ms0),
    (   acceptable_multi(Ms0)
    ->  pairs_keys_values(P0, Fs0, Ms0),
        keysort(P0, P1),
        pairs_keys_values(P1, Fs, Ms)
    ;   pick_multi(K, Fs, Ms)          % redraw
    ).

acceptable_multi(Ms0) :-
    disjoint_vars(Ms0),
    findall(Rs, ( member(M, Ms0), mech_regimes(M, Rs) ), Rss),
    foldl([A, B0, B]>>intersection(B0, A, B), Rss, [full_load, part_load, startup, shutdown, trip_test], [_|_]).

disjoint_vars(Ms) :-
    findall(V, ( member(M, Ms), mech_vars(M, Vs), member(V, Vs) ), All),
    msort(All, Sorted),
    sort(All, Set),
    length(Sorted, N), length(Set, N).

mech_vars(m_fv_response, [x_v]).
mech_vars(m_fb_thermal,  [t_b]).
mech_vars(m_fb_damage,   [a_rms]).
mech_vars(m_fl_pressure, [p_o]).
mech_vars(m_fl_cooling,  [t_l_in]).
mech_vars(m_fl_flow,     [t_l_out]).
mech_vars(m_fs_water,    [w_oil]).
mech_vars(m_fs_gland,    [p_gl]).
mech_vars(m_fg_hunting,  [sigma_n]).
mech_vars(m_fg_offset,   [n_r]).
mech_vars(m_fr_sync,     [v_rms, f_v]).
mech_vars(m_fc_vacuum,   [p_ex]).
mech_vars(m_fe_deposit,  [eta_t, p_1]).
mech_vars(m_fe_erosion,  [eta_t, p_1]).
mech_vars(m_ft_superheat,[t_in]).
mech_vars(m_ft_inlet,    [p_in, t_in]).
mech_vars(m_fd_casing,   [dt_case]).
mech_vars(m_fd_drain,    [drain_alarm]).
mech_vars(m_fi_disagree, [v_rms_2, v_rms]).
mech_vars(m_fi_power,    [p_sh]).
mech_vars(m_fi_range,    [range]).
mech_vars(m_fi_frozen,   [frozen]).
mech_vars(m_fo_speed,    [n_r, x_v]).
mech_vars(m_fo_trip,     [trip_cmd, x_v]).

%  ------------------------------------------------------------ build

build(Id, spec(T, Kind), plant(R, Fs, Ms, Tags, Miss, Brk, Hide), Sigma, S1, S2, Seed, Model, Facts) :-
    S is S1 + 1234,
    set_random(seed(S)),
    operating_point(R, Kind, St00),
    nominal_values(R, St00, Nominal),
    normal_variant(R, Kind, St00, St0),
    foldl(primary, Ms, St0, St1),
    foldl(supporting, Fs, St1, St2),
    couple(R, St2, St3),
    set_random(seed(S2)),
    noise(Model, Sigma, Nominal, St3, St4),
    set_random(seed(S)),
    random(_),
    apply_break(R, Brk, St4, St5),
    apply_hide(Hide, St5, St6),
    apply_missing(Miss, St6, St7, Missing),
    St7 = st(Obs, Flags, _),
    sort(Fs, Label0),
    (   Label0 == [] -> Label = [fn_normal], Actions = [] ; Label = Label0, actions_for(Label, Actions) ),
    generator_version(V),
    findall(obs(Id, Var, X), ( core_or_extra(Var), memberchk(Var=X0, Obs), X is round(X0 * 10000) / 10000 ), ObsFacts),
    findall(flag(Id, F, X), member(F=X, Flags), FlagFacts),
    upcase_atom(T, TU),
    append([ [case(Id, R, Tags)], ObsFacts, FlagFacts,
             [ label(Id, Label),
               expected_actions(Id, Actions),
               meta(Id, missing(Missing), noise(Sigma)),
               meta(Id, mechanisms(Ms), test(TU)),
               meta(Id, spec(Kind), break(Brk)),
               provenance(Id, synthetic(Seed, V)) ] ], Facts).

core_or_extra(V) :-
    variable(V, _, _, _, _).

%  State: st(Obs, Flags, Params) with Params = p(LambdaAct, Rp1, DTl, Xv)
%  Xv = ref | resid(R) | value(X)
%! operating_point(+Regime, +Kind, -State) is det.
%  Step 1 of dictionary 7: lambda, N_r and the independent inputs at their
%  references for the regime.
operating_point(R, Kind, st(Obs, Flags, p(L, 0.0, 15.0, Xv))) :-
    regime_lambda(R, Lo, Hi, _),
    uniform(Lo, Hi, L),
    speed(R, N),
    (   memberchk(R, [startup, shutdown]) -> uniform(10, 60, Sig) ; Sig = 1.0 ),
    Obs = [p_in=60, t_in=480, p_ex=8, eta_t=0.84, p_o=1.5, t_b=85, t_l_in=45,
           v_rms=1.8, a_rms=4.0, f_v=1.0, dt_case=10, z_ax=0.05, w_oil=40, p_gl=20,
           sigma_n=Sig, n_r=N],
    base_flags(R, Kind, Flags, Obs, Xv).

speed(R, N) :-
    (   steady_regime(R) -> uniform(2990, 3010, N)
    ;   R == trip_test   -> uniform(3240, 3330, N)
    ;   uniform(300, 3000, N)
    ).

base_flags(R, _, Flags, _, Xv) :-
    (   R == trip_test
    ->  Flags = [trip_cmd=true, drain_alarm=false, frozen_vars=[]],
        uniform(0.5, 2.0, X), Xv = value(X)
    ;   R == startup
    ->  Flags = [trip_cmd=false, drain_alarm=false, frozen_vars=[], vacuum_established=true], Xv = ref
    ;   Flags = [trip_cmd=false, drain_alarm=false, frozen_vars=[]], Xv = ref
    ).

nominal_values(R, st(Obs, _, p(L, _, _, Xv)), Nominal) :-
    couple_values(Obs, L, 0.0, 15.0, Xv, R, Nominal).

%  normal_variant(+Regime, +Kind, +St0, -St): Test A cases that need a default.
%  Startup and shutdown: half pass the critical-speed band with alarm-level
%  vibration (d2). Startup: half run before vacuum is established, with the
%  exhaust pressure in the warn band (d3).
normal_variant(R, Kind, St0, St) :-
    (   Kind = normal(R), memberchk(R, [startup, shutdown])
    ->  normal_band_variant(R, St0, St)
    ;   St = St0
    ).

normal_band_variant(R, St0, St) :-
    random(U1),
    (   U1 < 0.5
    ->  uniform(1700, 2100, N), uniform(4.6, 7.0, V),
        set_obs(n_r, N, St0, Sa), set_obs(v_rms, V, Sa, St1)
    ;   St1 = St0
    ),
    random(U2),
    (   R == startup, U2 < 0.5
    ->  uniform(16, 24, P), set_obs(p_ex, P, St1, Sb), set_flag(vacuum_established, false, Sb, St)
    ;   St = St1
    ).

%! primary(+Mech, +St0, -St) is det.
%  The mechanism's effects (dictionary 8.12).
primary(m_fv_response, St0, St) :-
    uniform(0.12, 0.35, A), random_member(Sg, [1, -1]), Rr is Sg * A,
    set_param(xv, resid(Rr), St0, St).
primary(m_fb_thermal, St0, St)  :- uniform(107, 122, X), set_obs(t_b, X, St0, St).
primary(m_fb_damage, St0, St)   :- uniform(12, 30, X), set_obs(a_rms, X, St0, St).
primary(m_fl_pressure, St0, St) :- uniform(0.45, 0.95, X), set_obs(p_o, X, St0, St).
primary(m_fl_cooling, St0, St)  :- uniform(53, 65, X), set_obs(t_l_in, X, St0, St).
primary(m_fl_flow, St0, St)     :- uniform(26, 36, X), set_param(dtl, X, St0, St).
primary(m_fs_water, St0, St)    :- uniform(120, 400, X), set_obs(w_oil, X, St0, St).
primary(m_fs_gland, St0, St) :-
    random_member(Side, [high, low]),
    ( Side == high -> uniform(42, 75, X) ; uniform(0.5, 4.5, X) ),
    set_obs(p_gl, X, St0, St).
primary(m_fg_hunting, St0, St)  :- uniform(6, 25, X), set_obs(sigma_n, X, St0, St).
primary(m_fg_offset, St0, St) :-
    uniform(0.012, 0.03, A), random_member(Sg, [1, -1]),
    N is 3000 * (1 + Sg * A), set_obs(n_r, N, St0, St).
primary(m_fr_sync, St0, St) :-
    uniform(5, 11, V), random_member(O, [1.0, 2.0]), uniform(-0.05, 0.05, D), F is O + D,
    set_obs(v_rms, V, St0, St1), set_obs(f_v, F, St1, St).
primary(m_fc_vacuum, St0, St)   :- uniform(16, 35, X), set_obs(p_ex, X, St0, St1), set_flag(vacuum_established, true, St1, St).
primary(m_fe_deposit, St0, St)  :- fe(1, St0, St).
primary(m_fe_erosion, St0, St)  :- fe(-1, St0, St).
primary(eta_only, St0, St)      :- uniform(0.025, 0.06, D), E is 0.84 - D, set_obs(eta_t, E, St0, St).
primary(m_ft_superheat, St0, St):- uniform(380, 424, X), set_obs(t_in, X, St0, St).
primary(m_ft_inlet, St0, St) :-
    random_between(1, 4, K),
    (   K == 1 -> uniform(50.5, 54.5, X), set_obs(p_in, X, St0, St)
    ;   K == 2 -> uniform(65.5, 69.5, X), set_obs(p_in, X, St0, St)
    ;   K == 3 -> uniform(440, 464, X), set_obs(t_in, X, St0, St)
    ;   uniform(496, 512, X), set_obs(t_in, X, St0, St)
    ).
primary(m_fd_casing, St0, St)   :- uniform(32, 60, X), set_obs(dt_case, X, St0, St).
primary(m_fd_drain, St0, St)    :- set_flag(drain_alarm, true, St0, St).
primary(m_fo_speed, St0, St) :-
    St0 = st(_, Flags, _),
    (   memberchk(trip_cmd=true, Flags)
    ->  uniform(3340, 3450, N)
    ;   uniform(3160, 3400, N)
    ),
    set_obs(n_r, N, St0, St).
primary(m_fo_trip, St0, St) :-
    St0 = st(_, Flags, _),
    (   memberchk(trip_cmd=true, Flags)
    ->  uniform(5, 40, X), set_param(xv, value(X), St0, St)
    ;   set_flag(trip_cmd, true, St0, St)
    ).
primary(M, St, St) :-
    sensor_mechanism(M).

fe(Sign, St0, St) :-
    uniform(0.025, 0.06, D), E is 0.84 - D,
    uniform(0.06, 0.15, A), R is Sign * A,
    set_obs(eta_t, E, St0, St1),
    set_param(rp1, R, St1, St).

%! supporting(+Fault, +St0, -St) is det.
%  Each effect with probability 0.6, in the
%  borderline band, never over a variable a primary effect changed.
supporting(F, St0, St) :-
    findall(E, supp(F, E), Es),
    foldl(maybe_supp, Es, St0, St).

maybe_supp(E, St0, St) :-
    random(U),
    (   U < 0.6, \+ touched(E, St0)
    ->  supp_apply(E, St0, St)
    ;   St = St0
    ).

%! supp(?Fault, ?Effect) is nondet.
%  Supporting effects of each fault (dictionary 8.12). Note: the t_in effect of
%  fd_water_induction (452-462 degC) lies in the warn band of
%  inlet_out_of_range, not the borderline band (docs/MULTI_FAULT_FAILURE_ANALYSIS.md 5).
supp(fv_valve, obs(sigma_n, 3.5, 4.9)).
supp(fv_valve, eta(0.012, 0.019)).
supp(fb_bearing, dtl(21, 24.5)).
supp(fb_bearing, obs(z_ax, 0.27, 0.35)).
supp(fb_bearing, obs(v_rms, 2.5, 4.4)).
supp(fl_lubrication, obs(t_b, 96, 104.5)).
supp(fl_lubrication, whirl).
supp(fs_seal, obs(v_rms, 2.5, 4.4)).
supp(fs_seal, eta(0.012, 0.019)).
supp(fg_governor, speed_border).
supp(fr_rotor, obs(t_b, 96, 104.5)).
supp(fr_rotor, obs(z_ax, 0.27, 0.35)).
supp(fr_rotor, obs(dt_case, 26, 29.5)).
supp(fc_condenser, eta(0.012, 0.019)).
supp(fe_fouling, valve_border).
supp(fe_fouling, obs(z_ax, 0.27, 0.35)).
supp(ft_steam_condition, eta(0.012, 0.019)).
supp(fd_water_induction, obs(v_rms, 2.5, 4.4)).
supp(fd_water_induction, obs(z_ax, 0.27, 0.35)).
supp(fd_water_induction, obs(t_in, 452, 462)).

%! touched(+Effect, +St) is semidet.
%  The variable differs from its operating-point value.
touched(obs(V, _, _), st(Obs, _, _)) :- base_value(V, B), memberchk(V=X, Obs), X =\= B.
touched(eta(_, _), st(Obs, _, _))    :- memberchk(eta_t=X, Obs), X =\= 0.84.
touched(dtl(_, _), st(_, _, p(_, _, D, _))) :- D =\= 15.0.
touched(whirl, st(Obs, _, _))        :- memberchk(v_rms=X, Obs), X =\= 1.8.
touched(speed_border, st(Obs, _, _)) :- memberchk(n_r=N, Obs), ( N > 3010 ; N < 2990 ).
touched(valve_border, st(_, _, p(_, _, _, Xv))) :- Xv \== ref.

base_value(t_b, 85). base_value(z_ax, 0.05). base_value(v_rms, 1.8).
base_value(sigma_n, 1.0). base_value(dt_case, 10). base_value(t_in, 480).

supp_apply(obs(V, Lo, Hi), St0, St) :- uniform(Lo, Hi, X), set_obs(V, X, St0, St).
supp_apply(eta(Lo, Hi), St0, St)    :- uniform(Lo, Hi, D), E is 0.84 - D, set_obs(eta_t, E, St0, St).
supp_apply(dtl(Lo, Hi), St0, St)    :- uniform(Lo, Hi, D), set_param(dtl, D, St0, St).
supp_apply(whirl, St0, St) :-
    uniform(2.5, 4.4, V), uniform(0.43, 0.47, F),
    set_obs(v_rms, V, St0, St1), set_obs(f_v, F, St1, St).
supp_apply(speed_border, St0, St) :-
    uniform(0.0055, 0.009, A), N is 3000 * (1 + A), set_obs(n_r, N, St0, St).
supp_apply(valve_border, St0, St) :-
    uniform(0.06, 0.09, A), random_member(Sg, [1, -1]), R is Sg * A,
    set_param(xv, resid(R), St0, St).

%  ------------------------------------------------------------ coupling

couple(R, st(Obs0, Flags, p(L, Rp1, DTl, Xv)), st(Obs, Flags, p(L, Rp1, DTl, Xv))) :-
    couple_values(Obs0, L, Rp1, DTl, Xv, R, Obs).

%! couple_values(+Obs0, +Lambda, +Rp1, +DTl, +Xv, +Regime, -Obs) is det.
%  Dictionary 7 step 3.
couple_values(Obs0, L, Rp1, DTl, Xv, R, Obs) :-
    M is 24 * L,
    P1 is 1.75 * M * (1 + Rp1),
    reference_at(L, dp_v, Dp),
    valve_opening(Xv, L, Dp, XvV),
    memberchk(p_ex=Pex, Obs0),
    (   sat_low_pressure(Pex, Ts, _, _, _, _) -> true ; Ts is 41.51 ),
    random(U1), Tex is Ts + 2 * U1,
    memberchk(t_l_in=Ti, Obs0), To is Ti + DTl,
    memberchk(n_r=N, Obs0), Eg is 100 * (N - 3000) / 3000,
    memberchk(v_rms=V, Obs0),
    shaft_power(R, Obs0, M, L, Psh),
    append(Obs0, [m_s=M, p_1=P1, dp_v=Dp, x_v=XvV, t_ex=Tex, t_l_out=To, e_g=Eg,
                  v_rms_2=V, p_sh=Psh], Obs).

valve_opening(value(X), _, _, X).
valve_opening(ref, L, _, X) :-
    reference_at(L, x_v, X).
valve_opening(resid(R), L, Dp, X) :-
    Need is (1 + R) * L / sqrt(Dp / 2.5),
    findall(P-C, valve_cv(P, C), Pairs),
    (   inverse_interp_pairs(Pairs, Need, Phi)
    ->  X is 100 * Phi
    ;   Need2 is (1 - R) * L / sqrt(Dp / 2.5),       % infeasible side: mirror the residual
        inverse_interp_pairs(Pairs, Need2, Phi2),
        X is 100 * Phi2
    ).

shaft_power(R, Obs, M, L, P) :-
    (   steady_regime(R)
    ->  memberchk(p_in=Pin, Obs), memberchk(t_in=Tin, Obs),
        memberchk(p_ex=Pex, Obs), memberchk(eta_t=Eta, Obs),
        Pm is Pin / 10,
        (   superheated(Pm, Tin, H, S),
            isentropic_exhaust_enthalpy(S, Pex, Hs, _)
        ->  P is 0.97 * M * Eta * (H - Hs) / 1000
        ;   P is 24.28 * L                           % outside the steam tables: rated scaling
        )
    ;   random(U), P is 24.28 * 0.05 * U
    ).

%  ------------------------------------------------------------ noise, breaks, missingness

%! noise(+Model, +SigmaPct, +Nominal, +St0, -St) is det.
%  Box-Muller Gaussian noise on
%  every observed variable. Model tolerance (dictionary 8.17, the data files):
%  standard deviation (SigmaPct / 100) x 10 x H_V, H_V the half-width of the
%  variable's normal band. Model spec_reference (SPEC 5.2, review only):
%  standard deviation (SigmaPct / 100) x abs(Ref), Ref the nominal value.
noise(Model, Sigma, Nominal, st(Obs0, F, P), st(Obs, F, P)) :-
    (   Sigma =:= 0
    ->  Obs = Obs0
    ;   maplist(add_noise(Model, Sigma, Nominal), Obs0, Obs)
    ).

add_noise(Model, Sigma, Nominal, V=X0, V=X) :-
    (   memberchk(V=Ref, Nominal) -> true ; Ref = X0 ),
    half_band(V, Ref, H),
    gauss(Z),
    (   Model == tolerance
    ->  X1 is X0 + Z * 10 * H * Sigma / 100        % unchanged expression (bit-identical data)
    ;   Model == spec_reference
    ->  X1 is X0 + Z * abs(Ref) * Sigma / 100
    ;   domain_error(noise_model, Model)
    ),
    (   memberchk(V, [v_rms, v_rms_2, a_rms, w_oil, sigma_n, m_s, p_sh, f_v]) -> X is max(0.0, X1) ; X = X1 ).

%! gauss(-Z) is det.
%  Standard normal deviate by the Box-Muller method.
gauss(Z) :-
    random(U1), random(U2),
    Z is sqrt(-2 * log(U1)) * cos(2 * pi * U2).

apply_break(_, none, St, St).
apply_break(R, break(M), St0, St) :- sensor_break(M, R, St0, St).
apply_break(R, conflict(B), St0, St) :- conflict_break(B, R, St0, St).

%! sensor_break(+Mechanism, +Regime, +St0, -St) is det.
%  The deliberate sensor fault of an instrument mechanism (dictionary 8.14).
sensor_break(m_fi_disagree, _, St0, St) :- break_v2(St0, St).
sensor_break(m_fi_power, _, St0, St) :- break_psh(St0, St).
sensor_break(m_fi_range, _, St0, St) :-
    findall(V, core_variable(V), Vs), random_member(V, Vs),
    physical_range(V, Lo, Hi), W is Hi - Lo,
    uniform(0.1, 0.5, A), random_member(Side, [high, low]),
    ( Side == high -> X is Hi + A * W ; X is Lo - A * W ),
    set_obs(V, X, St0, St).
sensor_break(m_fi_frozen, _, St0, St) :-
    findall(V, core_variable(V), Vs), random_member(V, Vs),
    set_flag(frozen_vars, [V], St0, St).

%! conflict_break(+Break, +Regime, +St0, -St) is det.
%  The deliberate break of a coupled relation in a conflicting case (8.14).
conflict_break(v_rms_2, _, St0, St) :- break_v2(St0, St).
conflict_break(oil_drain, _, St0, St) :-
    St0 = st(Obs, _, _), memberchk(t_l_in=Ti, Obs),
    uniform(4, 10, D), To is Ti - D, set_obs(t_l_out, To, St0, St).
conflict_break(p_sh, _, St0, St) :- break_psh(St0, St).

break_v2(St0, St) :-
    St0 = st(Obs, _, _), memberchk(v_rms=V, Obs),
    uniform(0.35, 0.9, K), random_member(Sg, [1, -1]),
    V2 is max(0.0, V * (1 + Sg * K)), set_obs(v_rms_2, V2, St0, St).
break_psh(St0, St) :-
    St0 = st(Obs, _, _), memberchk(p_sh=P, Obs),
    uniform(0.10, 0.25, K), random_member(Sg, [1, -1]),
    P2 is P * (1 + Sg * K), set_obs(p_sh, P2, St0, St).

apply_hide(none, St, St).
apply_hide(hide(Vars, Flags), st(Obs0, F0, P), st(Obs, F, P)) :-
    exclude([V=_]>>memberchk(V, Vars), Obs0, Obs),
    exclude([N=_]>>memberchk(N, Flags), F0, F).

apply_missing(none, St, St, []).
apply_missing(missing(K), st(Obs0, F, P), st(Obs, F, P), Missing) :-
    findall(V, core_variable(V), Vs),
    random_permutation(Vs, Perm),
    length(M0, K), append(M0, _, Perm),
    msort(M0, Missing),
    exclude([V=_]>>memberchk(V, Missing), Obs0, Obs).

%  ------------------------------------------------------------ helpers

uniform(Lo, Hi, X) :-
    random(U),
    X is Lo + (Hi - Lo) * U.

set_obs(V, X, st(Obs0, F, P), st(Obs, F, P)) :-
    (   selectchk(V=_, Obs0, Rest) -> true ; Rest = Obs0 ),
    append(Rest, [V=X], Obs).

set_flag(N, X, st(O, F0, P), st(O, F, P)) :-
    (   selectchk(N=_, F0, Rest) -> true ; Rest = F0 ),
    append(Rest, [N=X], F).

set_param(xv, X, st(O, F, p(L, R, D, _)), st(O, F, p(L, R, D, X))).
set_param(rp1, X, st(O, F, p(L, _, D, Xv)), st(O, F, p(L, X, D, Xv))).
set_param(dtl, X, st(O, F, p(L, R, _, Xv)), st(O, F, p(L, R, X, Xv))).

%! half_band(+Var, +Ref, -H) is det.
%  H_V of dictionary 8.17.
half_band(V, Ref, H) :-
    (   half_abs(V, H0) -> H = H0 ; half_rel(V, F), H is F * abs(Ref) ).

half_abs(p_in, 3).    half_abs(t_in, 10).   half_abs(p_ex, 2).    half_abs(t_ex, 4.5).
half_abs(n_r, 15).    half_abs(p_o, 0.2).   half_abs(t_b, 10).    half_abs(t_l_in, 5).
half_abs(t_l_out, 5). half_abs(e_g, 0.5).   half_abs(sigma_n, 2). half_abs(v_rms, 0.5).
half_abs(v_rms_2, 0.5). half_abs(a_rms, 6). half_abs(f_v, 0.1).   half_abs(eta_t, 0.01).
half_abs(dt_case, 15). half_abs(z_ax, 0.2). half_abs(w_oil, 60).  half_abs(p_gl, 10).
half_rel(p_1, 0.02).  half_rel(m_s, 0.02).  half_rel(p_sh, 0.04). half_rel(dp_v, 0.05).
half_rel(x_v, 0.05).
