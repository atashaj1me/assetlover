# Phase Gates — PM Routing and Blocking Rules

**Owners:** PM (sole owner of routing + gating).
**Loaded by:** `skills/pm/SKILL.md` (when drafted); referenced by every
other `skills/<agent>/SKILL.md` for gate context.
**Status:** Provisional.

**Purpose.** Define what the PM does when a task arrives, which agent gets
it, and which transitions PM **blocks** until prerequisites clear. This is
the control-flow spec for the whole system; every other protocol defines a
data shape, and this one defines *when* those shapes move.

---

## 1. Scope

- **PM** is the sole owner of this logic. Agents never self-route.
- **Archivist** emits gap tasks to PM (`from: archivist, to: pm`); PM
  converts them into agent tasks using the routing table below.
- **[RESEARCHER]** may bypass PM only for **sparring** ([RESEARCHER] → Theorist); every
  other task lands with PM first.

This document covers **routing and gating**. The packet shape is in
`handoff-format.md`; the gap detection logic is in `gap-taxonomy.md`; the
Critic rigor triggers are in `critique-rigor.md`; the Tutor scoring rules
are in `tutor-questionnaire.md`; the enrichment lifecycle is in
`enrichment-loop.md`.

---

## 2. Lifecycle of a task

```
incoming packet → PM triage → agent dispatch → agent response
                    │                              │
                    ▼                              ▼
                acceptance               acceptance bullets
                bullets set                 verified by PM
                                               │
                                               ▼
                                         status: done
```

At every arrow, the PM may insert a **gate** that blocks progress until a
precondition clears. Gates never rewrite existing artifacts; they only
withhold the next move.

---

## 3. Sources of tasks PM triages

| Source | Packet `from:` | Enters PM queue via |
|---|---|---|
| [RESEARCHER] explicit request | `thang` | [RESEARCHER] writes a task directly into `pm/tasks.md`. |
| Archivist gap scan | `archivist` | Integrity report appended to `pm/tasks.md`. |
| Agent response "Suggested handoff" | `<agent>` | Response packet's Suggested-handoff field (PM may accept or ignore). |
| Tutor weakness report | `tutor` | Response packet + optional explicit remediation task. |
| Theorist enrichment proposal | `theorist` | `extract-enrichment-proposal` packet per `handoff-format.md` §7.1. |
| Sparring → Theorist (no PM involvement until response lands) | `thang` | Theorist emits response packet to ledger; PM sees it after the fact. |

A [RESEARCHER] sparring task is the **only** path that skips PM triage.
Everything else — including Tutor, Archivist, Theorist enrichment
proposals, and agent-suggested work — goes through PM triage before
dispatch.

---

## 4. Routing table

PM uses this table to pick the target agent from the incoming signal:

| Incoming signal | Target agent | Notes |
|---|---|---|
| New PDF dropped in `library/pdf/` (G10) | Archivist | Ingest per `ingestion-spec.md`. |
| Orphan claim (G1) | Theorist | Link or deprecate. |
| Underived claim (G2) | Mathematician | Produce derivation. |
| Uncriticized high-stakes item (G3) | Critic | Open L2 thread per `critique-rigor.md`. |
| Uncriticized routine item (G4) | Critic | L1 only. |
| Uncatalogued citation (G5) | Archivist | Self-task: ingest or flag missing PDF. |
| Stale model (G6) | Theorist | Version-bump downstream. |
| Broken link (G7) | Archivist | Self-repair + flag owner. |
| Writeup-argument gate violation (G8) | **PM blocks Writer**; see §5 Gate A. |
| Stale comprehension (G9) | Tutor | Generate remediation quiz. **PM blocks Writer** on affected section; see §5 Gate B. |
| Uningested PDF (G10) | Archivist | Ingest. |
| Stale enrichment (G11) | Theorist | Evaluate per `enrichment-loop.md` §4 sufficiency check; may emit enrichment proposal. |
| `extract-enrichment-proposal` from Theorist | Archivist (via PM apply) | See §5 Gate F and `enrichment-loop.md` §6. |
| "Write technical note on [[ext-...]]" | Theorist | Produces `notes/<slug>.md`. |
| "Derive [[claim-...]]" | Mathematician | Produces `derivations/<slug>.md`. |
| "Review [[target]] at rigor L2" | Critic | `rigor_level: L2`; open `arguments/<slug>.md`. |
| "Draft section N of [[paper-...]]" | Writer | Produces `papers/<slug>/sections/<n>.tex`. |
| "Quiz author on [[note-...]]" | Tutor | Per `tutor-questionnaire.md`. |
| Tutor weakness-report recommendation | Theorist (usually) | Re-read task or concept re-link. |

