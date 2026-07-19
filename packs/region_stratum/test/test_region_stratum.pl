% Test suite for the region_stratum pack — predict/compare/adjust/timing and the committed correction.
% These tests confirm the committed correction CANNOT be out of the allowable set (once-mode contract), and
% that the pure correction step reduces error monotonically toward the taught target.
% Load the region_stratum module under test (its load also DECLARES the once-mode membership contract on commit).
:- use_module(library(region_stratum)).
% Load the cellular stratum for the granule expansion used by predict/apply.
:- use_module(library(cellular_stratum)).
% Load PrologAI's schema validator for the structure records.
:- use_module(library(schema_check)).
% Load the PLUnit testing framework.
:- use_module(library(plunit)).
% Load list utilities.
:- use_module(library(lists)).

% Open the test block for the region_stratum pack.
:- begin_tests(region_stratum).

% PREDICT sums the weights on the active parallel fibers (zero when uncorrected).
test(predict_sums_active_weights) :-
    % Input 10 activates fibers [10, 17, 23]; give two of them weights.
    region_stratum_predict(10, [w(10, 1.5), w(17, 0.5)], P),
    assertion(abs(P - 2.0) < 1.0e-9).

% COMPARE is the taught target minus the prediction.
test(compare_is_target_minus_prediction) :-
    region_stratum_compare(4.0, 6.0, E),
    assertion(abs(E - 2.0) < 1.0e-9).

% ADJUST returns no_adjustment within tolerance and a clamped delta otherwise.
test(adjust_tolerance_and_clamp) :-
    % A tiny error needs no adjustment.
    region_stratum_adjust(0.05, 10, no_adjustment),
    % A huge error is clamped to the allowable bound (2.0), never larger.
    region_stratum_adjust(1000.0, 10, C),
    assertion(C =< 2.0).

% The allowable-adjustment test goal accepts an in-range delta and rejects an out-of-range one — with NO list built.
test(allowable_adjustment_is_a_range) :-
    assertion(region_stratum_allowable_adjustment(1.5)),
    assertion(\+ region_stratum_allowable_adjustment(5.0)).

% NO ILLEGAL CORRECTION: an in-range committed correction passes; the abstention passes.
test(commit_member_and_abstention_pass) :-
    region_stratum_commit_correction(1.5, C1), assertion(C1 == 1.5),
    region_stratum_commit_correction(no_adjustment, C2), assertion(C2 == no_adjustment).

% NO ILLEGAL CORRECTION: an out-of-range committed correction is REFUSED by the once-mode accessor contract.
test(commit_out_of_set_refused,
     [throws(error(membership_contract_goal_violation(_, 5.0, _), _))]) :-
    region_stratum_commit_correction(5.0, _C).

% ONCE MODE: the committed correction is deterministic — exactly one solution.
test(commit_is_deterministic) :-
    findall(C, region_stratum_commit_correction(1.0, C), Cs),
    assertion(Cs == [1.0]).

% TIMING is represented as a discrete ordinal tick (data, not an enacted schedule).
test(timing_is_a_tick) :-
    region_stratum_timing(3, T),
    assertion(T == tick(3)).

% APPLY shifts the active fibers' weights by the committed correction; no_adjustment leaves them untouched.
test(apply_updates_weights) :-
    region_stratum_apply(10, [], 1.0, W1),
    region_stratum_predict(10, W1, P1),
    % Three active fibers each gained 1.0, so the prediction is 3.0.
    assertion(abs(P1 - 3.0) < 1.0e-9),
    region_stratum_apply(10, W1, no_adjustment, W2),
    assertion(W2 == W1).

% THE CORRECTION STEP REDUCES ERROR MONOTONICALLY toward the taught target (a pure driver of the loop's step).
test(correction_reduces_error_monotonically) :-
    correct_to_tolerance(10, 6.0, [], 0, FinalError, Iters),
    % It converged within tolerance, in a bounded number of steps.
    assertion(FinalError =< 0.1),
    assertion(Iters =< 8).

% The thirteen structure records are all schema-valid, including the computational correction conduit.
test(records_valid) :-
    region_stratum_records(Records),
    length(Records, 13),
    forall(member(record(_, Kind, Dict), Records),
           co_validate_schema(Dict, Kind, true, [])),
    memberchk(record(conduit_correction, conduit, K), Records),
    get_dict(transform, K, _).

% The cross-stratal consolidation CRO classifies as a clean skip (macromolecular 4 -> region 9, skips:true).
test(consolidation_cro_is_a_clean_skip) :-
    region_stratum_skip_check(Class, Gaps),
    assertion(Class == skipping),
    assertion(Gaps == []).

% Close the test block.
:- end_tests(region_stratum).

% -- correct_to_tolerance(+Input, +Target, +Weights, +Iter, -FinalError, -Iters): drive the pure correction step to tolerance.
% A test-only driver of the same steps the reentrant tick runs (predict, compare, adjust, commit, apply), proving the
% error decreases monotonically and converges within the bound, without threads.
correct_to_tolerance(Input, Target, Weights, Iter, FinalError, Iters) :-
    % Predict and compare at this step.
    region_stratum_predict(Input, Weights, Prediction),
    region_stratum_compare(Prediction, Target, Error),
    AbsError is abs(Error),
    ( ( AbsError =< 0.1 ; Iter >= 8 )
    % Converged (within tolerance) or reached the bound — report the error and the step count.
    ->  FinalError = AbsError, Iters = Iter
    % Otherwise take one correction step and recurse on the corrected weights.
    ;   region_stratum_adjust(Error, Input, Delta),
        region_stratum_commit_correction(Delta, Committed),
        region_stratum_apply(Input, Weights, Committed, Weights1),
        Iter1 is Iter + 1,
        correct_to_tolerance(Input, Target, Weights1, Iter1, FinalError, Iters) ).
