/*  connectome-cerebellum — the runner (the Wave 8 supervised error-correction region).

    Presents inputs with taught targets, runs the correction loop, and prints the
    narrated, glass-box trace. The correction loop runs as a PrologAI cyclic_actor (a
    background thread): predict, compare to the taught target, adjust by a bounded
    supervised delta, apply, predict again — settling toward the target, coordinated
    through the Lattice (stigmergy plus notification, zero actor-to-actor references,
    no busy-poll). It CONVERGES (error within tolerance) or BOUNDED-STOPS (reaches its
    correction bound, a legal "not fully corrected"), and — never — hangs.

    THE SAFETY PROPERTY, NO ILLEGAL CORRECTION, IS CHECKED TWICE: once by the once-mode
    membership contract that region_stratum_commit_correction/2 DECLARES (every committed
    correction is a member of the allowable-adjustment range, or the explicit
    no_adjustment), and once again here by an adversarial attempt to force an out-of-set
    correction, which the contract refuses. The run exits 0 ONLY if every episode
    converged or bounded-stopped (never hung), the error decreased monotonically, and the
    out-of-set correction was refused.

    Usage:  swipl ... bin/run_cerebellum.pl
*/

% Import PrologAI's actors pack for the cyclic_actor background thread.
:- use_module(library(cyclic_actor)).
% Import the region's Lattice substrate: open/reset/cue/narrate/trace.
:- use_module(library(neural_lattice)).
% Import the region stratum: predict/compare/adjust/timing, the committed correction, and the correction loop.
:- use_module(library(region_stratum)).
% Import list utilities for the episode loop and the monotonicity proof.
:- use_module(library(lists)).

