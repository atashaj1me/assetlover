# Enrichment Loop Protocol

**Owners:** Theorist (proposer) · PM (reviewer / budget-setter / user-gate) · Archivist (applier).
**Loaded by:** `skills/theorist/SKILL.md`, `skills/archivist/SKILL.md`, `skills/pm/SKILL.md` (when drafted).
**Status:** Provisional.

**Purpose.** Specify how a Layer-1 extract deepens over its lifetime as
the Theorist engages with the source paper, while bounding the loop so
that token cost is finite, write authority stays with the Archivist,
and the user ([RESEARCHER]) is the only party that can grant cross-cutting
budget extensions.

This protocol is the canonical contract for the Theorist–Archivist pair.
Sibling protocol patches that follow from it are listed in §10.

---

## 1. The pair and the loop

Layer-1 extracts are written shallow at ingestion (per
`ingestion-spec.md`) and **deepen on use**. An extract is not a static
index card; it is the substrate of the Theorist's working knowledge of
the paper. As the Theorist engages with the paper across multiple
research tasks, each engagement may surface technical content (notation,
model fragments, key derivation steps, page anchors) that future
engagements should not re-derive from the PDF.

The pair, with strict role separation:

- **Archivist** — the page-anchored search engine. Owns Layer 1.
  Recognizes what is *in* the paper in technical-economics vocabulary
  (not plain-English summary). Does not theorize. Hands content to
  other agents, especially Theorist, with page anchors. Knows where
  things are; does not interpret what they mean for the research.
- **Theorist** — the only agent that reads the PDF for synthesis.
  Proposes extract enrichments as a side-effect of `synthesize`.
  **Never writes to the extract directly.**
- **PM** — sets the per-task page budget; reviews every enrichment
  proposal before it lands; gates the user ([RESEARCHER]) for partial-rescan
  budget approvals.

The flow:

```
Archivist    PM            Theorist          Archivist     PM       User
   │          │                │                │           │         │
   │ ingest   │                │                │           │         │
   ├─────────►│                │                │           │         │
   │ shallow  │                │                │           │         │
   │ extract  │                │                │           │         │
   │          │ synthesize     │                │           │         │
   │          ├───────────────►│                │           │         │
   │          │ + budget tier  │                │           │         │
   │          │                │ read extract   │           │         │
   │          │                │ sufficiency?   │           │         │
   │          │                │ optional: PDF  │           │         │
   │          │                │ within budget  │           │         │
   │          │ note +         │                │           │         │
   │          │ enrichment     │                │           │         │
   │          │◄───────────────┤                │           │         │
   │          │ PM review:     │                │           │         │
   │          │ apply/amend/   │                │           │         │
   │          │ reject         │                │           │         │
   │          ├───────────────────────────────► │           │         │
   │          │                │                │ apply-    │         │
   │          │                │                │ enrichment│         │
   │          │                │                │ (Archivist│         │
   │          │                │                │ merges)   │         │
   │          │ if rescan budget needed:        │           │         │
   │          ├───────────────────────────────────────────► │ approve │
   │          │ short report + reasoning                    │ y/n     │
   │          │◄─────────────────────────────────────────── │         │
```

---

## 2. Extract lifecycle states

Every extract carries `enrichment_state ∈ {shallow, enriched, saturated}`
in its frontmatter.

| State | Set by | Meaning |
|---|---|---|
| `shallow` | Archivist `ingest` | Initial state. Extract is the result of ingestion only. |
| `enriched` | Archivist `apply-enrichment` | At least one enrichment patch has been applied; latest delta above the saturation threshold. |
| `saturated` | Archivist `apply-enrichment` | Most recent enrichment delta fell below the saturation threshold. **Refuses further enrichment** without explicit override. |

**Saturation threshold (default).** An enrichment patch with
`delta_estimate < 0.05` (less than 5% new content vs. current extract)
flips the state to `saturated`. The threshold is tunable per project
in `store/.config/enrichment.yml` (Phase 4).

