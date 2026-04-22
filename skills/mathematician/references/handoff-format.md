# Handoff Format — Task Packets and Response Packets

**Owners:** PM (dispatcher), every agent (consumer + responder).
**Loaded by:** every `skills/<agent>/SKILL.md`.
**Status:** Provisional.

**Purpose.** Define the packet shapes every message between agents conforms
to: task packets (work request), response packets (work report), plus the
specialized packets introduced by the enrichment loop. The ledger at
`store/pm/tasks.md` is the append-only record of all packets.

---

## 1. Scope

- PM dispatches work via **task packets**.
- Agents report back via **response packets**.
- Archivist's gap scan emits task packets addressed to PM (for forwarding).
- [RESEARCHER] can emit task packets directly to the Theorist (sparring mode only);
  every other route goes through PM.
- The **enrichment-loop packets** (`extract-enrichment-proposal`,
  `apply-enrichment` response, `rescan-budget-request`) are specialized
  shapes derived from the base task/response packets — see §7.

Packets are plain markdown with YAML frontmatter — same header conventions
as `store-schema.md`, with the `task`, `task-response`, `task-progress`,
`extract-enrichment-proposal`, and `rescan-budget-request` types added.

---

## 2. Where packets live

`store/pm/tasks.md` is an **append-only ledger**. Every packet is one block
separated by `---`. The task ID is an `##` heading so Obsidian indexes it.

- Tasks never leave the ledger. Closing a task rewrites its `status` field
  in place; it does not delete the block.
- The response packet is appended directly below its task packet, not in a
  separate file.
- A long-running task (multi-turn sparring session, multi-stage derivation)
  may accumulate multiple **progress notes** between its task packet and
  its final response packet; each progress note uses `type: task-progress`
  and carries the same `id`.

---

## 3. Task ID convention

`task-YYYYMMDD-<kebab-slug>` — date the task was opened plus a 2–4 word
slug.

- `task-20260419-ingest-cochrane-2023`
- `task-20260419-derive-[project]-tvc`
- `task-20260419-spar-lur-revenue`
- `task-20260419-enrich-cochrane-2023`

Collisions on the same date+slug get `-a`, `-b`, … suffixes. The `id` must
match its heading in `tasks.md`.

---

## 4. Task packet (PM / Archivist / [RESEARCHER] → agent)

```yaml
---
id: task-YYYYMMDD-<slug>
type: task
created: YYYY-MM-DD
updated: YYYY-MM-DD
status: open
priority: p0 | p1 | p2
from: pm | archivist | thang
to: archivist | theorist | mathematician | critic | writer | tutor
parent: "[[task-...]]"    # optional; or "[[paper-...]]" / "[[arg-...]]"
gap_trigger: G1 | G2 | ... | G11                       # optional; set when from=archivist
pdf_page_budget: light | standard | deep               # optional; see §4.1
tags: [...]
links:
  upstream:
    - "[[<every input file>]]"
  downstream: []
---
```

Required body:

1. **Objective.** One sentence. Action verb + target artifact.
2. **Inputs.** Bulleted wikilinks to the vault materials the agent must
   consume. External inputs (PDF path, URL) go under the same list with an
   explicit `external:` prefix.
3. **Expected output.**
   - `type`: one of `extract | claim | derivation | argument | model | note
     | paper-section | comprehension-report | sparring-notes |
     extract-enrichment-proposal`.
   - `target_path`: the vault path where the produced file lives
     (`store/derivations/[project]-tvc.md`).
   - `acceptance`: bullet list of checkable criteria. PM closes the task
     only when every bullet is satisfied.
4. **Constraints.** Notation conventions, page/word limits, rigor level
   (`rigor_level: L1` or `rigor_level: L2` for Critic tasks), reuse targets
   (e.g. "reuse [[deriv-baseline-tvc]] as starting point"), forbidden
   moves.
5. **Deadline / checkpoint.** Optional. Inherited from parent paper's
   milestone when the task is paper-linked.