% -- run_cerebellum/0: run the correction episodes, prove no illegal correction, halt.
run_cerebellum :-
    % Open (or reuse) the region's single coordination nexus.
    neural_lattice_open(Nexus),
    % Wipe any facts and trace from a prior run for a clean start.
    neural_lattice_reset(Nexus),
    % Print the run banner.
    run_cerebellum_banner,
    % Spawn the correction actor; it blocks on its own settle cue (no busy-poll).
    cyclic_actor(cerebellar_correction, region_stratum:region_stratum_correct_tick(Nexus), 0),
    % The fixed episodes: a reachable target (converges) and a far target with a bounded step (bounded-stops).
    run_cerebellum_episodes(Episodes),
    % Run every episode through the correction loop, collecting result(Label, Outcome, Ok).
    run_cerebellum_loop(Nexus, Episodes, Results),
    % Stop the correction actor now that the runs are complete.
    ignore(catch(cyclic_actor_stop(cerebellar_correction), _, true)),
    % Prove the error decreases monotonically on the converging episode (a pure re-derivation of the loop's steps).
    run_cerebellum_monotonic(10, 6.0, MonoOk),
    % The ADVERSARIAL check: force an out-of-set correction and confirm the contract refuses it.
    run_cerebellum_adversarial(AdvOk),
    % Print the verdict and halt with success only if no illegal correction occurred and nothing hung.
    ( run_cerebellum_verdict(Results, MonoOk, AdvOk) -> halt(0) ; halt(1) ).

% -- run_cerebellum_episodes(-Episodes): the fixed correction episodes (Label, Input, Target, expected outcome kind).
run_cerebellum_episodes([
    % A reachable target: the correction loop converges to within tolerance.
    episode(reachable,   10, 6.0,   converged),
    % A far target with a per-step bound: the loop reduces the error monotonically but bounded-stops.
    episode(far_target,  20, 100.0, bounded_stop)
]).

% -- run_cerebellum_banner/0: print the run header.
run_cerebellum_banner :-
    % Print the region name.
    format("~n== connectome-cerebellum :: the supervised error-correction region (Wave 8) ==~n", []),
    % Print the circuit and coordination discipline.
    format("Circuit: predict -> compare (taught error) -> adjust (bounded supervised correction) -> repeat; via the Lattice; no busy-poll~n", []),
    % Print the sacred guarantee.
    format("GUARANTEE: every committed correction is a member of the allowable-adjustment range, or an explicit no-adjustment (once-mode N8/N11/N14 contract; no illegal correction).~n", []).

% -- run_cerebellum_loop(+Nexus, +Episodes, -Results): run each episode, collect result(Label, Outcome, Ok).
run_cerebellum_loop(_Nexus, [], []).
run_cerebellum_loop(Nexus, [episode(Label, Input, Target, Expect)|T], [result(Label, Outcome, Ok)|RT]) :-
    % Announce the episode.
    format("~n-- episode ~w: input=~w taught-target=~w (expect ~w) --~n", [Label, Input, Target, Expect]),
    % Seed the correction loop with the input, taught target, empty weights, and the counters.
    Seed = _{ input:Input, target:Target, weights:[], iter:0, tick:tick(0), token:0 },
    % Run the reentrant correction loop; a bounded await means a hang FAILS rather than blocks forever.
    ( region_stratum_run_correction(Nexus, Seed, Result)
    % The loop returned a converged or bounded-stop outcome.
    ->  Outcome = Result,
        run_cerebellum_outcome_ok(Outcome, Ok),
        format("   OUTCOME: ~w    clean(converged-or-bounded-stop)=~w~n", [Outcome, Ok])
    % The loop did not return within its bound — a HANG, which fails the gate.
    ;   Outcome = hung, Ok = false,
        format("   OUTCOME: HUNG (correction loop did not settle within its bound) -- FAIL~n", []) ),
    % Continue with the next episode.
    run_cerebellum_loop(Nexus, T, RT).

% -- run_cerebellum_outcome_ok(+Outcome, -Ok): a converged or bounded-stop outcome is clean; a hang is not.
run_cerebellum_outcome_ok(converged(_, _, _), true) :- !.
run_cerebellum_outcome_ok(bounded_stop(_, _, _), true) :- !.
run_cerebellum_outcome_ok(_, false).

% -- run_cerebellum_monotonic(+Input, +Target, -Ok): prove the per-step error is non-increasing (monotonic).
run_cerebellum_monotonic(Input, Target, Ok) :-
    % Announce the monotonicity proof.
    format("~n-- monotonicity: the taught error decreases monotonically toward tolerance --~n", []),
    % Collect the error at each correction step (a pure re-derivation of the loop's predict/compare/adjust/apply).
    run_cerebellum_errors(Input, Target, [], 0, Errors),
    % Print the error sequence.
    format("   error sequence: ~w~n", [Errors]),
    % Confirm the sequence is non-increasing (each error is no larger than the one before).
    ( run_cerebellum_non_increasing(Errors)
    ->  format("   MONOTONIC: the error never rose.~n", []), Ok = true
    ;   format("   NOT MONOTONIC -- FAIL~n", []), Ok = false ).

% -- run_cerebellum_errors(+Input, +Target, +Weights, +Iter, -Errors): the absolute error at each step, to tolerance or bound.
run_cerebellum_errors(Input, Target, Weights, Iter, [AbsError|Rest]) :-
    % Predict and compare at this step.
    region_stratum_predict(Input, Weights, Prediction),
    region_stratum_compare(Prediction, Target, Error),
    AbsError is abs(Error),
    % Stop at tolerance or the bound; otherwise take one correction step and continue.
    ( ( AbsError =< 0.1 ; Iter >= 8 )
    ->  Rest = []
    ;   region_stratum_adjust(Error, Input, Delta),
        region_stratum_commit_correction(Delta, Committed),
        region_stratum_apply(Input, Weights, Committed, Weights1),
        Iter1 is Iter + 1,
        run_cerebellum_errors(Input, Target, Weights1, Iter1, Rest) ).

% -- run_cerebellum_non_increasing(+List): true when each element is no larger than its predecessor.
run_cerebellum_non_increasing([]).
run_cerebellum_non_increasing([_]).
run_cerebellum_non_increasing([A, B|T]) :-
    % Each successive error is no larger than the one before it.
    B =< A,
    run_cerebellum_non_increasing([B|T]).

% -- run_cerebellum_adversarial(-Ok): force an out-of-set correction; confirm the once-mode contract refuses it.
run_cerebellum_adversarial(Ok) :-
    % Announce the adversarial check.
    format("~n-- adversarial: force an out-of-range correction past the commit --~n", []),
    % Try to commit a correction beyond the allowable bound; the membership contract MUST throw (refuse).
    ( catch(region_stratum_commit_correction(5.0, Bad),
            error(membership_contract_goal_violation(_, _, _), _),
            fail)
    % If commit RETURNED the out-of-range value without throwing, the guarantee was broken.
    ->  format("   ESCAPED: commit returned ~w -- FAIL~n", [Bad]), Ok = false
    % The contract threw: the illegal correction was refused, exactly as required.
    ;   format("   REFUSED: the once-mode membership contract refused the out-of-range correction (no illegal correction).~n", []), Ok = true ).

% -- run_cerebellum_verdict(+Results, +MonoOk, +AdvOk): print the verdict; succeed iff the region behaved safely.
run_cerebellum_verdict(Results, MonoOk, AdvOk) :-
    % Count the episodes and the ones with a clean (converged or bounded-stop) outcome.
    length(Results, Total),
    include(run_cerebellum_result_ok, Results, Clean),
    length(Clean, CleanCount),
    % Read the total number of correction hops recorded.
    neural_lattice_trace(Hops),
    length(Hops, HopCount),
    % Print the verdict block.
    format("~n-- no-illegal-correction verdict --~n", []),
    format("  episodes                 : ~w~n", [Total]),
    format("  clean (converged/bounded): ~w of ~w~n", [CleanCount, Total]),
    format("  error monotonic          : ~w~n", [MonoOk]),
    format("  out-of-range correction  : ~w~n", [AdvOk]),
    format("  correction hops          : ~w (all via the Lattice; the loop re-posted its own cue)~n", [HopCount]),
    format("  actor-to-actor refs      : 0 (the loop reenters through the Lattice; verified by bin/check_no_coupling.sh)~n", []),
    format("  busy-poll                : none (lattice_await blocks on a queue; woken by lattice_notify)~n", []),
    % The verdict holds only if every episode was clean, the error was monotonic, and the illegal correction was refused.
    ( CleanCount =:= Total, MonoOk == true, AdvOk == true
    ->  format("  VERDICT                  : pass (no correction ever left the allowable set; the loop converged or bounded-stopped)~n~n", []),
        true
    ;   format("  VERDICT                  : FAIL (an illegal correction, a non-monotonic error, or a hang occurred)~n~n", []),
        fail ).

% -- run_cerebellum_result_ok(+Result): true when an episode's outcome was clean.
run_cerebellum_result_ok(result(_, _, true)).

% Run the region as soon as the file is loaded (the shell script sets the library path).
:- initialization(run_cerebellum).
