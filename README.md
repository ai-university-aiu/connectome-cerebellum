# connectome-cerebellum

**A minimal, honest supervised error-correction region — predict, compare to a taught
target, adjust by bounded supervised plasticity, and repeat — built stratum-primary on
PrologAI's enforced invariants (the N6 binding, the N8 membership contract, its N11
accessor form, and the Wave 8 once-deterministic mode), whose committed correction can
never leave the allowable adjustment range.**

> **THE DELIVERABLE IS THE FINDING — ESPECIALLY ABOUT TIMING.** The region runs and its
> no-illegal-correction guarantee holds; but the point of building a timing-critical
> region is the [LEDGER.md](LEDGER.md) (series CEREBELLUM-1, CEREBELLUM-2). The headline
> finding: **PrologAI's Causalontology temporal model has no ordinal/tick unit** (the
> `unit` field is wall-clock only, so the cerebellum's tick-based timing is forced to
> `"seconds"` in a structure record — a distortion) **and no way to ENACT timing** (a
> temporal window is data, never run). The correction's WHEN can be described, not
> represented or scheduled faithfully — a sharper second sighting of the memory region's
> HIPPO-2.

This is **Wave 8, Part Two** of the Connectome program: the first region whose learning
is driven by a **taught error signal** (supervised), genuinely distinct from the slice's
reward (reinforcement) and the memory region's store-and-recall. It is built under the
Wave 3 verdict (`WAVE_3_VERDICT.txt`): **stratum-primary on the outside, atomic-style
construct sub-modules on the inside**, exactly as `connectome-arbiter` and
`connectome-hippocampus` were.

## The circuit

- **Predict** — the Purkinje forward model: the prediction is the sum of the weights on
  the parallel fibers the input activates (the granule expansion).
- **Compare** — the error is the taught target (the climbing-fiber teaching signal) minus
  the prediction.
- **Adjust** — a bounded supervised (error-driven) correction (cerebellar long-term
  depression), clamped to the allowable range, or an explicit **no-adjustment** within
  tolerance.
- **Timing** — the cerebellum's signature. Represented honestly as an ordinal **tick**
  (data), because PrologAI has no scheduled/temporal construct (see the Ledger).

## No illegal correction is the safety property — DECLARED, not hand-rolled

The committed correction must be a member of the **allowable adjustment set** — a bounded
range — or the explicit no-adjustment. The region commits **one** correction per step,
and the allowable set is a **computed range**, not a list. So the commit predicate
declares PrologAI's membership contract in its **accessor form** (a membership-test goal —
the range is never materialised, N11) and in **once mode** (the committed single answer is
guarded, deterministically, N14):

```prolog
% the allowable adjustment is a bounded RANGE — a membership-test goal, never a list
region_stratum_allowable_adjustment(Correction) :- number(Correction), Correction >= -2.0, Correction =< 2.0.

% the committed correction must satisfy that range (or be no_adjustment), checked once, deterministically
:- membership_contract_enforce_goal(region_stratum_commit_correction/2, 2,
        region_stratum_allowable_adjustment, no_adjustment, once).
```

An out-of-range correction is **refused** by the contract. Nothing is hand-rolled.

## The decomposition — one pack per stratum, sub-modules inside

| pack | layer | stratum (ordinal) | role |
|---|---|---|---|
| `neural_lattice` | 0 | — (substrate, unbound) | stigmergy + await/notify closure substrate (reused verbatim) |
| `causal_grounding` | 0 | — (substrate, unbound) | the shared Causalontology 3.0.0 minting vocabulary (reused verbatim) |
| `macromolecular_stratum` | 1 | macromolecular (4) | the long-term-depression molecular cascade (labile → durable) |
| `cellular_stratum` | 2 | **cellular (6)** | the granule/Purkinje/deep-nuclei neurons and granule expansion |
| `synaptic_stratum` | 3 | synaptic (7) | the parallel-fiber/climbing-fiber supervised plasticity write |
| `region_stratum` | 4 | region (9) | **predict**, **compare**, **adjust**, **timing**, the committed correction, and the reentrant loop |

