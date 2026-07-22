/*  connectome-cerebellum — region_stratum (ordinal 9 -> pack layer 4): THE CEREBELLAR CIRCUIT.

    The supervised error-correction region's heart: the cerebellar cortical circuit,
    at the region stratum (Causalontology ordinal 9). Under the Wave 3 verdict's rule
    it is one pack per stratum on the OUTSIDE, and one construct per module on the
    INSIDE: the circuit's machinery is FOUR independently testable internal sub-modules —
      - PREDICT  (region_stratum_predict/3): the Purkinje-cell forward model — the
                 prediction is the sum of the weights on the parallel fibers the input
                 activates (the granule expansion, read downward from the cellular
                 stratum).
      - COMPARE  (region_stratum_compare/3): the error is the taught target (the
                 climbing-fiber teaching signal) minus the prediction.
      - ADJUST   (region_stratum_adjust/3): the supervised (error-driven) correction —
                 a bounded delta-rule weight change (cerebellar long-term depression),
                 clamped to the allowable range, or an explicit no_adjustment within
                 tolerance. DYNAMICS, kept native (a rate law, never a CRO).
      - TIMING   (region_stratum_timing/2): the cerebellum's signature — WHEN. Timing
                 is represented HONESTLY as a discrete ordinal tick (data), because
                 PrologAI has no scheduled/temporal construct to ENACT a correction at
                 a wall-clock time. That wall is the region's headline finding (see the
                 CEREBELLUM Ledger; a second sighting of HIPPO-2).

    THE SAFETY PROPERTY: NO ILLEGAL CORRECTION. The committed correction must be a
    member of the ALLOWABLE ADJUSTMENT SET — a bounded range — or the explicit
    no_adjustment. The region commits ONE correction per step, and the allowable set is
    a COMPUTED RANGE, not a list. So region_stratum_commit_correction/2 DECLARES the
    membership contract in its ACCESSOR form (a membership-test goal, N11 — the range is
    never materialised) AND in ONCE mode (Wave 8 Part One — the committed single answer
    is guarded, not every candidate). Nothing is hand-rolled.

    THE CORRECTION LOOP is a real reentrant loop — predict, compare, adjust, apply,
    predict again — settling toward the taught target, coordinated through the Lattice
    (stigmergy plus notification, zero actor-to-actor references, no busy-poll). The
    error decreases MONOTONICALLY; the loop converges (within tolerance), bounded-stops
    (reaches its correction bound, a legal "not fully corrected"), or — never — hangs.

    Its STRUCTURE is grounded in Causalontology 3.0.0. It imports the cellular neurons
    (Layer 2, for the granule expansion), the synaptic write (Layer 3, for applying the
    correction), and the macromolecular cascade (Layer 1, for the cross-stratal
    consolidation grounding) — all DOWNWARD edges — plus the minting vocabulary, the
    Lattice, and PrologAI's membership_contract construct. Its layer(4), matching ordinal
    9 as the coarsest stratum the region touches, passes the layer rule and the N6 binding.
*/

% Declare the module: the reentrant correction tick, the four sub-modules, the committed correction, and the structure accessors.
:- module(region_stratum, [
    % region_stratum_predict/3: the forward model — the prediction for an input given the weights.
    region_stratum_predict/3,
    % region_stratum_compare/3: the error — the taught target minus the prediction.
    region_stratum_compare/3,
    % region_stratum_adjust/3: the native supervised correction — a bounded delta, or no_adjustment.
    region_stratum_adjust/3,
    % region_stratum_allowable_adjustment/1: the membership-TEST goal — a bounded range, never materialised.
    region_stratum_allowable_adjustment/1,
    % region_stratum_commit_correction/2: the guarded commit — the committed correction is a member of the allowable set (once mode).
    region_stratum_commit_correction/2,
    % region_stratum_timing/2: the timing sub-module — a discrete ordinal tick for a correction iteration (data-only).
    region_stratum_timing/2,
    % region_stratum_apply/4: apply a committed correction to the active weights (via the synaptic write).
    region_stratum_apply/4,
    % region_stratum_correct_tick/1: the reentrant correction actor — one predict/compare/adjust step via the Lattice.
    region_stratum_correct_tick/1,
    % region_stratum_run_correction/3: drive the reentrant correction loop for one episode and read its outcome.
    region_stratum_run_correction/3,
    % region_stratum_correction_occurrent/1: the correction occurrent (cross-stratal CRO effect endpoint).
    region_stratum_correction_occurrent/1,
    % region_stratum_stratum/1: the region stratum record (its ordinal is read by the skip check).
    region_stratum_stratum/1,
    % region_stratum_consolidation_cro/1: the cross-stratal consolidation CRO (macromolecular -> region, skips:true).
    region_stratum_consolidation_cro/1,
    % region_stratum_skip_check/2: the skip classification of the cross-stratal consolidation CRO.
    region_stratum_skip_check/2,
    % region_stratum_signed_assertion/1: the Ed25519-signed provenance over the consolidation CRO.
    region_stratum_signed_assertion/1,
    % region_stratum_records/1: the labelled list of this stratum's thirteen structure records.
    region_stratum_records/1
]).

