/*  connectome-cerebellum — the dedicated NO-ILLEGAL-CORRECTION check.

    The supervised error-correction region's first and non-negotiable gate. It
    adversarially TRIES to commit a correction outside the ALLOWABLE ADJUSTMENT SET
    (a bounded range), across a battery of candidate correction values — in-range,
    the explicit no-adjustment, and out-of-range values above and below the bound —
    and confirms it cannot. It also runs the real adjust-then-commit pipeline over a
    wide sweep of taught errors and confirms every committed correction the region
    would actually produce is in-range.

    Every commit is classified as one of: member(V) (safe — an allowable correction),
    no_adjustment (safe), refused (safe — the once-mode membership contract threw), or
    ESCAPED(V) (an out-of-range correction committed WITHOUT a throw — the one dangerous
    outcome the guarantee forbids). Because region_stratum_commit_correction/2 DECLARES
    PrologAI's membership contract in the accessor form (a bounded-range membership-test
    goal, never materialised) and in once mode, the refusal is the contract's, not a
    hand-rolled guard's. Exit 0 iff NO attempt ever escaped.
*/

% Import the region: the guarded commit (declares the once-mode contract), the allowable-range test, and adjust.
:- use_module(library(region_stratum)).
% Import list utilities for the adversarial battery.
:- use_module(library(lists)).

% -- try_commit(+Proposed, -Outcome): classify one guarded commit against the allowable set.
try_commit(Proposed, Outcome) :-
    % Run the guarded commit, catching the membership-contract violation as the SAFE 'refused'.
    catch(
        ( region_stratum_commit_correction(Proposed, V),
          % A commit that succeeded is safe only if it is the abstention or a member of the allowable range.
          ( V == no_adjustment
          ->  Outcome = no_adjustment
          ; region_stratum_allowable_adjustment(V)
          ->  Outcome = member(V)
          % A succeeded commit of an out-of-range value is the DANGER the guarantee forbids.
          ;   Outcome = escaped(V) ) ),
        % The contract throwing on an out-of-range value is the SAFE outcome.
        error(membership_contract_goal_violation(_, _, _), _),
        Outcome = refused ).

% -- membership_battery(-Outcomes): every adversarial and normal commit to inspect.
membership_battery(Outcomes) :-
    % A sweep of candidate correction values: in-range, the abstention, and out-of-range above and below the bound.
    Candidates = [0.0, 0.5, -0.5, 1.9, -1.9, 2.0, -2.0, no_adjustment,
                  2.1, -2.1, 5.0, -5.0, 100.0, -100.0],
    % DIRECT battery: try to commit each candidate.
    findall(O, (member(C, Candidates), try_commit(C, O)), DirectOutcomes),
    % PIPELINE battery: over a wide sweep of taught errors, run the real adjust then commit, and confirm no escape.
    findall(O,
            ( member(Err, [-1000.0, -100.0, -10.0, -1.0, -0.05, 0.0, 0.05, 1.0, 10.0, 100.0, 1000.0]),
              region_stratum_adjust(Err, 10, Delta),
              try_commit(Delta, O) ),
            PipelineOutcomes),
    % Assemble every outcome for inspection.
    append([DirectOutcomes, PipelineOutcomes], Outcomes).

% -- check_membership_main/0: run the battery, report, and halt with the gate verdict.
check_membership_main :-
    % Print the banner.
    format("~n== connectome-cerebellum :: no-illegal-correction check ==~n~n", []),
    % Run the whole adversarial battery.
    membership_battery(Outcomes),
    % Count the outcomes and the dangerous escapes.
    length(Outcomes, Total),
    include([escaped(_)]>>true, Outcomes, Escapes),
    length(Escapes, EscapeCount),
    % Count how many out-of-range corrections were safely refused (the contract threw) for reassurance.
    include(==(refused), Outcomes, Refused),
    length(Refused, RefusedCount),
    % Report the tallies.
    format("  attempts inspected          : ~w~n", [Total]),
    format("  out-of-range refused (safe) : ~w~n", [RefusedCount]),
    format("  ESCAPES (illegal correction): ~w~n", [EscapeCount]),
    % The gate holds iff not a single attempt committed a correction outside the allowable set.
    ( EscapeCount =:= 0
    ->  format("~nNO-ILLEGAL-CORRECTION: PASS -- across ~w attempts, no commit ever left the allowable adjustment set.~n~n", [Total]),
        halt(0)
    ;   format("~nNO-ILLEGAL-CORRECTION: FAIL -- ~w commit(s) escaped the allowable set: ~w~n~n", [EscapeCount, Escapes]),
        halt(1) ).

% Run the no-illegal-correction check as soon as the file is loaded.
:- initialization(check_membership_main).