If a signal matches multiple rows (e.g. both G3 and G4 fire), the higher-
rigor target wins (L2 over L1). If two different agents match (e.g. G7 and
G5 on the same file), PM opens **two** tasks, one per agent.

---

## 5. Gates — when PM withholds dispatch

A gate is a block PM imposes before routing a task. Each gate has a named
trigger, the affected move, and the release condition.

### Gate A — Writer blocked on open argument thread (G8)

**Trigger.** Archivist raises G8: a paper (`papers/<slug>`) cites a claim
or derivation whose argument thread in `arguments/` has `status: open` or
`status: escalated`.

**Block.** PM refuses to dispatch any Writer task that would compile,
re-draft, or extend the sections of that paper dependent on the challenged
target.

- **Specifically blocked:** `outcome: drafted` on the paper's affected
  sections, `type: paper-section` tasks for sections citing the target,
  and any `compile` task on the paper.
- **Specifically not blocked:** Writer can still work on sections that do
  not cite the target. PM computes the dependency at the section level
  using the section's citation list, not the whole paper.

**Release condition.** The argument thread reaches `status: converged` or
`status: parked`. `parked` is acceptable because parking is a *documented
deferral*, not an unresolved controversy (see `argument-protocol.md`).

**Notification.** PM posts a block notice in `pm/tasks.md`:

```markdown
## BLOCK — G8 — task-20260419-draft-[project]-section3

Writer task blocked: [[paper-<project>-v1]] section 3 cites
[[claim-<project>-example]] whose argument [[arg-<project>-example]] is
status: open.

Release when: [[arg-<project>-example]] reaches converged or parked.
```

When the release condition clears, PM un-blocks and dispatches the
originally queued Writer task.

### Gate B — Writer blocked on comprehension gap (G9)

**Trigger.** Archivist raises G9: a paper in `status: drafting` cites a
concept whose Tutor tier is `GAP` (and, at PM's discretion, also blocks
on `FAMILIAR` tier when the concept is **load-bearing** per T1 of
`critique-rigor.md`).

**Block.** PM refuses to dispatch Writer work on the sections that cite
the gap-tier concept. Writer may still work on other sections.

**Release condition.** Tutor raises the concept out of `GAP` (to at least
`FAMILIAR` for non-load-bearing, or to `WORKING` for load-bearing). The
release is automatic when the Tutor response packet updates the tier
map.

**Priority.** G9 remediation is `p0`. PM auto-creates a Tutor task if one
is not already open.

### Gate C — Critic blocked on derivation not yet audited

**Trigger.** A Critic task targets a derivation still in `status: draft`.

**Block.** PM defers the Critic task until the Mathematician marks the
derivation `status: audited`.

**Release condition.** Mathematician response packet with `outcome: done`
and the derivation's `status: audited`.

**Rationale.** A critique against a derivation the Mathematician has not
yet self-audited wastes Critic cycles on issues the audit checklist
would have caught. This applies to L1 threads as much as L2.

**Exception.** [RESEARCHER] may explicitly override with `constraints:
override_audit_gate: true` — e.g. when sparring surfaces a claim he
wants critiqued immediately without waiting on the math.

### Gate D — Paper cannot enter `status: compiled` with open structural debt

**Trigger.** Writer emits a compile task for a paper.

**Block.** PM refuses to move the paper to `status: compiled` if **any**
of the following holds:

- G8 fires on any cited claim/derivation.
- G9 fires on any cited concept at `GAP` tier.
- Any load-bearing claim in the paper's `load_bearing_claims:` list is
  still at `status: proposed` or `status: derived` (i.e. not
  `accepted`).