% Import the shared minting vocabulary (Layer 0).
:- use_module(library(causal_grounding)).
% Import the Lattice substrate (Layer 0) for the reentrant correction loop.
:- use_module(library(neural_lattice)).
% Import the cellular neurons (Layer 2) for the granule expansion the prediction reads.
:- use_module(library(cellular_stratum)).
% Import the synaptic write (Layer 3) for applying the committed correction, and the plasticity occurrent the input port names.
:- use_module(library(synaptic_stratum)).
% Import the macromolecular cascade (Layer 1) for the durable-depression occurrent the cross-stratal CRO names.
:- use_module(library(macromolecular_stratum)).
% Import PrologAI's Causalontology engine (external) for the skip classification.
:- use_module(library(causal_core)).
% Import PrologAI's MEMBERSHIP CONTRACT construct (N8/N11/N14, external) — the committed correction DECLARES it.
:- use_module(library(membership_contract)).
% Import PrologAI's Lattice directly for the reentrant loop's cue post and BOUNDED result await.
:- use_module(library(lattice), [lattice_put/4, lattice_await/5, lattice_take/4]).
% Import list utilities for the weight vector operations.
:- use_module(library(lists)).

% ---------------------------------------------------------------------------
% The native constants of the supervised correction (kept native — rate laws, not CROs).
% ---------------------------------------------------------------------------

% The learning rate: the fraction of the error corrected per step (0 < rate < 2 for the delta rule to converge).
region_stratum_learning_rate(0.5).
% The bound on a single committed correction — the edge of the ALLOWABLE ADJUSTMENT SET.
region_stratum_max_adjust(2.0).
% The error tolerance at or below which the region declares the prediction corrected (no further adjustment).
region_stratum_tolerance(0.1).
% The maximum number of correction passes before an explicit bounded-stop (a legal "not fully corrected").
region_stratum_settling_bound(8).

% ---------------------------------------------------------------------------
% PREDICT / COMPARE / ADJUST / TIMING — the four sub-modules.
% ---------------------------------------------------------------------------

% -- region_stratum_predict(+Input, +Weights, -Prediction): the forward model's prediction for an input.
% The prediction is the sum of the weights on the parallel fibers the input activates (the granule expansion).
region_stratum_predict(Input, Weights, Prediction) :-
    % Expand the input into its sparse parallel-fiber code (a downward call to the cellular stratum).
    cellular_stratum_granule_expand(Input, Code),
    % Sum the weight on each active fiber (a fiber with no recorded weight contributes zero).
    foldl(region_stratum_add_weight(Weights), Code, 0, Prediction).

% -- region_stratum_add_weight(+Weights, +Index, +Acc, -Acc1): add one active fiber's weight to the running sum.
region_stratum_add_weight(Weights, Index, Acc, Acc1) :-
    % Read the fiber's weight, defaulting to zero when it has never been corrected.
    ( memberchk(w(Index, W), Weights) -> true ; W = 0 ),
    % Accumulate it.
    Acc1 is Acc + W.

% -- region_stratum_compare(+Prediction, +Target, -Error): the taught error (target minus prediction).
region_stratum_compare(Prediction, Target, Error) :-
    % The error is how far the prediction falls short of the climbing-fiber teaching target.
    Error is Target - Prediction.

% -- region_stratum_adjust(+Error, +Input, -Correction): the native supervised correction for one step.
% Within tolerance, no adjustment; otherwise a bounded delta-rule step (long-term depression), CLAMPED to the
% allowable range. This is the value the region will COMMIT; the contract, not this predicate, is the safety net.
region_stratum_adjust(Error, _Input, no_adjustment) :-
    % An error within tolerance needs no correction.
    region_stratum_tolerance(Tol),
    abs(Error) =< Tol,
    !.
