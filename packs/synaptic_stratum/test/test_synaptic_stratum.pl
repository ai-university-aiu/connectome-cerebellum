% Test suite for the synaptic_stratum pack — the supervised plasticity write.
% These tests confirm a committed correction shifts a weight, and no_adjustment leaves it untouched.
% Load the synaptic_stratum module under test.
:- use_module(library(synaptic_stratum)).
% Load PrologAI's schema validator for the structure records.
:- use_module(library(schema_check)).
% Load the PLUnit testing framework.
:- use_module(library(plunit)).
% Load list utilities.
:- use_module(library(lists)).

% Open the test block for the synaptic_stratum pack.
:- begin_tests(synaptic_stratum).

% A numeric correction shifts the weight by exactly that amount.
test(apply_correction_shifts_weight) :-
    synaptic_stratum_apply_correction(0.5, -0.2, W1),
    assertion(abs(W1 - 0.3) < 1.0e-9).

% An explicit no-adjustment leaves the weight untouched.
test(no_adjustment_leaves_weight) :-
    synaptic_stratum_apply_correction(0.5, no_adjustment, W1),
    assertion(W1 == 0.5).

% The five structure records are all schema-valid.
test(records_valid) :-
    synaptic_stratum_records(Records),
    length(Records, 5),
    forall(member(record(_, Kind, Dict), Records),
           co_validate_schema(Dict, Kind, true, [])).

% Close the test block.
:- end_tests(synaptic_stratum).