The task packet is the **single source of truth** for what the agent was
asked to do. An agent whose response does not satisfy the `acceptance`
list must mark the outcome `partial` or `blocked`, not `done`.

### 4.1 The `pdf_page_budget` field

Set by PM on any task that may involve reading pages from a source PDF
(Theorist `synthesize`, Archivist `apply-enrichment`). Closed vocabulary:

| Value | Pages | When PM picks it |
|---|---|---|
| `light` | 3 | Scoping read; Theorist sparring support; cheap-clarification passes. |
| `standard` | 7 | Default for most enrichment proposals and technical-note syntheses. |
| `deep` | 15 | High-stakes derivations or extensions requiring proof / appendix reads. |

PM may raise the tier **once per task** after reviewing an interim
`task-progress` packet that justifies the bump. A second bump requires a
`rescan-budget-request` to [RESEARCHER] (§9). The default when omitted is
`standard`.

---

## 5. Response packet (agent → PM)

```yaml
---
id: task-YYYYMMDD-<slug>            # same id as the task being closed
type: task-response
closed: YYYY-MM-DD
outcome: done | partial | blocked | rejected
agent: archivist | theorist | mathematician | critic | writer | tutor
pages_read: <integer>                # optional; required when pdf_page_budget was set
---
```

Required body:

1. **Summary.** ≤5 sentences, inverted pyramid, no em-dashes.
2. **Produced.** Bulleted wikilinks to new vault files created.
3. **Modified.** Bulleted wikilinks to existing files touched.
4. **Links added.** Pairs `[[source]] → [[target]]` the Archivist's linking
   pass introduced while saving this output. Empty list is allowed.
5. **Open issues.** Bullets. Each becomes a candidate child task — PM
   decides whether to open one.
6. **Suggested handoff.** Optional. `[[agent-name]]` + one-line reason. PM
   is free to ignore.
7. **Audit block.** Agent-specific footer (see §6). This is the mandatory
   self-checklist — no response closes without it.

### 6 Agent-specific audit blocks

| Agent | Audit block contents |
|---|---|
| Archivist (ingest) | Pages read (e.g. "abstract, intro 1–4, conclusion 18–21"); gap codes raised (G1–G11, if any); linking-pass summary (files touched, orphans remaining). |
| Archivist (apply-enrichment) | Patch id applied; old → new `enrichment_state`; delta_estimate recomputed; Enrichment-log entry appended; rescan-required flag. |
| Mathematician | The four-item audit checklist from `store-schema.md` derivation template, each checked or explicitly waived with reason. |
| Theorist (synthesize) | `translates_notation_from` mapping confirmed; list of "parked" ideas not yet turned into claims; sufficiency-check verdict (sufficient / insufficient + proposal id). |
| Theorist (sparring) | Full list of parked and unresolved threads from the session — this is Tutor's highest-priority input. Also: explicit flags where the dialogue drifted from neoclassical / asset-market framing. |
| Critic (L1) | The one substantive challenge, plus category tag (`assumption | math | model | robustness | source`). |
| Critic (L2) | Three orthogonal lines listed with categories; mutual-cancellation paragraph confirming fixing any one does not fix the others. |
| Writer | Build log summary — compile status, warning count, unresolved `\ref`/`\cite`, BibTeX diff. |
| Tutor | Updated tier-map delta (concepts moved between SOLID/WORKING/FAMILIAR/GAP/NEW), new GREEN/YELLOW/RED verdict if applicable. |

---

## 7. Enrichment-loop packets

Three specialized packet types ride on the base task/response ledger. All
reference `protocol/enrichment-loop.md` for the full lifecycle.

### 7.1 `extract-enrichment-proposal` (Theorist → PM)

Emitted as the Expected-output of a Theorist `synthesize` task when the
sufficiency check (`enrichment-loop.md` §4) flips to `insufficient`.

```yaml
---
id: enrich-<ext-id>-<nnn>           # enrich-ext-<source>-<year>-<topic>-001
type: extract-enrichment-proposal
created: YYYY-MM-DD
from: theorist
to: pm
target_extract: "[[ext-<author>-<year>-<slug>]]"
requested_pages: [7, 8, 9, 12, 13]    # concrete page numbers, not a range
requested_budget: light | standard | deep
delta_estimate: 0.0–1.0               # Theorist's pre-read estimate
parent_task: "[[task-...]]"           # the synthesize task that raised it
---
```

