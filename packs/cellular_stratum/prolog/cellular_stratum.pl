/*  connectome-cerebellum — cellular_stratum (ordinal 6 -> pack layer 2): THE NEURONS.

    THE CELLS THAT CARRY PREDICTION, ERROR, AND OUTPUT, at the cellular stratum
    (Causalontology ordinal 6). This is the stratum the Wave 6 memory region
    DELIBERATELY LEFT EMPTY — the cerebellum occupies it, a useful contrast: the
    cerebellar computation is genuinely a cell-level story. Under the Wave 3
    verdict's rule (one pack per stratum on the OUTSIDE, one construct per module on
    the INSIDE) this pack IS the cellular stratum. Its ONE construct is GRANULE
    EXPANSION: the granule cells recode a low-dimensional input into a sparse, high-
    dimensional parallel-fiber code (the Marr-Albus expansion recoding), which the
    Purkinje cell reads to make its prediction. That is DYNAMICS, kept native (a
    deterministic recoding, never a causal_relation_object) — a single sub-module,
    cellular_stratum_granule_expand/2.

    Its STRUCTURE is grounded in Causalontology 2.0.0: the cellular stratum record,
    the granule cell, Purkinje cell, and deep-cerebellar-nucleus continuants that
    carry the input, the prediction/error, and the output, the expansion occurrent,
    and the expansion disposition of the granule cell.

    THE PACK IS PURE — no runtime tick, no Lattice coordination. Expansion is a
    downward mechanism the region's prediction invokes. It imports the minting
    vocabulary (0) and nothing upward; its layer(2) matches ordinal 6, above the
    macromolecular cascade (ordinal 4) and below the synapse (ordinal 7).
*/

% Declare the module: the native granule expansion, its occurrent (referenced by the region), and the structure accessors.
:- module(cellular_stratum, [
    % cellular_stratum_granule_expand/2: the native recoding — a sparse parallel-fiber code for an input.
    cellular_stratum_granule_expand/2,
    % cellular_stratum_expansion_occurrent/1: the granule-expansion occurrent (the region's input-pathway endpoint).
    cellular_stratum_expansion_occurrent/1,
    % cellular_stratum_stratum/1: the cellular stratum record.
    cellular_stratum_stratum/1,
    % cellular_stratum_records/1: the labelled list of this stratum's six structure records.
    cellular_stratum_records/1
]).

% Import the shared minting vocabulary (Layer 0).
:- use_module(library(causal_grounding)).
% Import list utilities for building the sparse code.
:- use_module(library(lists)).

% ---------------------------------------------------------------------------
% The native dynamics (kept native per the grounding rule — a recoding, not a CRO).
% ---------------------------------------------------------------------------

% The number of granule cells (parallel fibers) that a single input activates (a sparse code).
cellular_stratum_active_count(3).
% The strides that spread an input's active fibers across the high-dimensional code (a fixed expansion).
cellular_stratum_strides([0, 7, 13]).

% -- cellular_stratum_granule_expand(+Input, -Code): the sparse parallel-fiber code for an integer input.
% Deterministic expansion recoding: the input activates a small, fixed set of granule cells spread across the
% code by fixed strides, so two nearby inputs map to well-separated codes (the granule layer's role). Sorted.
cellular_stratum_granule_expand(Input, Code) :-
    % The input must be an integer index into the granule layer.
    integer(Input),
    % Read the fixed strides.
    cellular_stratum_strides(Strides),
    % Each active fiber is the input offset by one stride.
    findall(F, (member(S, Strides), F is Input + S), Fibers),
    % Sort into the canonical sparse code (a set of active parallel-fiber indices).
    sort(Fibers, Code).

% ---------------------------------------------------------------------------
% The structure records (co-located with the pack, the verdict's stratum-primary stance).
% ---------------------------------------------------------------------------

% -- cellular_stratum_stratum(-Out): the cellular stratum record (ordinal 6).
cellular_stratum_stratum(Out) :-
    % Mint the cellular stratum with the anatomy's fields (the shared neuroendocrine ladder).
    cm_stratum("cellular", "neuroendocrine", 6, "cell", ["cellular_neuroscience"], Out).

% -- cellular_stratum_granule_continuant(-Out): the granule cell bearer (the expander).
cellular_stratum_granule_continuant(Out) :-
    % Mint the granule cell continuant (the most numerous neuron, the expansion layer).
    cm_cnt("granule_cell", "object", Out).

% -- cellular_stratum_purkinje_continuant(-Out): the Purkinje cell bearer (the predictor and error site).
cellular_stratum_purkinje_continuant(Out) :-
    % Mint the Purkinje cell continuant (reads the parallel fibers, receives the climbing-fiber teaching signal).
    cm_cnt("purkinje_cell", "object", Out).

% -- cellular_stratum_nucleus_continuant(-Out): the deep cerebellar nucleus bearer (the output).
cellular_stratum_nucleus_continuant(Out) :-
    % Mint the deep-cerebellar-nucleus continuant (the cerebellum's output neuron).
    cm_cnt("deep_cerebellar_nucleus", "object", Out).

% -- cellular_stratum_expansion_occurrent(-Out): the granule-expansion event, stamped at the cellular stratum.
cellular_stratum_expansion_occurrent(Out) :-
    % Read this pack's own stratum id.
    cellular_stratum_stratum(SCell),
    % Mint the granule-expansion occurrent (the recoding of an input into a sparse code).
    cm_occ("granule_expansion", "process", SCell.id, Out).

% -- cellular_stratum_expansion_realizable(-Out): the expansion disposition of the granule cell.
cellular_stratum_expansion_realizable(Out) :-
    % Read the granule cell bearer id.
    cellular_stratum_granule_continuant(CGranule),
    % Mint the expansion disposition it bears.
    cm_rlz(CGranule.id, "disposition", "expansion_recoding", Out).

% -- cellular_stratum_records(-Records): this stratum's six structure records.
cellular_stratum_records(Records) :-
    % Mint the stratum, the three neuron bearers, the expansion occurrent, and the expansion disposition.
    cellular_stratum_stratum(SCell),
    cellular_stratum_granule_continuant(CGranule),
    cellular_stratum_purkinje_continuant(CPurkinje),
    cellular_stratum_nucleus_continuant(CNucleus),
    cellular_stratum_expansion_occurrent(OExpand),
    cellular_stratum_expansion_realizable(RExpand),
    % Assemble the labelled record list.
    Records = [
        record(stratum_cellular,             stratum,     SCell),
        record(continuant_granule_cell,      continuant,  CGranule),
        record(continuant_purkinje_cell,     continuant,  CPurkinje),
        record(continuant_deep_nucleus,      continuant,  CNucleus),
        record(occurrent_granule_expansion,  occurrent,   OExpand),
        record(realizable_expansion_recoding, realizable, RExpand)
    ].
