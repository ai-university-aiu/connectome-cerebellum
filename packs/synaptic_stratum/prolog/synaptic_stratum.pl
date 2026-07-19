/*  connectome-cerebellum — synaptic_stratum (ordinal 7 -> pack layer 3): THE PLASTICITY WRITE.

    THE SYNAPSE WHERE THE TEACHING SIGNAL MEETS THE PREDICTION, at the synaptic
    stratum (Causalontology ordinal 7). Under the Wave 3 verdict's rule (one pack
    per stratum on the OUTSIDE, one construct per module on the INSIDE) this pack IS
    the synaptic stratum. Its ONE construct is the SUPERVISED PLASTICITY WRITE: the
    parallel-fiber-to-Purkinje synapse whose weight is adjusted by the committed
    correction, gated by the climbing-fiber teaching signal — cerebellar long-term
    depression. That is DYNAMICS, kept native (a weight-update rule, never a
    causal_relation_object, per the grounding rule) — a single sub-module,
    synaptic_stratum_apply_correction/3.

    Its STRUCTURE is grounded in Causalontology 2.0.0: the synaptic stratum record,
    the parallel-fiber synapse continuant that bears the plasticity, the climbing-
    fiber synapse continuant that delivers the teaching signal, the plasticity
    (weight-change) occurrent, and the plasticity disposition.

    THE PACK IS PURE — no runtime tick, no Lattice coordination. The write is a
    downward mechanism the region's adjust step invokes once a correction is
    committed. It imports the minting vocabulary (0) and nothing upward; its layer(3)
    matches ordinal 7, above the cellular neurons (ordinal 6) and below the region
    circuit (ordinal 9).
*/

% Declare the module: the native correction write, its occurrent (referenced by the region), and the structure accessors.
:- module(synaptic_stratum, [
    % synaptic_stratum_apply_correction/3: the native write — apply a committed correction to a synaptic weight.
    synaptic_stratum_apply_correction/3,
    % synaptic_stratum_plasticity_occurrent/1: the weight-change occurrent (the region's write-pathway endpoint).
    synaptic_stratum_plasticity_occurrent/1,
    % synaptic_stratum_stratum/1: the synaptic stratum record.
    synaptic_stratum_stratum/1,
    % synaptic_stratum_records/1: the labelled list of this stratum's five structure records.
    synaptic_stratum_records/1
]).

% Import the shared minting vocabulary (Layer 0).
:- use_module(library(causal_grounding)).

% ---------------------------------------------------------------------------
% The native dynamics (kept native per the grounding rule — a weight update, not a CRO).
% ---------------------------------------------------------------------------

% -- synaptic_stratum_apply_correction(+Weight0, +Correction, -Weight1): apply a committed correction to a weight.
% The parallel-fiber-Purkinje weight is shifted by the correction the region committed. The explicit no_adjustment
% leaves the weight untouched (the region may correct or leave the prediction unchanged), so a committed
% no-adjustment can never alter a synapse.
synaptic_stratum_apply_correction(Weight0, no_adjustment, Weight0) :-
    % The explicit no-adjustment writes nothing — the weight is unchanged.
    !.
synaptic_stratum_apply_correction(Weight0, Correction, Weight1) :-
    % A numeric correction shifts the weight by exactly that amount (the committed, membership-checked value).
    number(Correction),
    Weight1 is Weight0 + Correction.

% ---------------------------------------------------------------------------
% The structure records (co-located with the pack, the verdict's stratum-primary stance).
% ---------------------------------------------------------------------------

% -- synaptic_stratum_stratum(-Out): the synaptic stratum record (ordinal 7).
synaptic_stratum_stratum(Out) :-
    % Mint the synaptic stratum with the anatomy's fields (the shared neuroendocrine ladder).
    cm_stratum("synaptic", "neuroendocrine", 7, "synapse", ["synaptic_physiology"], Out).

% -- synaptic_stratum_parallel_fiber_continuant(-Out): the parallel-fiber synapse bearer (the adjusted synapse).
synaptic_stratum_parallel_fiber_continuant(Out) :-
    % Mint the parallel-fiber-Purkinje synapse continuant (the site of the correction).
    cm_cnt("parallel_fiber_synapse", "object", Out).

% -- synaptic_stratum_climbing_fiber_continuant(-Out): the climbing-fiber synapse bearer (the teaching signal).
synaptic_stratum_climbing_fiber_continuant(Out) :-
    % Mint the climbing-fiber synapse continuant (delivers the error/teaching signal to the Purkinje cell).
    cm_cnt("climbing_fiber_synapse", "object", Out).

% -- synaptic_stratum_plasticity_occurrent(-Out): the weight-change event, stamped at the synaptic stratum.
synaptic_stratum_plasticity_occurrent(Out) :-
    % Read this pack's own stratum id.
    synaptic_stratum_stratum(SSyn),
    % Mint the plasticity occurrent (the supervised weight change that writes a correction).
    cm_occ("supervised_plasticity", "state_change", SSyn.id, Out).

% -- synaptic_stratum_plasticity_realizable(-Out): the plasticity disposition of the parallel-fiber synapse.
synaptic_stratum_plasticity_realizable(Out) :-
    % Read the parallel-fiber synapse bearer id.
    synaptic_stratum_parallel_fiber_continuant(CParallel),
    % Mint the plasticity disposition it bears.
    cm_rlz(CParallel.id, "disposition", "supervised_plasticity", Out).

% -- synaptic_stratum_records(-Records): this stratum's five structure records.
synaptic_stratum_records(Records) :-
    % Mint the stratum, the two synapse bearers, the plasticity occurrent, and the plasticity disposition.
    synaptic_stratum_stratum(SSyn),
    synaptic_stratum_parallel_fiber_continuant(CParallel),
    synaptic_stratum_climbing_fiber_continuant(CClimbing),
    synaptic_stratum_plasticity_occurrent(OPlast),
    synaptic_stratum_plasticity_realizable(RPlast),
    % Assemble the labelled record list.
    Records = [
        record(stratum_synaptic,              stratum,     SSyn),
        record(continuant_parallel_fiber_synapse, continuant, CParallel),
        record(continuant_climbing_fiber_synapse, continuant, CClimbing),
        record(occurrent_supervised_plasticity, occurrent,  OPlast),
        record(realizable_supervised_plasticity, realizable, RPlast)
    ].