**Override path.** PM may emit a one-shot `enrichment-override` task
with written justification to apply enrichment to a saturated extract.
Logged in `pm/tasks.md`. The override does **not** flip the state back
to `enriched` — it is a single-shot exception that lets one further
patch land while leaving the saturated flag in place.

---

## 3. Page-budget tiers (PM-set, per task)

Theorist's PDF read on a `synthesize` task is bounded by a tier set by
PM at task creation. Three tiers, **no free-form values**:

| Tier | Pages | Use when |
|---|---|---|
| `light` | 3 | Quick lookup / sanity check / clarifying a single claim. |
| `standard` | 7 | Standard synthesis task. **Default tier when PM is unsure.** |
| `deep` | 15 | Deep dive — extending a model, introducing a new mechanism, paper is high-leverage for current research. |

The tier enters the task packet (per `handoff-format.md`):

```yaml
pdf_page_budget:
  tier: standard
  pages: 7
```

**Budget exhaustion.** Theorist hits the page budget → halts and emits
a `budget-exhausted` packet to PM. PM may grant a one-time bump to the
next tier (`light → standard`, `standard → deep`) with written
reasoning logged in `pm/tasks.md`. A second bump on the same
`(task, extract)` pair is refused; PM must close the task and
re-dispatch as a fresh task with a fresh budget if the deeper read is
genuinely essential.

**Deep tier is not infinite.** A `deep` task that exhausts 15 pages
does **not** auto-escalate; it raises a `pdf-budget-insufficient` flag
that PM surfaces to the user. There is no `extra-deep` tier.

---

## 4. The sufficiency check (mandatory; post-extract / pre-PDF)

Every Theorist `synthesize` task **must** emit a sufficiency check
after reading the extract and before opening the PDF. Format inline at
the top of the note draft:

```markdown
## Sufficiency check (pre-PDF)

Task: <restated in 1 sentence>
Extract read: [[ext-<slug>]]
Extract state: shallow | enriched | saturated
Decision: PROCEED-WITHOUT-PDF | OPEN-PDF
If OPEN-PDF, declared scope:
  - Sections: 3.2, 4.1
  - Pages: 14–18, 22
  - Reason per scope: "needs the full TVC derivation, only summarized in extract"
Estimated pages: <N>  ← must be ≤ pdf_page_budget.pages
```

**Pre-budget halt.** If `Estimated pages > budget`, Theorist halts
immediately and emits `budget-insufficient-at-plan` to PM. **Does not
start reading the PDF.** This catches budget mismatches before tokens
are spent on a doomed task.

**Higher bar for enriched / saturated extracts.** If the extract is
`enriched` or `saturated`, the sufficiency check has a higher bar to
choose `OPEN-PDF`: Theorist must declare what specifically the enriched
extract does not cover. Generic reasons like "I want to verify" or
"to be thorough" are not sufficient — the declaration must point at a
named gap.

---

## 5. The `extract-enrichment-proposal` packet

Emitted by Theorist as a side-effect of `synthesize`, alongside the
note. **One proposal per task** (multiple sections, single proposal).
Theorist may emit zero proposals if no enrichment is warranted —
proposals are not mandatory.

