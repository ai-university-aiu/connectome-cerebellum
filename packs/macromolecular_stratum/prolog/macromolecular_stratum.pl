/*  connectome-cerebellum — macromolecular_stratum (ordinal 4 -> pack layer 1): LONG-TERM DEPRESSION.

    THE MOLECULAR BASIS OF THE CORRECTION, at the macromolecular stratum
    (Causalontology ordinal 4). Under the Wave 3 verdict's rule (one pack per
    stratum on the OUTSIDE, one construct per module on the INSIDE) this pack IS
    the macromolecular stratum. Its ONE construct is the LONG-TERM-DEPRESSION (LTD)
    molecular cascade — the protein-kinase-C cascade that turns a labile parallel-
    fiber-to-Purkinje depression (the freshly computed weight change) into a durable
    one, so a learned correction persists. That is DYNAMICS, kept native (a rate
    law, never a causal_relation_object, per the grounding rule) — a single
    sub-module, macromolecular_stratum_ltd_consolidate/2.

    Its STRUCTURE is grounded in Causalontology 2.0.0: the macromolecular stratum
    record, the protein-kinase-C cascade continuant that bears the depression, the
    labile- and durable-depression state-change occurrents, the consolidation
    disposition, and the consolidation causal_relation_object (labile -> durable,
    both at the macromolecular stratum).

    THE PACK IS PURE — it has no runtime tick and never coordinates on the Lattice.
    Consolidation is a downward mechanism the region invokes after a correction is
    committed. It imports the minting vocabulary (0) and nothing upward; its layer(1)
    is the lowest stratum layer, matching ordinal 4 as the finest stratum the region
    touches (the N6 binding check confirms it).
*/