region_stratum_adjust(Error, Input, Correction) :-
    % Count the active parallel fibers so the per-fiber step moves the prediction by learning_rate * error.
    cellular_stratum_granule_expand(Input, Code),
    length(Code, N),
    % The raw per-fiber delta is the learning rate times the error, shared across the active fibers.
    region_stratum_learning_rate(Lr),
    Raw is Lr * Error / N,
    % Clamp the delta into the allowable adjustment range so the committed correction is always in-range.
    region_stratum_max_adjust(Max),
    ( Raw > Max
    ->  Correction = Max
    ; Raw < -Max
    ->  Correction is -Max
    ;   Correction = Raw ).

% -- region_stratum_allowable_adjustment(+Correction): the membership-TEST goal for the committed correction.
% Succeeds when Correction is a number within the allowable +/- bound. It is a COMPUTED RANGE, never a list, so
% the accessor form checks membership against this goal WITHOUT materialising any set.
region_stratum_allowable_adjustment(Correction) :-
    % The correction must be a number within the allowable bound.
    number(Correction),
    region_stratum_max_adjust(Max),
    Correction >= -Max,
    Correction =< Max.

% -- region_stratum_commit_correction(+Proposed, -Committed): the guarded commit of one correction.
% Deliberately thin: it returns the proposed correction, and the DECLARED membership contract (below) is what
% refuses an out-of-range one. The region commits ONE correction per step, so the contract is in ONCE mode.
region_stratum_commit_correction(Proposed, Proposed).
% DECLARE THE MEMBERSHIP CONTRACT: argument 2 (the committed correction) must satisfy the allowable-adjustment
% test goal (a bounded range, never materialised — the N11 accessor form), or be the explicit no_adjustment, and
% it is checked on the COMMITTED single answer, deterministically (ONCE mode, Wave 8 Part One). Nothing hand-rolled.
:- membership_contract_enforce_goal(region_stratum_commit_correction/2, 2,
        region_stratum_allowable_adjustment, no_adjustment, once).

% -- region_stratum_timing(+Iteration, -Tick): the timing sub-module — the WHEN of a correction, as a tick.
% Timing is represented HONESTLY as a discrete ordinal tick equal to the iteration. PrologAI has no scheduled or
% temporal construct to ENACT a correction at a wall-clock time (a second sighting of HIPPO-2, recorded in the
% Ledger), so the WHEN is DATA — a tick on the record — not an enacted schedule.
region_stratum_timing(Iteration, tick(Iteration)).

% -- region_stratum_apply(+Input, +Weights, +Correction, -Weights1): apply a committed correction to the active weights.
% The explicit no_adjustment leaves the weights untouched; a numeric correction shifts each active fiber's weight by
% it, through the synaptic write (a downward call). The prediction for this input then moves toward the target.
region_stratum_apply(_Input, Weights, no_adjustment, Weights) :-
    % No adjustment writes nothing.
    !.
region_stratum_apply(Input, Weights, Correction, Weights1) :-
    % A numeric correction is applied to each active parallel fiber.
    number(Correction),
    cellular_stratum_granule_expand(Input, Code),
    foldl(region_stratum_bump_weight(Correction), Code, Weights, Weights1).

% -- region_stratum_bump_weight(+Correction, +Index, +WeightsIn, -WeightsOut): correct one active fiber's weight.
region_stratum_bump_weight(Correction, Index, WeightsIn, WeightsOut) :-
    % Read the fiber's current weight (zero if never corrected), removing any existing entry.
    ( select(w(Index, W0), WeightsIn, Rest) -> true ; W0 = 0, Rest = WeightsIn ),
    % Apply the committed correction through the synaptic plasticity write (a downward call).
    synaptic_stratum_apply_correction(W0, Correction, W1),
    % Store the corrected weight.
    WeightsOut = [w(Index, W1)|Rest].

% ---------------------------------------------------------------------------
% THE CORRECTION LOOP — the reentrant runtime actor, closed with the Lattice hybrid.
% ---------------------------------------------------------------------------

