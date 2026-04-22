# Critique Rigor — When L1 vs. L2 Applies

**Owners:** PM (sets `rigor_level`); Critic (operates at the set
level).
**Loaded by:** `skills/critic/SKILL.md` (when drafted),
`skills/pm/SKILL.md` (when drafted).
**Status:** Provisional.

**Purpose.** Define the rigor level the Critic operates at on any given
thread, who sets it, and under what conditions a thread must be L2
rather than L1. The *shape* of L1 and L2 messages — how many
challenges, how they are formatted, mutual cancellation, convergence
rules — lives in `argument-protocol.md`. This document covers
**trigger logic** only: given a target artifact, which rigor level is
required.

---

## 1. Scope

- **PM** sets `rigor_level` when creating an argument thread (via the
  task packet to the Critic).
- **Archivist** surfaces targets that may warrant L2 when it detects
  the triggers listed below, but does not set `rigor_level` itself.
- **Critic** operates at whichever rigor level the task packet
  specifies; may recommend an upgrade in the response packet but
  never self-upgrades mid-thread (see `argument-protocol.md`
  invariant 6, rigor-level immutability).
- **Theorist** may flag a target as L2-worthy in a sparring audit
  block; PM decides.
- **[RESEARCHER]** may force L2 on any target with the `#rigorous-critique`
  tag on the task or a direct instruction to PM.

---

## 2. The two levels (summary)

| Aspect | L1 | L2 |
|---|---|---|
| Challenge count | ≥ 1 substantive challenge | Exactly 3 orthogonal challenges in the opening. |
| Angles | One angle (any single category) | Three angles: math/logic, modeling/economics, empirical/identification. |
| Mutual cancellation | Not required | Required — Critic must show each line would independently kill the claim. |
| Closure | Theorist addresses each challenge | Theorist addresses all three lines. |
| Default for a fresh target | Yes | No — must be triggered. |
| Escalation threshold | Three rounds | Three rounds (same; rounds counted post-opening). |

L2 is strictly more stringent than L1. Every L2 thread satisfies the
L1 standard; the converse is not true.

---

## 3. L2 triggers

A target artifact (claim or derivation) requires L2 critique if **any
one** of the following holds. The trigger that fired must be recorded
in the task packet's `gap_trigger` field so the decision is
auditable.

### T1 — Load-bearing in a Layer-3 paper

**Detect.** The claim's `id` appears in some `papers/<slug>/main.md`
(or the paper's frontmatter `load_bearing_claims:` list).

**Rationale.** Load-bearing means the paper's central result collapses
if the claim fails. Anything a published paper rests on must survive
three angles, not one.

**Who flags it.** Archivist, during the linking pass that discovers a
new paper → claim dependency.

**Notes.**

- A claim merely *cited* by a paper (in a literature-review sense, not
  a derivation-dependency sense) is not load-bearing. Load-bearing
  requires the claim to be an input to a derivation the paper uses.
- If a paper is downgraded (e.g. moved from `drafting` to `outline`
  or the claim is removed from `load_bearing_claims`), existing L2
  threads do not convert back to L1. They remain L2 — the rigor bar
  only ratchets up.

### T2 — New result (not a reproduction)

**Detect.** A derivation whose `derives:` target is a claim not
already sourced to an existing Layer-1 extract. That is, the
derivation produces a result that does not appear in the catalogued
external literature.

**Rationale.** Reproducing a textbook derivation is useful for
notational alignment and pedagogy, but the risk of error is limited
because the target is known. A **new** result has no external check —
the Critic is the check.

**Who flags it.** Archivist detects by cross-referencing `derives:`
target against `library/extracts/` (the claim's upstream extracts, if
any) and the catalog's tag index.

**Notes.**

- A derivation that extends a known result (changes a parameter, adds
  a stochastic term, relaxes an assumption) counts as a new result
  even if the method is standard. The target claim is new even if
  the technique is not.
- Pure reformulations (e.g. re-expressing a known result in different
  notation) do not count. PM resolves borderline cases by asking: is
  there an external source this could be checked against?

### T3 — [PROJECT] (or current project) extension

**Detect.** The target's frontmatter tags include `[project]` (or the
current project's canonical tag) **and** the target is not a direct
restatement of an external source.

**Rationale.** Original research is the whole point of the project.
The external literature gives no safety net for [PROJECT]-native claims;
the Critic provides it.

**Who flags it.** PM, at task creation, based on the target's tag set
and the claim's provenance (e.g. "emerged from sparring session X"
is a strong signal).

