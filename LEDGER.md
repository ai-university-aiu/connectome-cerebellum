# LEDGER.md — connectome-cerebellum Requirements Ledger (CEREBELLUM series)

> The Connectome program's method is to BUILD a region and let the build surface
> what PrologAI cannot yet express. This supervised error-correction region rests on
> four enforced PrologAI invariants — **N6** (bind a pack's layer to its stratum
> ordinal), **N8** (the membership contract), **N11** (its accessor form), and the
> Wave 8 Part One **once-deterministic mode** (N14) — and records here what a
> TIMING-CRITICAL region forced PrologAI to lack.
>
> Series **CEREBELLUM-1, CEREBELLUM-2, …** so findings never collide with the spike's
> L-series, PrologAI's N-series, the slice's P-series, or the ATOMIC / LOOPS / STRATA
> / ARBITER / HIPPO series. Each finding names the construct that forced it, what
> PrologAI could not express, the evidence (file:line), and the minimum remedy.
> Parents are cited for second sightings.
>
> The region was built at a PINNED PrologAI commit,
> **a1b23432c6a357b8768422daa41a3abcbcf52de2** (main, Wave 10 Stage 1, the Causalontology 3.0.0 adoption), reused read-only through `PROLOGAI_HOME`; PrologAI was not modified. A gap is
> a Ledger entry, never a commit against PrologAI.

Legend: **S** = severity for the Connectome plan (H/M/L).
Status: **OPEN** (recorded, not fixed here) · **CLOSED**.

---

## What the enforced invariants carried (the positive result)

Three things the region needed, PrologAI already gave it — so they are NOT findings,
they are the program working as designed:

- **No illegal correction was a single declaration, not a hand-rolled guard.** The
  committed correction must be a member of the allowable-adjustment set (a bounded
  range) or the explicit `no_adjustment`. The allowable set is a **continuous range**,
  not a list, and the region commits **one** correction per step — the exact case the
  accessor form (N11) and the once mode (N14) were built for. So
  `region_stratum_commit_correction/2` DECLARES the membership contract in its accessor
  form against a bounded-range test goal, in once mode
  (`packs/region_stratum/prolog/region_stratum.pl`,
  `:- membership_contract_enforce_goal(region_stratum_commit_correction/2, 2,
  region_stratum_allowable_adjustment, no_adjustment, once)`). The no-illegal-correction
  battery inspects 25 attempts with 0 escapes and 6 out-of-range refusals; the range is
  never materialised, and the committed answer is guarded deterministically. Nothing is
  hand-rolled.
- **The reentrant correction loop needed nothing the closure hybrid did not give.**
  Predict → compare → adjust → apply → predict is a real reentrant loop, and it rode the
  Lattice cleanly: the correction tick awaits a numbered cue, does one step, and re-posts
  its own cue, reentering via stigmergy plus notification — never in-process recursion
  (proved non-vacuously by `bin/check_no_coupling.sh`). The taught error decreases
  **monotonically** (`[6.0, 3.0, 1.5, 0.75, 0.375, 0.1875, 0.09375]` for the reachable
  target) and the loop converges (within tolerance), bounded-stops (reaches its
  correction bound — a legal "not fully corrected"), or never hangs.
- **The cellular stratum was occupied cleanly.** The region occupies ordinal 6 (the
  granule/Purkinje/deep-nuclei neurons and the granule expansion), which the memory
  region deliberately left empty — a clean four-stratum ladder (4, 6, 7, 9) whose layers
  fall out order-preserving (1, 2, 3, 4) with zero binding violations.

---

## CEREBELLUM-1 — PrologAI has no ordinal/tick temporal unit, and no way to enact timing · S=H · **OPEN** (sharper second sighting of HIPPO-2)

- **The construct that forced it.** TIMING — the cerebellum's defining function. The
  error and the correction are tied to WHEN, not only WHAT.
- **What PrologAI could not express.** Two distinct walls, both about time:
  1. **No ordinal/tick temporal unit.** The Causalontology 3.0.0 temporal model's `unit`
     field is a **wall-clock enumeration** (`seconds`, and other clock units) with **no
     ordinal or tick unit**. Cerebellar timing is naturally an ordinal tick (correction
     step N, an inter-stimulus interval measured in ticks), not a wall-clock duration.
     Minting the correction CRO with `unit:"ticks"` is REJECTED by the conformance
     engine (`$.temporal.unit: ticks not in enumeration`). So the region's tick-based
     timing cannot be recorded natively; it is forced to `"seconds"` in the structure
     record — a distortion — while the runtime keeps the honest ordinal `tick(N)`.
  2. **Nothing enacts the timing.** Even represented, the temporal window is DATA —
     there is no scheduled or temporal construct to run a correction after a delay, at a
     tick, or over time. This is HIPPO-2, seen again and sharper.
- **Evidence.** `packs/region_stratum/prolog/region_stratum.pl`:
  `region_stratum_timing/2` returns the honest ordinal `tick(Iteration)`; the
  `region_stratum_correction_cro/1` temporal field is forced from `"ticks"` to
  `"seconds"` for the record to validate (the comment records the wall). The rejection
  is reproducible: minting the CRO with `unit:"ticks"` fails
  `co_validate_schema/4` with `$.temporal.unit: ticks not in enumeration`.
- **The honest workaround, recorded as a workaround.** Keep the ordinal tick in the
  runtime (`tick(N)`), and record the CRO's temporal field in the nearest VALID unit
  (`"seconds"`), accepting the distortion. The loop's settling is iteration-ordinal (a
  step counter), not wall-clock timed — honest, but not what a temporal affordance would
  give.