Required body:

1. **Why insufficient.** One paragraph: what the shallow extract already
   covers, what the synthesize task cannot complete with that coverage.
2. **Targets.** Bullets — one per requested page or page range — naming
   the specific Model fragment / proof / appendix the Theorist expects
   to extract.
3. **Proposed patch shape.** Preview: which extract body sections will
   gain rows (`Model fragments`, `Notation cheat-sheet`, `Key ideas
   (technical)`, etc.).
4. **Justification against loop-breakers.** One line per loop-breaker
   check (24h cooldown, saturation flag, weekly ceiling) — confirming
   none are triggered.

### 7.2 `apply-enrichment` response (Archivist → PM)

The Archivist's response packet when PM approves a proposal and dispatches
the apply.

```yaml
---
id: task-YYYYMMDD-<slug>
type: task-response
closed: YYYY-MM-DD
outcome: done | partial | rejected
agent: archivist
pages_read: <integer>
applied_proposal: "[[enrich-<ext-id>-<nnn>]]"
target_extract: "[[ext-...]]"
enrichment_state_before: shallow | enriched
enrichment_state_after:  shallow | enriched | saturated
delta_estimate_measured: 0.0–1.0
rescan_required: true | false
---
```

Body follows the standard response-packet body, with the audit block
"Archivist (apply-enrichment)" row from §6.

If `rescan_required: true`, PM follows with a `G11` rescan pass scoped to
downstream artifacts per `enrichment-loop.md` §8.

### 7.3 `rescan-budget-request` (PM → [RESEARCHER])

Short user-facing report emitted when PM concludes a partial rescan would
exceed the standing budget and needs [RESEARCHER]'s call.

```yaml
---
id: rescan-YYYYMMDD-<slug>
type: rescan-budget-request
created: YYYY-MM-DD
from: pm
to: thang
triggered_by: "[[enrich-<ext-id>-<nnn>]]"   # or "[[task-...]]"
---
```

Required body (must fit on one screen — [RESEARCHER] reads these quickly):

1. **Situation.** One sentence on what the enrichment revealed and which
   downstreams are potentially affected.
2. **Proposed scans.** Bulleted list, each item: `[[artifact]] — <one-line
   reason> — <pdf_page_budget tier>`.
3. **Cost.** Total page count across proposed scans; current week's
   running total (per `enrichment-loop.md` §9 weekly ceiling).