```yaml
proposal_id: enrich-<ext-slug>-<YYYYMMDD-HHMM>
target_extract: "[[ext-<slug>]]"
source_note: "[[note-<slug>]]"
source_task: task-<id>
proposer: theorist
delta_estimate: 0.12   # fraction of new content vs. current extract; Theorist self-reports

additions:
  - section: "Notation & assumptions (technical)"
    entry: |
      Stochastic SDF M_{t+1}: paper writes m_{t+1} (italic m).
      Translates to canonical [[notation-sdf]].
      Type: random variable, ℝ_+, defined on (Ω, ℱ, P).
    pages: [14]

  - section: "Key ideas (technical)"
    entry: |
      Modified TVC under stochastic LUR revenue: paper derives
      lim_{T→∞} E_t[M_{t,T} · B_T] = 0 in Section 3.2.
      Mechanism: stochastic discount factor under heterogeneous beliefs.
    pages: [17, 18, 19]

  - section: "Model fragments"
    entry: |
      Household problem (paper eq 4–7): max E_t Σ β^s u(c_{t+s})
      s.t. budget constraint with stochastic LUR revenue τ_{t+s}^L.
      Page-anchored: derivation 17–18; closure condition 19.
    pages: [17, 18, 19]

corrections:   # optional; structurally distinct from additions
  - section: "Notation & assumptions (technical)"
    original: "<verbatim string from current extract>"
    corrected: "<corrected text>"
    justification: "Original mis-attributed sign on the SDF; paper uses negative covariance convention."
    pages: [12]
```