**Notes.**

- This trigger is project-configurable. The instantiated project's
  root `CLAUDE.md` names the canonical project tag (`[project]` for the
  running example). PM reads that tag on task creation.

### T4 — Contradicts a canonical source

**Detect.** The target claim's body, or the Theorist's note backing
it, contains a statement that conflicts with a claim made in an
extract tagged `#canonical` in the catalog. Canonical sources are the
small set of foundational references the project treats as
provisionally authoritative (e.g. Cochrane 2023 for FTPL, Wickens
2012 for the macro baseline).

**Rationale.** Disagreeing with the canon is legitimate but expensive.
The paper must carry the weight of explaining the disagreement. L2
forces that justification into the argument record.

**Who flags it.** Theorist, in the technical note that proposes the
contradicting claim, via a flag like `contradicts:
[[ext-cochrane-2023]] — §4.2`. Archivist surfaces the flag to PM.

**Notes.**

- The canonical set is declared in the project's `index.md` header
  and is small by construction (typically 3–6 references). Adding to
  the canonical set is a deliberate PM decision, not an automatic
  promotion.
- Disagreeing with a *non-canonical* extract is expected and does not
  trigger L2 on its own.

### T5 — Explicit request

**Detect.** The task packet carries `tags: [..., rigorous-critique,
...]` (equivalent: body contains `#rigorous-critique`).

**Rationale.** [RESEARCHER] may know, from context the system does not have,
that a target deserves the higher bar. PM honors the tag without
further justification.

**Who flags it.** [RESEARCHER] (via PM task), or any agent in a
response-packet `suggested_handoff` field. PM propagates.

**Notes.**

- Conversely, [RESEARCHER] may override a default-L2 trigger by explicit
  instruction ("treat as L1 for speed"). The override is recorded in
  the task packet's `constraints` section. This is the one permitted
  downgrade — see §6.

---

## 4. Trigger precedence

If more than one trigger applies, the result is still L2 (L2 is
absorbing). PM records **all** firing triggers in `gap_trigger`, not
just the first one — this matters for the Archivist's later audit of
what kinds of claims accumulate L2 pressure.

---

## 5. PM workflow at task creation

1. **Identify the target.** The task packet names a claim or
   derivation id.
2. **Evaluate triggers T1–T5** in order. Stop at the first hit for
   routing purposes, but record every hit in `gap_trigger`.
3. **Set `rigor_level` on the thread.** If any trigger fires,
   `rigor_level: L2`; otherwise `rigor_level: L1`.
4. **Write the task packet.** Per `handoff-format.md`, include
   `rigor_level:` in the constraints block. If L2, include a
   one-line "Trigger: Tk — <short reason>" note so the Critic can
   calibrate scope.
5. **Create the argument thread.** Per `argument-protocol.md`, with
   `rigor_level` set and `status: open`.

If none of T1–T5 apply, the default is L1. There is no "default L2 on
Tuesdays" — triggers are the only path to L2.

---

## 6. Upgrade and downgrade

### Upgrade (L1 → L2)

Once a thread is open, its `rigor_level` is immutable
(`argument-protocol.md` invariant 6). If the Critic, mid-thread,
believes the target warrants L2:

1. Critic posts an L1 rebuttal as normal (closing that thread as L1
   with whatever outcome it reached).
2. Critic's response packet includes `suggested_handoff: "open L2
   thread against [[target]] — trigger T2 (new result, not
   previously flagged)"`.
3. PM evaluates; if agreed, opens a **new** argument thread with
   `id: arg-<slug>-b` (the `-b` suffix per argument-protocol
   thread-target binding) and `rigor_level: L2`.
4. The L1 thread stays closed. The L2 thread is a separate record.

This keeps the append-only invariant on threads intact (L1 messages
are not retroactively "upgraded") while allowing the system to
escalate when new information surfaces.

### Downgrade (L2 → L1)

Permitted only at task-creation time, and only when **[RESEARCHER]**
explicitly overrides a firing trigger. Once a thread is open at L2,
it cannot be downgraded.