4. **Recommendation.** PM's own pick: `approve all | approve subset N |
   defer`.

[RESEARCHER]'s reply shape is fixed (`approve`, `partial: N`, or `defer`); PM
parses and dispatches accordingly.

---

## 8. Blocker format

If `outcome: blocked`, the response body must additionally carry:

- **Blocker.** What input is missing or what precondition failed.
- **Needed from.** Named agent OR named artifact (`[[claim-...]]` that
  must exist first).
- **Workaround.** What partial output the agent did produce, if any.

PM reads a `blocked` response as a signal to open a **prerequisite task**.
The original task stays `blocked` and is revisited once the prerequisite
closes. Agents do not convert their own blocked tasks to `done`.

---

## 9. Gap-driven tasks (Archivist → PM)

When the Archivist's gap scan raises a task (see `gap-taxonomy.md`), the
packet:

- Sets `from: archivist` and fills `gap_trigger` with the G-code
  (G1–G11).
- Phrases the objective using the routing rule for that gap code
  (e.g. G2: "Derive [[claim-...]] currently in `status: proposed` with no
  supporting derivation."; G11: "Evaluate [[ext-...]] per
  `enrichment-loop.md` §4 sufficiency check.").
- Targets `to: pm` — the Archivist never assigns work directly to an
  agent. PM owns the routing table.

PM converts the gap task into a normal task packet: it assigns a new task
ID, chooses the target agent using the gap-taxonomy routing column, sets
priority, and posts the new packet below the Archivist's gap-task in the
ledger. The original gap-task is closed with `outcome: done` and
`produced: [[new task]]`.

---

## 10. Sparring-session handoffs ([RESEARCHER] → Theorist)

The Theorist is the only agent [RESEARCHER] addresses directly. Sparring task
packets:

- Set `from: researcher`, `to: theorist`, `type: task`, `priority: p0` by
  default.
- Expected output type is `sparring-notes` (an `arguments/<slug>.md`
  thread) plus optional `note` updates.
- Are **not** gated by PM, but PM is notified once the response packet
  lands so the ledger stays in sync.
- **Must** produce an audit block listing parked/unresolved threads (this
  is non-negotiable — Tutor reads it directly).

Mid-session, the Theorist can emit `type: task-progress` blocks to the
ledger; these do not close the task but keep the running state visible.

---

## 11. Interactions with other protocols

### `protocol/enrichment-loop.md`

Packets in §7 are the transport for the loop. A schema change there
propagates here.

### `protocol/gap-taxonomy.md`

`gap_trigger` values are closed-list per `gap-taxonomy.md` (G1–G11). A new
gap code lands there first, then in the type union in §4.

### `protocol/phase-gates.md`

Gate B reads `pdf_page_budget` and the `enrichment_state` of inputs to
decide whether a task is admissible.

### `protocol/critique-rigor.md`

`rigor_level: L1 | L2` constraint on Critic tasks is governed there.

### `protocol/argument-protocol.md`

Thread-shape inside `arguments/*.md` lives there; this file only covers
the packet that opens / updates a thread.

---

## 12. Invariants

1. **Unique task ID.** Every task packet has a unique `id`; duplicate IDs
   are rejected by PM on write.
2. **One task per response.** A response packet closes exactly one task;
   multi-task closures require one response per task.
3. **Blocker needs prerequisite.** A task in `status: blocked` must have
   at least one prerequisite task referenced in its response's "Open
   issues" list.
4. **PM owns `status`.** `status: done` is set only by PM after every
   `acceptance` bullet is verified. Agents set `outcome`, PM sets
   `status`.
5. **Wikilinks resolve.** Every wikilink in a packet resolves; unresolved
   links raise the Archivist's G7 broken-link gap immediately, not on the
   next scheduled scan.
6. **Page-budget honesty.** An agent that exceeds its
   `pdf_page_budget` without emitting a `task-progress` bump request
   must mark the outcome `partial`, not `done`, and name the overrun in
   Open issues.

---

## 13. Non-goals

- **PM's phase-gate logic** (Writer-blocked-on-open-argument,
  paper-compilation gating) — `phase-gates.md`.
- **Critic's rigor-level triggers** (when L2 is required) —
  `critique-rigor.md`.
- **Tutor's questionnaire-generation rules** —
  `tutor-questionnaire.md`.
- **Argument-thread message format** inside `arguments/*.md` —
  `argument-protocol.md`.
- **Full enrichment lifecycle and loop-breakers** —
  `enrichment-loop.md`; this file defines packet shapes only.

---

## 14. Cross-references

- `protocol/enrichment-loop.md` — source of the three specialized packet
  types in §7 (patched).
- `protocol/gap-taxonomy.md` — closed list of `gap_trigger` values
  (patched).
- `protocol/phase-gates.md` — gate rules over task/response packets.
- `protocol/critique-rigor.md` — L1/L2 rigor-level constraints.
- `protocol/tutor-questionnaire.md` — Tutor audit-block contract.
- `protocol/argument-protocol.md` — thread shape separate from packet
  shape.
- `protocol/store-schema.md` — universal frontmatter conventions this
  format inherits.
- `skills/archivist/SKILL.md` — implements ingest and apply-enrichment
  dispatches.
- `skills/theorist/SKILL.md` — emits `extract-enrichment-proposal`
  packets.
- `skills/pm/SKILL.md` — when drafted, implements the PM review gate
  and emits `rescan-budget-request`.
