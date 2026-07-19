% Test suite for the macromolecular_stratum pack — the long-term-depression molecular cascade.
% These tests confirm consolidation raises a depression toward durable without inventing a correction.
% Load the macromolecular_stratum module under test.
:- use_module(library(macromolecular_stratum)).
% Load PrologAI's schema validator for the structure records.
:- use_module(library(schema_check)).
% Load the PLUnit testing framework.
:- use_module(library(plunit)).
% Load list utilities.
:- use_module(library(lists)).

% Open the test block for the macromolecular_stratum pack.
:- begin_tests(macromolecular_stratum).

% One consolidation pass raises the depression's strength toward durable.
test(consolidate_raises_strength) :-
    % Consolidate a freshly written, labile depression.
    macromolecular_stratum_ltd_consolidate(0.4, S1),
    % Its strength rose toward durable.
    assertion(S1 > 0.4).

% Consolidation saturates at fully durable (1.0), never exceeding it.
test(consolidate_saturates_at_one) :-
    % A depression already near durable.
    macromolecular_stratum_ltd_consolidate(0.8, S1),
    assertion(S1 =< 1.0),
    % A further pass keeps it at the cap.
    macromolecular_stratum_ltd_consolidate(S1, S2),
    assertion(S2 =< 1.0).

% A depression that has crossed the durable threshold is reported durable; a labile one is not.
test(durability_threshold) :-
    assertion(macromolecular_stratum_is_durable(1.0)),
    assertion(\+ macromolecular_stratum_is_durable(0.4)).

% Two consolidation passes from labile reach the durable threshold (the cascade completes).
test(two_passes_reach_durable) :-
    macromolecular_stratum_ltd_consolidate(0.4, S1),
    macromolecular_stratum_ltd_consolidate(S1, S2),
    assertion(macromolecular_stratum_is_durable(S2)).

% The six structure records are all schema-valid, including the consolidation CRO.
test(records_valid) :-
    macromolecular_stratum_records(Records),
    length(Records, 6),
    forall(member(record(_, Kind, Dict), Records),
           co_validate_schema(Dict, Kind, true, [])),
    memberchk(record(cro_depression_consolidation, causal_relation_object, Cro), Records),
    get_dict(temporal, Cro, _).

% Close the test block.
:- end_tests(macromolecular_stratum).