% Declare the module: the native LTD consolidation, the durability test, the durable occurrent, and the structure accessors.
:- module(macromolecular_stratum, [
    % macromolecular_stratum_ltd_consolidate/2: the native cascade — raise a depression's strength toward durable.
    macromolecular_stratum_ltd_consolidate/2,
    % macromolecular_stratum_is_durable/1: true when a depression has reached the durable threshold.
    macromolecular_stratum_is_durable/1,
    % macromolecular_stratum_durable_occurrent/1: the durable-depression occurrent (the region's cross-stratal CRO effect endpoint).
    macromolecular_stratum_durable_occurrent/1,
    % macromolecular_stratum_stratum/1: the macromolecular stratum record (its ordinal is read by the region's cross-stratal skip check).
    macromolecular_stratum_stratum/1,
    % macromolecular_stratum_records/1: the labelled list of this stratum's six structure records.
    macromolecular_stratum_records/1
]).

% Import the shared minting vocabulary (Layer 0).
:- use_module(library(causal_grounding)).

% ---------------------------------------------------------------------------
% The native dynamics (kept native per the grounding rule — no CRO for a rate law).
% ---------------------------------------------------------------------------

% The consolidation increment per cascade pass (the protein-kinase-C-driven step toward a durable depression).
macromolecular_stratum_consolidation_step(0.5).
% The strength at or above which a depression is considered durable (a lasting correction).
macromolecular_stratum_durable_threshold(0.9).

% -- macromolecular_stratum_ltd_consolidate(+Strength0, -Strength1): one consolidation pass on a depression's strength.
% Raises the strength toward 1.0 (durable). It changes only HOW DURABLE the depression is, never WHICH synapse
% it is (the correction's identity is preserved) — so consolidation cannot invent or move a correction.
macromolecular_stratum_ltd_consolidate(Strength0, Strength1) :-
    % Read the protein-kinase-C-driven consolidation increment.
    macromolecular_stratum_consolidation_step(Step),
    % Raise the strength by one step.
    Raised is Strength0 + Step,
    % Clamp to the [0.0, 1.0] durability range.
    ( Raised > 1.0 -> Strength1 = 1.0 ; Strength1 = Raised ).

% -- macromolecular_stratum_is_durable(+Strength): true when the depression has reached the durable threshold.
macromolecular_stratum_is_durable(Strength) :-
    % Read the durability threshold.
    macromolecular_stratum_durable_threshold(Threshold),
    % The depression is durable once its strength is at or above the threshold.
    Strength >= Threshold.

% ---------------------------------------------------------------------------
% The structure records (co-located with the pack, the verdict's stratum-primary stance).
% ---------------------------------------------------------------------------

% -- macromolecular_stratum_stratum(-Out): the macromolecular stratum record (ordinal 4).
macromolecular_stratum_stratum(Out) :-
    % Mint the macromolecular stratum with the anatomy's fields (the shared neuroendocrine ladder).
    cm_stratum("macromolecular", "neuroendocrine", 4, "macromolecule", ["molecular_neuroscience"], Out).

% -- macromolecular_stratum_cascade_continuant(-Out): the protein-kinase-C cascade bearer.
macromolecular_stratum_cascade_continuant(Out) :-
    % Mint the protein-kinase-C continuant (the molecular basis of cerebellar long-term depression).
    cm_cnt("protein_kinase_c_cascade", "object", Out).

% -- macromolecular_stratum_labile_occurrent(-Out): the labile-depression state, stamped at the macromolecular stratum.
macromolecular_stratum_labile_occurrent(Out) :-
    % Read this pack's own stratum id.
    macromolecular_stratum_stratum(SMacro),
    % Mint the labile-depression occurrent (the freshly written, not-yet-durable correction).
    cm_occ("labile_depression", "state_change", SMacro.id, Out).

% -- macromolecular_stratum_durable_occurrent(-Out): the durable-depression state, stamped at the macromolecular stratum.
macromolecular_stratum_durable_occurrent(Out) :-
    % Read this pack's own stratum id.
    macromolecular_stratum_stratum(SMacro),
    % Mint the durable-depression occurrent (the consolidated, lasting correction).
    cm_occ("durable_depression", "state_change", SMacro.id, Out).

% -- macromolecular_stratum_consolidation_realizable(-Out): the consolidation disposition of the cascade.
macromolecular_stratum_consolidation_realizable(Out) :-
    % Read the cascade bearer id.
    macromolecular_stratum_cascade_continuant(CCascade),
    % Mint the consolidation disposition it bears.
    cm_rlz(CCascade.id, "disposition", "depression_consolidation", Out).

% -- macromolecular_stratum_consolidation_cro(-Out): the consolidation CRO (labile -> durable, macromolecular-internal).
macromolecular_stratum_consolidation_cro(Out) :-
    % The cause is the labile-depression occurrent.
    macromolecular_stratum_labile_occurrent(OLabile),
    % The effect is the durable-depression occurrent (both at the macromolecular stratum — no cross-stratal span).
    macromolecular_stratum_durable_occurrent(ODurable),
    % Mint the consolidation CRO with its modality and a honestly-wide temporal window (consolidation is slow).
    cm_cro([OLabile.id], [ODurable.id],
           [modality-"sufficient", temporal-_{minimum_delay:1, maximum_delay:3600, unit:"seconds"}],
           Out).

% -- macromolecular_stratum_records(-Records): this stratum's six structure records.
macromolecular_stratum_records(Records) :-
    % Mint the stratum, the cascade bearer, and the two depression-state occurrents.
    macromolecular_stratum_stratum(SMacro),
    macromolecular_stratum_cascade_continuant(CCascade),
    macromolecular_stratum_labile_occurrent(OLabile),
    macromolecular_stratum_durable_occurrent(ODurable),
    % Mint the consolidation disposition and the consolidation CRO.
    macromolecular_stratum_consolidation_realizable(RCons),
    macromolecular_stratum_consolidation_cro(CroCons),
    % Assemble the labelled record list.
    Records = [
        record(stratum_macromolecular,          stratum,                SMacro),
        record(continuant_protein_kinase_c,     continuant,             CCascade),
        record(occurrent_labile_depression,     occurrent,              OLabile),
        record(occurrent_durable_depression,    occurrent,              ODurable),
        record(realizable_depression_consolidation, realizable,         RCons),
        record(cro_depression_consolidation,    causal_relation_object, CroCons)
    ].