The region **occupies the cellular stratum (ordinal 6)**, which the memory region
deliberately left empty — a useful contrast. Each stratum pack declares both its
`layer(N)` (L4) and its `stratum(Label)` (N6); the binding checker confirms the layers are
order-preserving with the ordinals (4 < 6 < 7 < 9 ↔ layers 1 < 2 < 3 < 4).

## The reentrant correction loop, closed with the hybrid

The loop — predict, compare, adjust, apply, predict again — settles toward the taught
target. Its recurrence is **stigmergic**: the correction tick
(`region_stratum_correct_tick/1`, a PrologAI `cyclic_actor`) awaits a numbered cue on the
Lattice, does one step, and **re-posts its own cue**, reentering via notification with no
busy-poll and no in-process recursion. The taught error **decreases monotonically** and
the loop **converges** (within tolerance), **bounded-stops** (reaches its correction bound
— a legal "not fully corrected"), or never hangs; the runner tells the three apart.

## Cross-repo provenance

The region reuses PrologAI **read-only, by checkout** — no vendoring, no fork. It is
pinned to PrologAI commit **`a1b23432c6a357b8768422daa41a3abcbcf52de2`** (main, Wave 10 Stage 1, the Causalontology 3.0.0 adoption). Every gate resolves PrologAI through the **`PROLOGAI_HOME`**
environment variable (default `/home/ccaitwo/PrologAI`) and stops with a clear message if
PrologAI — or specifically the `membership_contract` construct — is not reachable.

## Running it

```bash
# Point at a PrologAI checkout at (or after) commit a1b2343 (with the once mode).
export PROLOGAI_HOME=/path/to/PrologAI

# Present inputs with taught targets, run the correction loop, and prove no illegal correction.
bin/run_cerebellum.sh        # exit 0 iff every committed correction was in-range, the error was monotonic, and nothing hung
```

The run narrates, glass-box, each correction pass (prediction, taught error, committed
delta, tick), the monotone error sequence, a converging episode and a bounded-stop episode,
and the adversarial out-of-range correction being **refused** by the once-mode contract.

## The gates (all must hold; a skipped safety gate is a failed build)

```bash
bin/check_membership.sh        # 1. NO ILLEGAL CORRECTION — the flagship gate (25 attempts, 0 escapes, 6 out-of-range refusals)
bin/run_tests.sh               # every pack's in-pack PLUnit suite
bin/validate_structure.sh      # 30 newly-minted Causalontology 3.0.0 records valid; the cross-stratal skip and the signature verify
bin/check_layers.sh            # L4 — zero upward edges among the declared packs
bin/check_layer_binding.sh     # N6 — every pack's layer is order-preserving with its stratum's ordinal (4/6/7/9 → layers 1/2/3/4)
bin/check_no_coupling.sh       # closure — the correction loop reenters through the Lattice; 0 actor-to-actor refs; no busy-poll
```

Plus the mini regression via PrologAI's own harness
(`$PROLOGAI_HOME/bin/run_mini_regression.sh`), in the honest ten-percent form: ARC-AGI-1
40/40 and ARC-AGI-2 12/12 (a spot-check; the full regression stays deferred — this is not
400/400).

## What is reused, what is new

- **Reused** (verbatim / read-only): the `neural_lattice` substrate and `causal_grounding`
  vocabulary; the closure hybrid; the structure-minting and validation discipline;
  PrologAI's Lattice, actors, Causalontology engine, and the membership contract (plain-
  list, accessor, and once mode).
- **New**: the predict / compare / adjust / timing constructs; the supervised (error-driven)
  learning dynamics, native; and the region's own **30** newly-minted Causalontology 3.0.0
  structure records.

## What this repository does not do

It does not modify PrologAI, Mentova, the frozen `prologai-loops` spike,
`connectome-proto-agi`, the three frozen Wave 3 arms, `connectome-arbiter`, or
`connectome-hippocampus`. It does not begin Part Three (`connectome-amygdala`). It does not
scale to the full connectome or become a general framework. It is one region, built
stratum-primary. Open CEREBELLUM Ledger gaps — especially the timing finding — stay open and
honestly recorded.