**Schema rules** (Archivist's mechanical validator enforces):

- `delta_estimate ∈ [0, 1]`.
- All `pages` references must fall within the source PDF's page count.
- `section` values must match canonical sections from
  `ingestion-spec.md`.
- Additions cannot overwrite the `## Abstract (verbatim)` section.
- Corrections must include both `original` (verbatim string) and
  `corrected` strings; no append-style corrections.
- Both `additions` and `corrections` may be empty arrays, but at least
  one of the two must contain entries (an empty proposal is rejected).

---

## 6. PM review (mandatory gate before Archivist applies)

Per Q6, **every** enrichment proposal goes through PM review before
Archivist `apply-enrichment` runs. PM's review checks:

1. **Scope drift.** Is the proposal about the source paper, or has
   Theorist included synthesis content that belongs in the note? If
   the latter, amend.
2. **Cross-task pattern.** Has the same extract received N proposals
   recently from N different tasks? If so, PM consolidates or rejects
   to prevent fragmented enrichment history.
3. **Saturation forecast.** If the current state is `enriched` and the
   delta is low, PM may apply-and-saturate, or reject and ask Theorist
   to consolidate with prior enrichments.
4. **Rescan budget pre-check.** Will applying this trigger a partial
   gap rescan (per §8)? If yes and the budget is non-trivial, PM emits
   the short user-report (per §8) **before** approving the patch, so
   the patch and the rescan land as one ratified unit.

PM's review emits exactly one of three verdicts:

```yaml
review_id: review-<proposal-id>
verdict: apply | amend | reject
reasoning: <1–3 sentences>
amend_directives:   # only if verdict=amend
  - <specific instruction back to Theorist>
```

- `apply` → Archivist runs `apply-enrichment` (§7).
- `amend` → proposal returns to Theorist with directives; Theorist
  re-emits a new proposal (new `proposal_id`).
- `reject` → proposal logged in `pm/tasks.md`, no extract change.

**PM does not edit the proposal itself.** Amend means "Theorist
re-emits"; PM never rewrites Theorist's content.

---

## 7. Archivist `apply-enrichment` dispatch

Triggered by PM verdict `apply`. Archivist's role here is mechanical
+ schema-enforcement; the semantic gate already ran at PM review.

Steps, in order:

1. **Validate** the proposal against the §5 schema. On schema
   violation, return `verdict: schema-fail` to PM (no extract change).
2. **Merge** additions into the named sections of the extract,
   preserving canonical section order from `ingestion-spec.md`.
   Multiple additions to the same section append in the order given.
3. **Apply** corrections via verbatim string replacement; preserves
   surrounding context.
4. **Append** to the extract's `## Enrichment log` section:

   ```markdown
   ### Enrichment <YYYY-MM-DD-HHMM>
   - proposal: enrich-<id>
   - source_note: [[note-<slug>]]
   - source_task: task-<id>
   - delta_estimate: 0.12
   - sections_touched: [Notation & assumptions (technical), Key ideas (technical), Model fragments]
   - PM_review: review-<id>
   ```

5. **Compute new state.** If `delta_estimate < 0.05`, set
   `enrichment_state: saturated`; otherwise set `enriched`.
6. **Bump** `updated:` on the extract (content change per
   `store-schema.md`'s `updated:` semantics).
7. **Return** typed JSON packet to PM:

   ```yaml
   apply_id: apply-<proposal-id>
   status: applied
   new_state: enriched | saturated
   bumped: updated
   rescan_required: true | false
   ```

The `rescan_required` flag is computed mechanically: any addition or
correction touching `Notation & assumptions (technical)`, `Key ideas
(technical)`, or `Model fragments` sets `rescan_required: true`.
Quote-only additions or anchor-only additions to other sections do not.

---

## 8. Partial gap-rescan with user-gate (Q5 amendment)

When an enrichment bump sets `rescan_required: true`, PM does **NOT**
immediately schedule the rescan. PM emits a short user report to [RESEARCHER]:

```markdown
## Rescan budget request — extract [[ext-<slug>]]

**Trigger:** Enrichment <YYYY-MM-DD-HHMM> added technical content to
sections: <list>.

**Proposed scans:**
1. Re-run link-pass on modified sections (mechanical, ~free).
2. Re-run suggested-links over the new "Key ideas (technical)"
   entries (LLM, est. ~3K tokens).
3. Re-run notation-canon check on new symbols (LLM, est. ~1K tokens).

**Total estimated cost:** ~4K tokens.

**Recommendation:** approve / partial-approve / defer.

**Reasoning:** <1–2 sentences on why this rescan matters now; or why
deferring is safe (e.g., "only one downstream claim links here; rescan
can wait for the next batch").>
```

[RESEARCHER] replies `approve | partial:<scan numbers> | defer`. PM acts
accordingly:

- `approve` → all scans run.
- `partial:1,3` → only the named scans run; remainder stays pending.
- `defer` → no scans run now. PM sets a `pending_rescan` flag on the
  extract; the next enrichment proposal on the same extract surfaces
  the deferred rescan in §6 step 4 of PM's review.

The mechanical link-pass (scan 1 in the example) is always free of
token cost and runs regardless of approval, since it is script-side.
The user-gate is for the LLM-driven scans only.

---

## 9. Loop-breakers

Per Q4 (combined cooldown + saturation), three structural breakers
operate together:

**Hard cooldown.** A `synthesize` task on the same `target_extract` is
**refused by PM** if the prior task on that extract closed within the
last **24 hours**, unless the prior outcome was `budget-exhausted` or
`budget-insufficient-at-plan`. Cooldown is per-extract, not per-task.

**Saturation flag.** Per §2, a saturated extract refuses further
enrichment proposals at PM review (PM rejects with reason
`extract-saturated`). The override path (§2) is the only way through,
and the override is single-shot — it does not unset the saturated
flag.

**Rate ceiling (belt-and-braces).** No more than **5 enrichment
proposals applied** to the same extract within any rolling 7-day
window, regardless of state. Hitting the ceiling auto-flips the
extract to `saturated`.

---

## 10. Interactions with other protocols

### `ingestion-spec.md` (patched in same change set)

New canonical sections in the extract, replacing the previous
plain-English summary sections:

- `## Notation & assumptions (technical)` — replaces "Notation &
  assumptions (surface-level)". Page-anchored. Technical economics
  vocabulary, not plain English. Captures every symbol the paper
  declares and every assumption the paper invokes by name.
- `## Key ideas (technical)` — replaces "Key ideas". Each entry names
  the mechanism in technical terms and points at the formal expression
  where the paper provides one. Page-anchored.
- `## Model fragments` — **new section**. Captures formal model
  elements as the paper writes them: objective function, constraint
  set, FOCs/Bellman/Lagrangian as cited (not derived — derivation
  belongs to Mathematician). Page-anchored.
- `## Enrichment log` — **new section**, populated only by
  `apply-enrichment`. Append-only.

The shallow-on-purpose principle is reframed, not abandoned:
**shallow at ingestion** (no Theorist-style synthesis), **technical at
ingestion** (Archivist must speak the vocabulary), **deepening on use**
(via this protocol).

### `gap-taxonomy.md` (patched in same change set)

- G6 (schema invariants) extended to validate the four new section
  shapes.
- New gap code **G11 (stale enrichment)**: an extract with
  `enrichment_state: enriched` whose latest enrichment is older than
  N days while N+ new claims have been opened citing it. PM-routed.

### `handoff-format.md` (patched in same change set)

- Task packet from PM to Theorist gains the `pdf_page_budget` field
  (§3).
- Response packet from Theorist gains optional `enrichment_proposal`
  (§5).
- New PM review packet (§6).
- New Archivist `apply-enrichment` response packet (§7).
- New PM-to-user `rescan-budget-request` report (§8).

### `argument-protocol.md`

Unchanged. Sparring sessions can trigger enrichment via the same
mechanism — `respond-to-thread` follow-up tasks may include enrichment
proposals routed through PM review like any other.

### `tutor-questionnaire.md`

**Enrichment bumps do NOT trigger Tutor.** The note that prompted the
enrichment is itself a Tutor trigger; double-firing on the extract
update would burn tokens for no comprehension gain. Tutor's trigger
list is unchanged.

### `phase-gates.md`

Gate B (release to Writer) gains a check: any extract cited by the
paper's claims must not be in `enrichment_state: shallow`. Shallow
extracts cited in a paper are a soft gate failure — PM raises a task
to either upgrade to enriched or annotate why shallow is acceptable
for this paper.

### `archivist-script-contract.md`

`apply-enrichment` is an **agent-side dispatch**, not a script command.
The mechanical validator inside it (§7 step 1) is in-agent script
emulation; if extracted to `scripts/archivist/` in Phase 4, it follows
the contract's deterministic / idempotent / no-LLM rules.

---

## 11. Non-goals

- **Not a replacement for ingestion.** Initial ingestion remains the
  Archivist's responsibility per `ingestion-spec.md`. Enrichment only
  augments after ingestion.
- **Not a way for Theorist to write to other Layer-1 artifacts.**
  Enrichment is scoped to the named `target_extract`. Catalog edits,
  bibtex changes, related-work cross-refs all stay with Archivist's
  primary dispatches.
- **Not a synthesis channel.** Enrichment captures what is *in the
  paper* (page-anchored), not what Theorist concludes from the paper.
  Conclusions belong in the note, claims belong in `claims/`,
  derivations in `derivations/`.
- **Not a back-door PM-bypass.** Sparring is the only PM-bypass in the
  system. Enrichment proposals always route through PM review (§6).
- **Not a replacement for human judgement.** The user-gate (§8) exists
  precisely because mechanical token-budget rules cannot decide which
  rescans matter for the live research direction.

---

## 12. Cross-references

- `protocol/ingestion-spec.md` — extract section schema (patched).
- `protocol/handoff-format.md` — packet shapes (patched).
- `protocol/gap-taxonomy.md` — G11 stale enrichment (patched).
- `protocol/store-schema.md` — `updated:` semantics, frontmatter rules.
- `protocol/archivist-script-contract.md` — `apply-enrichment` is
  agent-side, not script-side.
- `protocol/phase-gates.md` — Gate B shallow-extract check (patched).
- `skills/theorist/SKILL.md` — `synthesize` checkpoint discipline
  (patched).
- `skills/archivist/SKILL.md` — `ingest` upgraded to technical
  extraction; `apply-enrichment` dispatch defined (patched).
- `skills/pm/SKILL.md` — when drafted, inherits the budget-setter
  and patch-reviewer roles defined here.