The override is recorded as:

```yaml
constraints:
  rigor_level: L1
  override_reason: "[RESEARCHER]: treat as L1 — this is a restatement of the
    Cochrane §4 result, not a new claim."
```

PM still records the firing trigger in `gap_trigger` — the override
does not erase the fact that T1–T5 matched, it just documents the
author's decision to accept a lighter pass.

---

## 7. What L2 does NOT guarantee

- **Correctness.** Three orthogonal challenges surviving rebuttal is
  stronger evidence than one, but not a proof. L2 raises the bar; it
  does not replace the Mathematician's audit or the Theorist's source
  trace.
- **Exhaustiveness.** The three angles (math, modeling, empirical) are
  the minimum, not a ceiling. The Critic may bring further
  challenges; the three orthogonal lines are the gating structure for
  convergence, not a cap.
- **Author internalization.** A thread converging at L2 does not mean
  [RESEARCHER] can explain the result on demand. That is the Tutor's job —
  see `tutor-questionnaire.md`.

---

## 8. Interactions with other protocols

### `protocol/argument-protocol.md`

Defines the message shape PM selects via `rigor_level`.

### `protocol/gap-taxonomy.md`

The Archivist's G3 (uncriticized high-stakes) surfaces candidates for
L2 using the same T1–T5 triggers. Operational definition of
"high-stakes" is "any of T1–T5 fires against the target" — there is
no independent high-stakes flag outside this trigger set.

| Gap | Relation to rigor-trigger |
|---|---|
| G3 (uncriticized high-stakes) | If high-stakes was determined by T1–T5, the PM task raised by G3 inherits the same trigger set and `rigor_level: L2`. Otherwise L1. |
| G8 (writeup-argument gate violation) | Blocks the Writer regardless of rigor level; rigor level is the Critic's concern, closure is the Writer's. |

### `protocol/handoff-format.md`

Carries `rigor_level` in the constraints block of the PM → Critic
task packet.

### `protocol/phase-gates.md`

Reads thread status; Gate A and Gate E depend on convergence reached
at whichever rigor level the thread ran.

### `protocol/tutor-questionnaire.md`

Converged L2 threads on load-bearing claims are a Tutor trigger.

---

## 9. Invariants

1. **Trigger fidelity.** Every L2 thread's task packet cites at least
   one trigger (T1–T5) in `gap_trigger`. A bare "L2 because I felt
   like it" task is rejected by PM review.
2. **Default is L1.** A target with no firing trigger is L1. PM never
   sets L2 "to be safe."
3. **Absorbing L2.** Once multiple triggers fire, the thread is L2; PM
   records all firing triggers.
4. **Immutability in flight.** `rigor_level` does not change once the
   thread opens. Upgrades happen via a new thread with a suffix id.
5. **Author override.** Only [RESEARCHER]'s explicit instruction can
   downgrade a firing trigger to L1, and only at task-creation time.
   The override and its reason are both recorded.
6. **No silent L2.** A thread that somehow reaches the L2 message
   shape (three orthogonal challenges + mutual-cancellation
   paragraph) on a thread whose frontmatter says `rigor_level: L1`
   is an integrity violation; the Archivist's G-scan reports it.

---

## 10. Non-goals

- **Message shape** of L1 vs. L2 threads — `argument-protocol.md`.
- **Task packet format** that carries `rigor_level` from PM to
  Critic — `handoff-format.md`.
- **G8 blocking rule** (Writer cannot compile on open threads) —
  `phase-gates.md`.
- **Canonical source set** for a given project — declared in the
  project's `index.md` header.

---

## 11. Cross-references

- `protocol/argument-protocol.md` — L1 / L2 message shape.
- `protocol/gap-taxonomy.md` — G3 feeds L2 candidates.
- `protocol/handoff-format.md` — carries `rigor_level` in the
  constraints block.
- `protocol/phase-gates.md` — thread status flows through gates.
- `protocol/tutor-questionnaire.md` — downstream trigger for
  converged L2 threads.
- `protocol/store-schema.md` — `rigor_level` field on argument
  frontmatter.
- `skills/critic/SKILL.md` — when drafted, operates at the level
  PM sets here.
