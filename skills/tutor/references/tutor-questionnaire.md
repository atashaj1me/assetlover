# Tutor Questionnaire — Generation, Scoring, Comprehension Map

**Owners:** Tutor (question authoring, scoring, map updates); [RESEARCHER]
(respondent).
**Loaded by:** `skills/tutor/SKILL.md` (when drafted).
**Status:** Provisional.

**Purpose.** Define how the Tutor generates a questionnaire after new
material lands in the vault, how [RESEARCHER]'s responses are scored against
the source, and how the running comprehension map is updated. The goal
is a single invariant: **[RESEARCHER]'s comprehension level stays as close as
possible to what the system is producing under his authorship.** No
paper goes out with mechanisms the author cannot explain on demand.

---

## 1. Scope

- **Tutor** generates questionnaires, scores responses, maintains the
  comprehension map, raises PM tasks when the map reveals blocking
  gaps.
- **[RESEARCHER]** answers questionnaires in free text.
- **PM** dispatches Tutor tasks triggered by post-save events, and
  routes Tutor-raised remediation tasks (usually to Theorist for a
  re-read or to Archivist for a re-link).
- **Archivist** surfaces comprehension-map entries to the
  `comprehension-gaps` dashboard and raises G9 when a paper drafts
  over a `GAP`-tier concept.

This document covers **question generation, response scoring, and
comprehension-map updates**. The task packet format that carries Tutor
assignments is in `handoff-format.md`. The phase-gate blocking rule
(Writer stops if G9 fires) is in `phase-gates.md`.

---

## 2. Trigger events

A Tutor task is opened after each of these artifacts lands in the
vault. Priority order reflects how much new knowledge the event
introduces under [RESEARCHER]'s authorship:

| Trigger | Priority | Why |
|---|---|---|
| Sparring session closes (`arguments/<slug>.md` with `status: open` → `parked` / `converged` via sparring provenance) | **p0 — highest** | Highest-bandwidth exchange; exposes the weak points Theorist saw live. |
| New Theorist technical note (`notes/<slug>.md` reaches `status: reviewed`) | p1 | Condenses external knowledge into [RESEARCHER]'s working vocabulary. |
| Mathematician derivation reaches `status: audited` | p1 | New machinery [RESEARCHER] now owns. |
| Argument thread converges non-trivially (conceded or materially revised) | p1 | A claim that survived challenge has accumulated subtlety. |
| Extract reaches `enrichment_state: enriched` or `saturated` | p2 | Extract now carries technical-depth Model fragments [RESEARCHER] should recognize. |
| New Layer-1 ingestion (`library/extracts/<slug>.md` reaches `status: ingested`) | p2 | Extract is shallow; Tutor checks that [RESEARCHER] can recall what's now in the library, not deep comprehension. |
| G9 raised (paper drafting over a `GAP`-tier concept) | p0 | Emergency remediation; blocks Writer. |

PM may suppress a Tutor trigger if the target artifact is tagged
`textbook-result` or `reproduction` — there's no new material to test
against. The suppression is recorded in the task ledger.

---

## 3. Questionnaire file

Each Tutor task produces one questionnaire file at
`store/tutor/questionnaires/<YYYY-MM-DD>-<slug>.md`.

### Frontmatter

```yaml
---
id: quiz-<YYYY-MM-DD>-<slug>
type: questionnaire
created: YYYY-MM-DD
updated: YYYY-MM-DD
status: open | answered | scored | closed
trigger: sparring | note | derivation | argument | extract | enrichment | g9
targets:
  - "[[<artifact-id>]]"
  - "[[<artifact-id>]]"
concepts: [<concept-slug>, ...]    # the concept tags this quiz covers
tags: [tutor]
links:
  upstream:
    - "[[<every target artifact>]]"
  downstream: []
---
```

### Body

The body has three top-level sections, added in order over the life
of the quiz:

1. **Questions** (Tutor writes; present at `status: open`).
2. **Response** ([RESEARCHER] writes; moves status to `answered`).
3. **Scoring and tier update** (Tutor writes; moves status to
   `scored`).

Once PM closes the task, Tutor sets `status: closed` and the file
becomes read-only in the same append-only sense as argument threads.

---

## 4. Question generation

### Count and mix

Every questionnaire contains **3 to 8 questions**, split across at
least two modes:

| Mode | What it tests | Typical count |
|---|---|---|
| Conceptual | Can [RESEARCHER] state the mechanism in his own words? What does assumption A imply? When does result X fail? | 1–3 |
| Technical | Reproduce a step, show a sign is correct, identify which assumption a specific step uses. | 1–3 |
| Integrative | Connect the new material to an existing claim or note in the vault. | 1–2 |

Sparring-triggered quizzes weight toward **conceptual** and
**integrative**: the sparring audit block already lists exposed
weaknesses, and the quiz converts those directly into questions.

### Source-backed questions

Every question must carry a `[source]` footer citing the artifact and
location (page, step tag, frontmatter assumption id) that the expected
answer can be checked against. A question without a checkable source
is rejected by Tutor's self-audit.

Example:

```markdown
**Q2 — technical.** In [[deriv-<project>-example]] step (S-4), the
expectation moves inside the sum before log-linearization. State the
assumption that permits this move, and identify the step in which that
assumption is cited.

[source: [[deriv-<project>-example]] A-2, S-4]
```

### Sparring-specific rule

When the trigger is a sparring session, **at least one question must
target each parked or unresolved thread** from the session's audit
block. This is how the Tutor closes the loop on what the Theorist
flagged live.

