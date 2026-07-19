% Test suite for the cellular_stratum pack — the granule expansion recoding.
% These tests confirm the expansion is deterministic, sparse, and separates nearby inputs.
% Load the cellular_stratum module under test.
:- use_module(library(cellular_stratum)).
% Load PrologAI's schema validator for the structure records.
:- use_module(library(schema_check)).
% Load the PLUnit testing framework.
:- use_module(library(plunit)).
% Load list utilities.
:- use_module(library(lists)).

% Open the test block for the cellular_stratum pack.
:- begin_tests(cellular_stratum).

% Granule expansion produces a sparse code of active parallel-fiber indices.
test(expand_is_sparse) :-
    cellular_stratum_granule_expand(10, Code),
    % Three active fibers, sorted.
    assertion(Code == [10, 17, 23]).

% The expansion is deterministic (the same input always yields the same code).
test(expand_is_deterministic) :-
    cellular_stratum_granule_expand(5, C1),
    cellular_stratum_granule_expand(5, C2),
    assertion(C1 == C2).

% Two nearby inputs get codes that are not identical (the granule layer separates them).
test(expand_separates_nearby_inputs) :-
    cellular_stratum_granule_expand(10, C10),
    cellular_stratum_granule_expand(11, C11),
    assertion(C10 \== C11).

% The six structure records are all schema-valid.
test(records_valid) :-
    cellular_stratum_records(Records),
    length(Records, 6),
    forall(member(record(_, Kind, Dict), Records),
           co_validate_schema(Dict, Kind, true, [])).

% Close the test block.
:- end_tests(cellular_stratum).