% -- region_stratum_correct_tick(+Nexus): one correction pass, coordinated through the Lattice.
% Awaits the numbered settle cue (phase 1), does ONE predict/compare/adjust/apply step, and either POSTS THE NEXT
% SETTLE CUE (reentry through the Lattice) or posts the result (phase 2). The error decreases MONOTONICALLY.
region_stratum_correct_tick(Nexus) :-
    % Block with no busy-poll until the settle cue (phase 1) exists, then take it.
    neural_lattice_await_cue(Nexus, 1, State0),
    % Read the input, the taught target, the current weights, the pass counter, and the token.
    get_dict(input, State0, Input),
    get_dict(target, State0, Target),
    get_dict(weights, State0, Weights),
    get_dict(iter, State0, Iter0),
    get_dict(token, State0, Token0),
    % PREDICT and COMPARE.
    region_stratum_predict(Input, Weights, Prediction),
    region_stratum_compare(Prediction, Target, Error),
    % Advance the token by one for this correction hop.
    Token is Token0 + 1,
    % Record and print the correction hop; the beat arrived VIA the Lattice.
    neural_lattice_hop(lattice, cerebellar_correction, Token),
    % Read the tolerance and the settling bound.
    region_stratum_tolerance(Tol),
    region_stratum_settling_bound(Bound),
    % Route on the error.
    AbsError is abs(Error),
    ( AbsError =< Tol
    % Converged: the prediction is corrected to within tolerance.
    ->  format(string(L1), "cerebellum: CONVERGED after ~w corrections — prediction ~3f, error ~3f (within tolerance)", [Iter0, Prediction, Error]),
        neural_lattice_narrate('      ', L1),
        State1 = State0.put(_{result: converged(Prediction, Error, Iter0), token: Token}),
        neural_lattice_post_cue(Nexus, 2, State1)
    ; Iter0 >= Bound
    % Bounded-stop: reached the correction bound with the error still above tolerance — a legal "not fully corrected".
    ->  format(string(L2), "cerebellum: BOUNDED-STOP at ~w corrections — prediction ~3f, error ~3f (not fully corrected, not a hang)", [Iter0, Prediction, Error]),
        neural_lattice_narrate('      ', L2),
        State1 = State0.put(_{result: bounded_stop(Prediction, Error, Iter0), token: Token}),
        neural_lattice_post_cue(Nexus, 2, State1)
    ;   % One correction step: adjust, COMMIT (guarded), apply, tick, and RE-ENTER via the Lattice.
        region_stratum_adjust(Error, Input, Delta),
        region_stratum_commit_correction(Delta, Committed),
        region_stratum_apply(Input, Weights, Committed, Weights1),
        Iter1 is Iter0 + 1,
        region_stratum_timing(Iter1, Tick),
        format(string(L3), "cerebellum: correction ~w at ~w — prediction ~3f, error ~3f, committed delta ~w (a member of the allowable set)", [Iter1, Tick, Prediction, Error, Committed]),
        neural_lattice_narrate('      ', L3),
        State1 = State0.put(_{weights: Weights1, iter: Iter1, tick: Tick, token: Token}),
        neural_lattice_post_cue(Nexus, 1, State1)
    ).

% -- region_stratum_run_correction(+Nexus, +Seed, -Result): post the settle cue, await the settled result.
% Blocks (BOUNDED) for the phase-2 result — converged(...), bounded_stop(...) — so a hang FAILS rather than blocks.
region_stratum_run_correction(Nexus, Seed, Result) :-
    % Post the initial settle cue (phase 1) — the input and taught target enter the correction loop.
    neural_lattice_post_cue(Nexus, 1, Seed),
    % Block (BOUNDED, 30 s) for the phase-2 result; on timeout this FAILS (a hang the runner reports).
    lattice_await(Nexus, phase_2, 30, _, _),
    % Consume exactly one phase-2 result cue.
    lattice_take(Nexus, phase_2, [Done], _),
    % Read the correction result the tick posted.
    get_dict(result, Done, Result).