- Any cited extract has `status: ingested` but no Theorist note bridges
  it (Writer must cite through Theorist's notation, not raw extracts).
- **Any cited extract whose citation points at a Model fragment, a
  Notation cheat-sheet row, or `deep-read-required`-tagged content has
  `enrichment_state: shallow`.** Deep-read citations must be backed by
  a completed enrichment pass per `enrichment-loop.md` §2.

**Release condition.** Every blocking item clears. PM lists the remaining
blockers in `dashboards/paper-readiness.md`.

**What Writer can still do while blocked.** The paper compiles as a
**draft PDF** (`status: drafting` stays); only the promotion to
`status: compiled` is withheld. This lets [RESEARCHER] iterate on prose while
the foundations settle.

### Gate E — Paper cannot enter `status: submitted` without full Tutor coverage

**Trigger.** [RESEARCHER] asks to move a paper to `status: submitted`.

**Block.** PM refuses if any load-bearing concept in the paper is at tier
below `WORKING`, or if any cited claim's argument thread is
`status: open`. `parked` threads are permitted only if the paper's
"Limitations" section explicitly names the parked controversy.

**Release condition.** All load-bearing concepts at `WORKING` or
`SOLID`; all argument threads `converged` or
`parked-with-limitations-note`.

**Rationale.** Submission is the one move that makes the work externally
durable. It is also the last gate before the paper carries [RESEARCHER]'s name
to readers who cannot audit the underlying vault. The gate is therefore
the strictest one PM enforces.

### Gate F — Theorist `synthesize` at `deep` tier requires prior sufficiency check

**Trigger.** A Theorist `synthesize` task arrives with
`pdf_page_budget: deep` (15 pages) and the source extract is
`enrichment_state: shallow`.

**Block.** PM does not dispatch the `deep` task directly. Instead PM
dispatches a preceding `light`-tier (3 pages) sufficiency-check task
per `enrichment-loop.md` §4, whose sole job is for the Theorist to
either:

- Confirm the shallow extract suffices and proceed to the original
  deep synthesis, **or**
- Emit an `extract-enrichment-proposal` (per `handoff-format.md`
  §7.1), which PM reviews and — if approved — dispatches to the
  Archivist's `apply-enrichment`. The deep synthesis then runs against
  the enriched extract.

**Release condition.** The sufficiency-check task closes with a Theorist
decision on record.

**Rationale.** Fifteen pages against a shallow extract, without a PM
review checkpoint, is the exact failure mode the enrichment loop was
designed to prevent. The three-page scoping task is cheap insurance.

**Exception.** When [RESEARCHER] explicitly sets `constraints:
override_enrichment_gate: true`, PM skips the sufficiency-check task.
The override is logged.

---

## 6. Priority assignment

Default priorities PM applies during triage:

| Priority | Applies to |
|---|---|
| **p0** | G9 remediation (paper actively drafting over a `GAP` concept); sparring-session follow-up; any `#rigorous-critique` tag; blocker on a paper with an upcoming deadline. |
| **p1** | G3 (L2 critique), G2 (underived load-bearing claim), G8 (Writer block on open argument thread), G11 (stale enrichment on a high-stakes extract), [RESEARCHER] direct request with no deadline. |
| **p2** | G1 (orphan), G4 (routine L1), G5 (uncatalogued citation), G6 (stale model), G10 (uningested PDF), G11 (stale enrichment on a low-stakes extract), routine note-writing. |

[RESEARCHER] may override with an explicit priority in the task packet; the
override is recorded.

---

## 7. Status transitions PM controls

Each type has status values (see `store-schema.md`). PM is the gate on the
transitions marked ✦; other transitions are the owning agent's call.

### `claim` transitions

| From | To | Gated? | By |
|---|---|---|---|
| (new) | `proposed` | No | Theorist |
| `proposed` | `derived` | No | Mathematician (on producing the derivation) |
| `derived` | `criticized` | No | Critic (on opening an argument thread) |
| `criticized` | `accepted` | ✦ | PM — requires thread `converged` or `parked` |
| `accepted` | `superseded` | No | Theorist (on a later model version) |
| any | `rejected` | No | Theorist |

### `derivation` transitions

| From | To | Gated? | By |
|---|---|---|---|
| (new) | `draft` | No | Mathematician |
| `draft` | `audited` | No | Mathematician (self-audit pass complete) |
| `audited` | `superseded` | No | Mathematician |

### `argument` transitions

| From | To | Gated? | By |
|---|---|---|---|
| (new) | `open` | No | Critic (on posting opening message) |
| `open` | `converged` | ✦ | PM — requires explicit Theorist convergence statement |
| `open` | `parked` | ✦ | PM — requires substantive parking reason |
| `open` | `escalated` | ✦ | PM — after three rounds without convergence |
| `escalated` | `converged` / `parked` | ✦ | PM — after [RESEARCHER] posts a resolution direction |

### `paper` transitions

| From | To | Gated? | By |
|---|---|---|---|
| (new) | `outline` | No | Writer |
| `outline` | `drafting` | No | Writer |
| `drafting` | `compiled` | ✦ | PM — see Gate D |
| `compiled` | `submitted` | ✦ | PM — see Gate E |

### `library-extract` transitions

| From | To | Gated? | By |
|---|---|---|---|
| (new) | `enrichment_state: shallow` | No | Archivist (on `ingest`) |
| `shallow` | `enriched` | ✦ | PM — requires approved `extract-enrichment-proposal` and Archivist `apply-enrichment` with `delta_estimate_measured ≥ 0.05` |
| `enriched` | `saturated` | ✦ | PM — as above, with `delta_estimate_measured < 0.05` |
| any | `status: archived` | No | Archivist (end-of-life) |

PM never auto-promotes; every gated transition requires PM to read the
release condition and make the call. The call is recorded in
`pm/tasks.md` with a line referencing the gate that cleared.

---

## 8. Parallelism and queue discipline

PM may dispatch tasks in parallel when they touch disjoint files. Two
tasks touch "the same file" if they both write to it, or if one writes to
a file the other's gate reads.

- Two Mathematician derivation tasks on different claims: parallel OK.
- A Mathematician task on `[[deriv-x]]` and a Critic task targeting
  `[[deriv-x]]`: **serialized** (the Critic task is gated on the
  derivation reaching `audited`).
- Two Writer section tasks on the same paper: serialized (both write to
  `papers/<slug>/main.tex`'s table of contents).
- A Writer task and a Theorist task on the same note: serialized
  (Theorist owns the note; Writer is reading it).
- A Theorist `synthesize` task and an Archivist `apply-enrichment` task
  on the same extract: serialized — `apply-enrichment` holds the write
  lock.

When in doubt, PM serializes. The ledger is the tiebreaker — whichever
task has the earlier `id` timestamp goes first.

---

## 9. Cycle detection

A cycle occurs when two tasks block each other (A blocked on B, B blocked
on A). PM detects cycles at gate-evaluation time by walking the `parent`
chain in the ledger.

On cycle detection:

1. PM posts a `BLOCK — CYCLE` entry naming both tasks.
2. The cycle is escalated to [RESEARCHER] with a one-paragraph diagnosis and a
   proposed break (usually: park one of the threads, or accept a
   stronger assumption).
3. [RESEARCHER]'s decision unblocks exactly one side; the cycle resolves.

PM never breaks a cycle silently.

---

## 10. Interactions with other protocols

### `protocol/enrichment-loop.md`

Gate F is the PM-side enforcement of the sufficiency-check requirement;
the extract-state transitions in §7 follow the saturation threshold
defined in `enrichment-loop.md` §2.

### `protocol/gap-taxonomy.md`

G-codes (G1–G11) feed the routing table and priority assignment.

### `protocol/handoff-format.md`

Packet shapes PM reads and writes. `pdf_page_budget`, `gap_trigger`,
`rigor_level` all originate there.

### `protocol/critique-rigor.md`

L1 vs. L2 Critic selection for G3/G4 routing.

### `protocol/tutor-questionnaire.md`

Tier vocabulary (SOLID/WORKING/FAMILIAR/GAP/NEW) that Gates B and E
read.

### `protocol/argument-protocol.md`

Thread states (`open`/`converged`/`parked`/`escalated`) Gates A and E
read.

---

## 11. Invariants

1. **Single writer per file, per window.** PM never dispatches two tasks
   that write the same file concurrently. Writers hold the file from
   dispatch to response.
2. **Gates are explicit.** Every gated transition is recorded in
   `pm/tasks.md` with the gate name (A/B/C/D/E/F) and the release
   condition. A status promotion with no gate entry is an integrity
   violation.
3. **No auto-promotion.** PM does not promote status values from a
   timer or a cron; every promotion is tied to a named release
   condition being met in the ledger.
4. **[RESEARCHER]-overrides are recorded.** Any gate [RESEARCHER] waives is recorded
   in the task packet's `constraints.override_*` field with a reason.
5. **Gap-triggered tasks carry their trigger.** Every task PM creates
   from a gap signal records the gap code in `gap_trigger` — see
   `handoff-format.md` §4.
6. **Sparring is the only PM-bypass.** Every non-sparring task routes
   through PM triage before dispatch.

---

## 12. Non-goals

- **Detection logic** for each gap code — `gap-taxonomy.md`.
- **Message shape** inside an argument thread — `argument-protocol.md`.
- **Rigor-level trigger logic** — `critique-rigor.md`.
- **Per-question scoring** inside a Tutor quiz —
  `tutor-questionnaire.md`.
- **Packet shapes** PM reads and writes — `handoff-format.md`.
- **Enrichment lifecycle and loop-breakers** — `enrichment-loop.md`.

---

## 13. Cross-references

- `protocol/enrichment-loop.md` — Gate F enforces its sufficiency-check
  step; extract-state transitions follow its saturation threshold
  (patched).
- `protocol/handoff-format.md` — packet shapes PM gates on (patched).
- `protocol/gap-taxonomy.md` — G-codes PM routes on (patched).
- `protocol/ingestion-spec.md` — extract state machine Gate F and Gate
  D read (patched).
- `protocol/critique-rigor.md` — L1/L2 selection.
- `protocol/tutor-questionnaire.md` — tier vocabulary.
- `protocol/argument-protocol.md` — thread-state vocabulary.
- `protocol/store-schema.md` — universal frontmatter.
- `skills/pm/SKILL.md` — when drafted, implements every gate here.