If the audit block lists more parked threads than the 8-question cap
permits, Tutor selects by Theorist-assigned salience (the audit
block's ordering) and notes the omitted threads as a follow-up quiz
candidate in the response packet's "Open issues".

### Enrichment-specific rule

When the trigger is `enrichment` (extract moved to `enriched` or
`saturated`), **at least one question must target a Model fragment
newly added** to the extract by the `apply-enrichment` patch. The
question verifies that [RESEARCHER] recognizes the formal element — symbol,
equation, role in the paper's argument — not merely the plain-English
description.

### Forbidden question shapes

- **Yes/no** unless immediately followed by "explain why."
- **Leading questions** that embed the answer ("Given that A implies
  B, why does B hold?").
- **Multi-part questions** that bundle more than two checks. Split
  them.
- **Questions whose expected answer is not in the source material.**
  The quiz is a comprehension probe, not a research prompt.

---

## 5. Response

[RESEARCHER] answers in the same file under a `## Response` heading, dated.
Free text; LaTeX / inline math allowed. No word count requirement.

[RESEARCHER] may mark a question `skip` with a reason ("I have not read this
source yet"). A `skip` does not fail the question; it lands as tier
`NEW` for that concept in the comprehension-map update.

Multiple answer passes are permitted — [RESEARCHER] can revisit a question
after reading further. The latest pass is the one scored; earlier
passes stay visible as an edit history via the **append-only**
convention (prefix the revised answer with `### Revision
YYYY-MM-DD`).

---

## 6. Scoring

Tutor scores each question individually, then aggregates to a verdict.

### Per-question outcome

For each question, Tutor writes:

```markdown
**Q1 — scoring.**
- Coverage: <full | partial | missed>
- Accuracy: <correct | partially-correct | incorrect>
- Source check: <matches [source] | drifts | contradicts>
- Notes: <one sentence>
```

**Coverage** asks whether [RESEARCHER] addressed what was asked. **Accuracy**
asks whether what he said is true against the source. **Source check**
is the cross-reference — did the answer agree with the cited
location, or did it draw on unstated external memory?

This is **not a grade**. A low-coverage response that nonetheless
surfaces a legitimate objection to the source material is recorded in
the tier map as `FAMILIAR` (understands the space) with a note — not
as `GAP`. The Tutor's job is to map comprehension, not to rank it.

### Concept tier

Each question tests one or more **concepts**, declared in the quiz
frontmatter's `concepts:` field. After scoring, Tutor updates the tier
of each concept in the comprehension map using this ladder:

| Tier | Meaning | Entry condition |
|---|---|---|
| `SOLID` | Can explain and defend the concept from first principles; unprompted recovery of the mechanism. | Full coverage + correct + source-check matches, on two separate quizzes covering the concept. |
| `WORKING` | Can deploy the concept operationally without error. | Full coverage + correct + source-check matches on one quiz. |
| `FAMILIAR` | Recognizes the concept, can state its role, but does not operationally deploy it. | Partial coverage OR partially-correct OR source-check drifts. |
| `GAP` | Aware of the concept but cannot reproduce or apply it. | Missed coverage OR incorrect. |
| `NEW` | Not yet tested in any quiz. | Default on first sighting. |

A concept's tier can move in either direction. A `SOLID` concept can
demote to `FAMILIAR` if a later quiz surfaces a contradiction — the
map records the demotion with a date.

### Verdict (quiz-level)

After all per-question scores, Tutor writes a single verdict line:

- **GREEN** — every tested concept landed in `SOLID` or `WORKING`.
- **YELLOW** — at least one concept landed in `FAMILIAR`; none in
  `GAP`.
- **RED** — at least one concept landed in `GAP`, or the quiz was
  triggered by G9 and the remediation did not move the concept out
  of `GAP`.

The verdict is what appears in the response packet's audit block.

---

## 7. Comprehension map

`store/tutor/comprehension.md` is the running index of concept tiers.
Per `dashboards/comprehension-gaps.md`, the canonical layout
decomposes concepts into one file per concept under
`store/tutor/concepts/<concept-slug>.md` so Dataview can filter by
`tier`. The single-file ledger is an acceptable fallback but loses the
dashboard.

### Per-concept file

```yaml
---
id: concept-<slug>
type: concept
created: YYYY-MM-DD
updated: YYYY-MM-DD
tier: SOLID | WORKING | FAMILIAR | GAP | NEW
last_assessed: YYYY-MM-DD
related:
  - "[[<artifact-id>]]"
  - "[[<artifact-id>]]"
tags: [...]
links:
  upstream:
    - "[[<defining artifact>]]"
  downstream: []
---
```

Body sections:

1. **Definition.** One paragraph. Written on first sighting (tier
   `NEW`).
2. **Tier history.** Append-only list: `YYYY-MM-DD  <old tier> → <new
   tier> (via [[quiz-...]])`.
3. **Open questions.** What remains to be tested. Feeds future quiz
   generation.

### Update protocol

When a quiz scores, for each concept tested:

1. Read the current tier.
2. Apply the tier-entry condition table above to compute the new
   tier.
3. If the tier changes, append a tier-history line with the quiz id.
4. Set `last_assessed: <today>`.
5. Re-save the concept file.

The Archivist's linking pass picks up the quiz → concept edge and the
concept's `links.upstream` to the defining artifact remains intact.

---

## 8. Weakness report

After scoring, Tutor emits a short **weakness report** as the body of
the response packet (in addition to the standard audit block):

```markdown
## Weakness report — <YYYY-MM-DD>

Verdict: GREEN | YELLOW | RED

Concepts moved:
- [[concept-X]] — WORKING → FAMILIAR (question Q3 surfaced a sign error)
- [[concept-Y]] — NEW → SOLID (first sighting, full coverage)

Recommended review targets (ordered):
1. [[ext-cochrane-2023]] §4.2 — concept-X defining text.
2. [[deriv-<project>-example]] — steps S-3..S-5 where the sign error enters.

Remediation:
- Suggest PM open a follow-up Theorist re-read task before Writer touches
  the section citing [[concept-X]].
```

The **Remediation** list is what PM acts on. A YELLOW or RED verdict
on a concept cited in an active paper triggers the Tutor to raise a
PM task ("[RESEARCHER] should reread [[ext-...]] before Writer drafts
section N"). See `phase-gates.md` for the G9 block that fires when
the concept is already being drafted over.

---

## 9. Escalation to PM

Tutor may raise a PM task at any time via the response packet's
**Suggested handoff** field. The tasks Tutor typically raises:

| Pattern | Target agent |
|---|---|
| "[RESEARCHER] should reread [[ext-...]] before section N" | Theorist (re-read task) or author action (no agent work). |
| "Concept [[concept-X]] has tier `GAP` and is cited by drafting paper [[paper-...]]" | PM (G9 phase-gate block). |
| "Parked sparring thread [[arg-...]] has never been re-tested" | Tutor self-task (generate follow-up quiz). |
| "Tier-map has grown stale; full re-scan recommended" | Tutor self-task. |

PM is the one who decides whether to open the task; Tutor only
suggests.

---

## 10. Interactions with other protocols

### `protocol/handoff-format.md`

Task packets that carry Tutor assignments and response packets whose
audit block (Tutor row) summarises the tier-map delta.

### `protocol/phase-gates.md`

Gate B (G9 block) and Gate E (submission requires full Tutor
coverage) depend on the tier ladder defined here.

### `protocol/gap-taxonomy.md`

G9 (stale comprehension) is detected by reading the map this protocol
maintains.

### `protocol/argument-protocol.md`

Tutor reads sparring-thread audit blocks as question-generation
input.

### `protocol/enrichment-loop.md`

Extract `enriched` / `saturated` transitions are Tutor triggers with
an enrichment-specific question rule (§4).

### `protocol/ingestion-spec.md`

Shallow-extract ingestion is a p2 trigger; Model fragments added by
enrichment feed the enrichment-specific questions.

---

## 11. Invariants

1. **No silent close.** A quiz never moves to `status: closed`
   without a scored response from [RESEARCHER]. A quiz that goes 14 days
   without a response is surfaced in the task ledger but not
   auto-closed — the author's attention is the bottleneck, and the
   system must not pretend otherwise.
2. **Source-backed questions only.** Every question carries a
   `[source]` footer pointing at a concrete vault location; unsourced
   questions fail Tutor self-audit.
3. **Tier map is append-only.** Tier changes add a history line; the
   history is never rewritten.
4. **Scoring is public.** Per-question outcomes live in the quiz
   file, not in a private Tutor log. [RESEARCHER] can always read his own
   scoring.
5. **Sparring-trigger coverage.** When the trigger is a sparring
   session, every parked/unresolved thread in the audit block is
   either addressed by at least one question or explicitly listed as
   a deferred follow-up.
6. **G9 primacy.** A Tutor task raised from a G9 block is `priority:
   p0` and preempts any other Tutor queue items.

---

## 12. Non-goals

- **Trigger detection logic** (how the Archivist watches for new
  notes, derivations, etc. and tells PM) — lives in the Archivist's
  post-save hook, specified in `gap-taxonomy.md` and implicit in the
  linking-pass description in `store-schema.md`.
- **Phase-gate blocks** (Writer stops on G9) — `phase-gates.md`.
- **Task packet format** Tutor receives and returns —
  `handoff-format.md`.
- **Argument-thread message format** for sparring threads Tutor
  reads — `argument-protocol.md`.

---

## 13. Cross-references

- `protocol/handoff-format.md` — Tutor task and response packets.
- `protocol/phase-gates.md` — Gate B and Gate E consume tier data.
- `protocol/gap-taxonomy.md` — G9 detection against this map.
- `protocol/argument-protocol.md` — sparring audit-block input.
- `protocol/enrichment-loop.md` — enrichment transitions as Tutor
  triggers.
- `protocol/ingestion-spec.md` — extract-state feeds enrichment
  trigger.
- `protocol/store-schema.md` — concept-file frontmatter conventions.
- `skills/tutor/SKILL.md` — when drafted, implements this protocol.