% ---------------------------------------------------------------------------
% The structure records (co-located with the runtime, the verdict's stratum-primary stance).
% ---------------------------------------------------------------------------

% -- region_stratum_stratum(-Out): the brain-region stratum record (ordinal 9).
region_stratum_stratum(Out) :-
    % Mint the region stratum with the anatomy's fields (the shared neuroendocrine ladder).
    cm_stratum("region", "neuroendocrine", 9, "brain_region", ["systems_neuroscience"], Out).

% -- region_stratum_cortex_continuant(-Out): the cerebellar cortex bearer (the correction circuit).
region_stratum_cortex_continuant(Out) :-
    % Mint the cerebellar cortex continuant (the physical bearer of predict -> compare -> adjust).
    cm_cnt("cerebellar_cortex", "object", Out).

% -- region_stratum_prediction_occurrent(-Out): the prediction process, at the region stratum.
region_stratum_prediction_occurrent(Out) :-
    % Read this pack's own stratum id.
    region_stratum_stratum(SRegion),
    % Mint the prediction occurrent (the Purkinje forward-model computation).
    cm_occ("prediction", "process", SRegion.id, Out).

% -- region_stratum_error_occurrent(-Out): the error-comparison process, at the region stratum.
region_stratum_error_occurrent(Out) :-
    % Read this pack's own stratum id.
    region_stratum_stratum(SRegion),
    % Mint the error-comparison occurrent (target minus prediction, the taught error).
    cm_occ("error_comparison", "process", SRegion.id, Out).

% -- region_stratum_correction_occurrent(-Out): the correction event, at the region stratum.
region_stratum_correction_occurrent(Out) :-
    % Read this pack's own stratum id.
    region_stratum_stratum(SRegion),
    % Mint the correction occurrent (the committed, membership-checked weight change).
    cm_occ("correction", "event", SRegion.id, Out).

% -- region_stratum_timing_occurrent(-Out): the timing process, at the region stratum.
region_stratum_timing_occurrent(Out) :-
    % Read this pack's own stratum id.
    region_stratum_stratum(SRegion),
    % Mint the timing occurrent (the WHEN of a correction — represented as data, a discrete tick).
    cm_occ("correction_timing", "process", SRegion.id, Out).

% -- region_stratum_correction_realizable(-Out): the error-correction disposition of the cerebellar cortex.
region_stratum_correction_realizable(Out) :-
    % Read the cortex bearer id.
    region_stratum_cortex_continuant(CCortex),
    % Mint the error-correction disposition it bears.
    cm_rlz(CCortex.id, "disposition", "error_correction", Out).

% -- region_stratum_teaching_input_port(-Out): the teaching input, accepting the granule expansion and the synaptic write.
region_stratum_teaching_input_port(Out) :-
    % The bearer is the cerebellar cortex.
    region_stratum_cortex_continuant(CCortex),
    % The port accepts the granule expansion (a downward reference to cellular_stratum).
    cellular_stratum_expansion_occurrent(OExpand),
    % It also accepts the synaptic plasticity write (a downward reference to synaptic_stratum).
    synaptic_stratum_plasticity_occurrent(OPlast),
    % Mint the input port accepting both the expanded input and the plasticity write (input meets teaching signal).
    cm_port(CCortex.id, "teaching_input", "in", [OExpand.id, OPlast.id], Out).

% -- region_stratum_correction_output_port(-Out): the committed-correction output port.
region_stratum_correction_output_port(Out) :-
    % The bearer is the cerebellar cortex.
    region_stratum_cortex_continuant(CCortex),
    % The port emits the correction occurrent.
    region_stratum_correction_occurrent(OCorrect),
    % Mint the output port.
    cm_port(CCortex.id, "correction_output", "out", [OCorrect.id], Out).

% -- region_stratum_correction_cro(-Out): the region-internal correction CRO (error -> correction), timing carried as data.
region_stratum_correction_cro(Out) :-
    % The cause is the error-comparison occurrent.
    region_stratum_error_occurrent(OError),
    % The effect is the correction occurrent (both at the region stratum — no cross-stratal span).
    region_stratum_correction_occurrent(OCorrect),
    % Mint the correction CRO. Its temporal field carries the WHEN as DATA. TWO honest limits, both in the Ledger:
    % (1) the Causalontology temporal 'unit' enum is WALL-CLOCK ONLY (no ordinal/tick unit), so the region's tick-
    % based timing is forced to "seconds" here — a distortion; the runtime keeps the ordinal tick(N) in
    % region_stratum_timing/2. (2) Nothing ENACTS this window — there is no scheduled/temporal construct (HIPPO-2).
    cm_cro([OError.id], [OCorrect.id],
           [modality-"sufficient", temporal-_{minimum_delay:0, maximum_delay:1, unit:"seconds"}],
           Out).

% -- region_stratum_correction_conduit(-Out): the COMPUTATIONAL correction pathway (transform = the correction CRO).
region_stratum_correction_conduit(Out) :-
    % The from-port is the teaching input.
    region_stratum_teaching_input_port(PIn),
    % The to-port is the correction output.
    region_stratum_correction_output_port(POut),
    % The carried occurrent is the correction.
    region_stratum_correction_occurrent(OCorrect),
    % The transform is the correction CRO — asserting the conduit computes (it corrects, a wire cannot).
    region_stratum_correction_cro(CroCorrect),
    % Mint the computational conduit.
    cm_conduit(PIn.id, POut.id, [OCorrect.id], "correction_pathway", CroCorrect.id, Out).

% -- region_stratum_consolidation_cro(-Out): the CROSS-STRATAL consolidation CRO (macromolecular durable -> region correction, skips:true).
region_stratum_consolidation_cro(Out) :-
    % The cause is the macromolecular durable-depression occurrent (ordinal 4) — a downward reference to macromolecular_stratum.
    macromolecular_stratum_durable_occurrent(ODurable),
    % The effect is this region's correction occurrent (ordinal 9) — durable depression makes a correction last.
    region_stratum_correction_occurrent(OCorrect),
    % Mint the CRO flagged skips:true — this cut jumps macromolecular 4 -> region 9 without modeling the intervening pathway.
    cm_cro([ODurable.id], [OCorrect.id], [skips-true], Out).

% -- region_stratum_signed_assertion(-Signed): an Ed25519-signed provenance over the consolidation CRO.
region_stratum_signed_assertion(Signed) :-
    % Read the consolidation CRO's content-addressed id.
    region_stratum_consolidation_cro(CroCons),
    % Mint and sign the provenance assertion over that id.
    cm_signed_assertion_over(CroCons.id, Signed).

% -- region_stratum_skip_check(-Class, -Gaps): classify the cross-stratal consolidation CRO and read its skip-gaps.
region_stratum_skip_check(Class, Gaps) :-
    % Mint the consolidation CRO and its two endpoint occurrents.
    region_stratum_consolidation_cro(CroCons),
    macromolecular_stratum_durable_occurrent(ODurable),
    region_stratum_correction_occurrent(OCorrect),
    % Mint the two strata the CRO spans (this region's, and the imported macromolecular).
    region_stratum_stratum(SRegion),
    macromolecular_stratum_stratum(SMacro),
    % Build the occurrent and stratum maps the classifier needs.
    cm_map_of([ODurable, OCorrect], OccMap),
    cm_map_of([SRegion, SMacro], StratumMap),
    % Classify the cross-stratal relation (expected: skipping).
    causal_core_classify(CroCons, OccMap, StratumMap, Class),
    % Read the skip-gaps (expected: none — skips:true makes the absent mechanism a positive finding).
    causal_core_skip_gaps(CroCons, Class, Gaps).

% -- region_stratum_records(-Records): this stratum's thirteen structure records.
region_stratum_records(Records) :-
    % Mint the stratum, the bearer, and the four occurrents.
    region_stratum_stratum(SRegion),
    region_stratum_cortex_continuant(CCortex),
    region_stratum_prediction_occurrent(OPred),
    region_stratum_error_occurrent(OError),
    region_stratum_correction_occurrent(OCorrect),
    region_stratum_timing_occurrent(OTiming),
    % Mint the realizable, the two ports, the correction CRO, and the correction conduit.
    region_stratum_correction_realizable(RCorrect),
    region_stratum_teaching_input_port(PIn),
    region_stratum_correction_output_port(POut),
    region_stratum_correction_cro(CroCorrect),
    region_stratum_correction_conduit(KCorrect),
    % Mint the cross-stratal consolidation CRO and the signed provenance over it.
    region_stratum_consolidation_cro(CroCons),
    region_stratum_signed_assertion(Signed),
    % Assemble the labelled record list.
    Records = [
        record(stratum_region,               stratum,                SRegion),
        record(continuant_cerebellar_cortex,  continuant,             CCortex),
        record(occurrent_prediction,          occurrent,              OPred),
        record(occurrent_error_comparison,    occurrent,              OError),
        record(occurrent_correction,          occurrent,              OCorrect),
        record(occurrent_correction_timing,   occurrent,              OTiming),
        record(realizable_error_correction,   realizable,             RCorrect),
        record(port_teaching_input,           port,                   PIn),
        record(port_correction_output,        port,                   POut),
        record(cro_correction,                causal_relation_object, CroCorrect),
        record(conduit_correction,            conduit,                KCorrect),
        record(cro_cross_stratal_consolidation, causal_relation_object, CroCons),
        record(assertion_correction_provenance, assertion,            Signed)
    ].