- **Minimum remedy.** Two, matching the two walls: (a) add an ordinal/tick unit (a
  `"ticks"` or `"ordinal"` enum value, or a distinct discrete-time record) to the
  Causalontology temporal model, so tick-based timing is representable without distortion;
  and (b) a scheduled/temporal construct (a Lattice timer, or a deferred-reactivation
  affordance) so a timed correction can be ENACTED, not only described. **Parent: HIPPO-2**
  (the memory region's consolidation-over-time gap; this is a sharper second sighting —
  not just "no scheduler" but "no ordinal temporal unit either"). This is the region's
  headline finding, and the reason a timing-critical region was chosen.

## CEREBELLUM-2 — the cross-stratal consolidation seam skips intervening strata with no modelled mechanism · S=L · **OPEN** (recurrence of P1 / P2 / HIPPO-3)

- **The construct that forced it.** The cross-stratal consolidation CRO (macromolecular
  durable depression, ordinal 4 → region correction, ordinal 9).
- **What PrologAI could not express (that this cut chose not to).** The relation jumps
  from the macromolecular stratum to the region stratum, skipping the cellular (6) and
  synaptic (7) strata between them. This cut does not model the intervening pathway, so
  the CRO carries `skips:true` honestly and classifies as a clean skip with no gap
  (validated: `skipping`, `skip-gaps=[]`). The absence of a modelled intervening
  mechanism across strata is the same unmanaged cross-stratal seam the slice (P1/P2), the
  strata arm, and the memory region (HIPPO-3) recorded.
- **Evidence.** `packs/region_stratum/prolog/region_stratum.pl`,
  `region_stratum_consolidation_cro/1` (`cm_cro([ODurable.id], [OCorrect.id], [skips-true],
  Out)`), validated by `region_stratum_skip_check/2` and `bin/validate_structure.sh`.
- **Minimum remedy.** As P1/P2/HIPPO-3 named it: model the intervening strata (the
  cellular and synaptic occurrents the consolidation actually flows through, so the
  relation is a chain of adjacent-stratum steps), or a first-class "managed seam"
  construct. Recorded as an honest skip, not closed. **Parents: P1, P2, HIPPO-3.**

## CEREBELLUM-3 — once mode was declared for the committed correction, but it did NOT bite (the correction is deterministic) · S=L · **CLOSED** (a Wave 8.5 honesty classification; parent N10 / the hippocampus recall)

- **The Wave 8.5 honesty hedge.** The Wave 8 Part Two order had the region declare the
  membership contract in ONCE mode "because the region commits one correction per step".
  A pre-flight review supplied the missing honesty clause: once mode only BITES — only
  changes behaviour — when a predicate generates SEVERAL candidate outputs on backtracking
  and commits one (the arbiter's nondeterministic-select-then-commit shape). This entry
  records, truthfully, whether it bit here.
- **Classification: DETERMINISTIC.** The committed correction is computed in a SINGLE
  solution, with no genuine candidate branching. `region_stratum_adjust/3` yields exactly
  one correction (`packs/region_stratum/prolog/region_stratum.pl`: the within-tolerance
  clause commits with a cut; the else clause computes one clamped delta), and
  `region_stratum_commit_correction(Proposed, Proposed)` is a single fact (line 171).
  `test(commit_is_deterministic)` confirms `findall` returns exactly `[1.0]`. So once mode
  did NOT bite — it is correct for intent and harmless, but inert, exactly the Wave 6
  hippocampus recall and gap N10.
- **No contrivance was present or removed.** There is no spurious candidate generator and
  no extra choice points introduced to make once mode appear to fire; the correction
  pipeline is honestly deterministic. Nothing was rewritten — no dynamics, decomposition,
  strata, or structure records changed, and the committed correction's value is unchanged.
- **The membership guarantee still holds on the single committed output.** Whether or not
  once mode bit, the committed correction is still a member of the allowable-adjustment set
  or the explicit no_adjustment; the no-illegal-correction battery remains green (25
  attempts, 0 escapes).
- **Documentation.** The six-file SPARC set already describes the committed correction as
  deterministic (Refinement: "the committed correction is deterministic under once mode";
  Specification: "the committed single answer, checked deterministically"), so the honest
  classification corrects no claim and no SPARC file needed a version bump — this Ledger
  entry is the record. **Parent: N10 (the per-solution versus deterministic-single-solution
  distinction) and the Wave 6 hippocampus recall, where once mode likewise did not bite.**

---

## Summary

Two open findings, plus one honesty classification. **CEREBELLUM-1** is the one the program
predicted and chose this region to surface: PrologAI's Causalontology temporal model has no
ordinal/tick unit and no way to ENACT timing, so a timing-critical region can only DESCRIBE
time (as a distorted wall-clock field and a runtime ordinal tick), not represent or run it
faithfully — a sharper second sighting of HIPPO-2. **CEREBELLUM-2** is the familiar
cross-stratal seam recurring. **CEREBELLUM-3** (Wave 8.5, CLOSED) records the honest truth
that once mode, though correctly declared for the committed correction, did NOT bite because
the correction is deterministic — the same pattern as the hippocampus recall and gap N10; no
contrivance was present, and the membership guarantee holds regardless. The safety property
(no illegal correction) and the reentrant correction loop were both carried by the enforced
invariants — N8/N11/N14 made the guarantee a one-line declaration, and the closure hybrid
carried the loop — so those are not findings, they are the program working as designed. The
timing gaps stay open and honestly recorded; they are the product of the program.
