# Structural-Gap Taxonomy — Archivist → PM Triggers

**Owners:** Archivist (detection), PM (routing).
**Loaded by:** `skills/archivist/SKILL.md`, `skills/pm/SKILL.md` (when
drafted).
**Status:** Provisional.

**Purpose.** Define what counts as a "structural gap" in the knowledge
vault, how the Archivist detects each one, and which agent PM routes the
gap-fix task to.

The Archivist runs a gap scan **after every save** to the vault and
**on-demand** when PM asks (`"run integrity report"`). Gaps are emitted
as PM tasks, not fixed silently — the PM ledger is the audit trail.

---

## 1. Scope

In scope: detectable structural conditions on vault artifacts (orphans,
unredeemed promises, stale references, broken links, gate violations).

Out of scope: judgements about whether a claim is *correct*, whether a
derivation is *elegant*, whether a critique is *fair* — those are the
Theorist's, Mathematician's, and Critic's calls respectively.

---

## 2. Gap types

### G1 — Orphan claim

**Detect:** a file in `claims/` whose frontmatter has empty
`links.upstream` **and** empty `links.downstream`, **and** has not been
modified in the last 7 days.

**Why it's a gap:** an atomic claim that neither cites upstream support
nor is used by anything downstream is either abandoned or
miscategorized.

**Route to:** Theorist. Action: "link or deprecate (`status: superseded`
or `status: rejected`)."

**Exceptions:** claims with `status: proposed` and age ≤ 7 days are
exempt (cooling-off period for fresh proposals).

---

### G2 — Underived claim

**Detect:** a claim with `status: proposed` that has no file in
`derivations/` listing it in `derives:` frontmatter, **and** the claim's
body contains at least one inline equation or explicit "we show that
..." language implying a derivation exists.

**Why it's a gap:** a load-bearing claim must have an auditable
derivation; the claim is making an unredeemed promise.

**Route to:** Mathematician. Action: "produce derivation per
`derivation-format.md`."

**Exceptions:** claims tagged `type-assumption` (primitive assumptions)
do not require a derivation.

---

### G3 — Uncriticized high-stakes item

**Detect:** any of the following with no file in `arguments/` targeting
it:

- A claim with `status: accepted`.
- A claim labeled `load-bearing` in any paper's outline.
- Any derivation in `derivations/` with `status: audited`.
- Any claim/derivation introducing an extension of [PROJECT] (tag includes
  `[project]-extension`).

**Why it's a gap:** nothing should reach Layer 3 without a recorded
challenge.

**Route to:** Critic. Action: "open argument thread; use Level 2 rigor
per `critique-rigor.md`."

**Exceptions:** items tagged `textbook-result` (reproductions of
canonical derivations from the library) get a Level 1 pass only.

---

### G4 — Uncriticized routine item

**Detect:** a claim with `status: derived` and age > 3 days with no
`arguments/` file targeting it.

**Why it's a gap:** even non-load-bearing claims benefit from a cheap
sanity check before they accumulate downstream.

**Route to:** Critic. Action: "Level 1 review only."

---

### G5 — Uncatalogued citation

**Detect:** a Layer-2 file (claim, derivation, note) or Layer-3 `paper`
containing a citation (e.g. `[[ext-foo-2020]]`, an inline `(Foo 2020)`,
or a BibTeX key in a `.tex` file) that does not resolve to an entry in
`library/catalog.md` or a file in `library/extracts/`.

**Why it's a gap:** every cited source must be in Layer 1 so the
citation traces back to a PDF.

**Route to:** Archivist (self-task). Action: "locate PDF, ingest per
`ingestion-spec.md`, or flag PDF-missing to [RESEARCHER]."

---

### G6 — Stale model

**Detect:** either of:

- (a) A model file in `models/` with `status: superseded` whose
  `links.downstream` still includes claims or derivations that are
  themselves `status: accepted`.
- (b) A model file in `models/` whose `links.upstream` includes an
  extract whose `updated` timestamp **or** Enrichment log shows changes
  newer than the model's own `updated` timestamp — the model may be
  built on Model fragments that have since been refined or corrected.

**Why it's a gap:** the downstream artifact (case a) or the model
itself (case b) may rest on foundations that have shifted underneath
it.

**Route to:** Theorist. Action: case (a) — "either update downstream to
cite the current model version, or mark downstream `status:
superseded`." Case (b) — "diff the cited Model fragments against the
extract's current state; if the change is material, version-bump the
model."

---

### G7 — Broken link

**Detect:** any `[[id]]` in a Layer-2 or Layer-3 file that does not
resolve to an existing file in the vault.

**Why it's a gap:** silent reference rot corrodes the vault.

**Route to:** PM (invariant failure, not self-repair). Action: "raise a
p1 task to the owning agent of the referencing file to either fix the
link (typo) or confirm the target deletion. The Archivist does NOT
silently rewrite references — renames propagate only through an
explicit [RESEARCHER]-authorized migration task."

**Rationale:** silent auto-rewrite of `[[id]]` by the Archivist was
rejected during the Phase-3 Archivist design review. It created a
determinism conflict with `archivist-script-contract.md` invariant 5
(no judgement in scripts) and would have buried rename-vs-delete
decisions inside a mechanical tool. G7 now behaves like any other
invariant failure: loud, logged, routed, waited on.

---

### G8 — Writeup-argument gate violation

**Detect:** a `papers/<slug>/*.tex` file that cites (via BibTeX key or
`[[wikilink]]`) a claim whose argument thread in `arguments/` has
`status: open`.

**Why it's a gap:** the paper is drafting on top of a live controversy.

**Route to:** PM (phase-gate block). Action: "block paper from
compilation; notify [RESEARCHER] that argument `[[arg-...]]` must converge
before Writer continues."

---

### G9 — Stale comprehension

**Detect:** a Tutor comprehension entry at tier `GAP` or `NEW` for a
concept that is now cited in a `papers/<slug>` currently in `status:
drafting`. (Tier `FAMILIAR` and above clears Gate B per
`phase-gates.md`.)

**Why it's a gap:** the paper is about to carry a concept the author
has not yet demonstrated understanding of.

**Route to:** Tutor. Action: "generate questionnaire on the specific
concept before Writer finalizes sections containing it."

---

### G10 — Uningested PDF

**Detect:** a file in `library/pdf/` with no corresponding entry in
`library/extracts/`.

**Why it's a gap:** raw external material is invisible to the rest of
the system until ingested.

**Route to:** Archivist (self-task). Action: "ingest per
`ingestion-spec.md`."

---

### G11 — Stale enrichment

**Detect:** a `library-extract` with `enrichment_state: shallow` whose
`links.downstream` contains **two or more** Layer-2 artifacts (claims,
notes, derivations), **and** the oldest such downstream is older than
14 days.

**Why it's a gap:** multiple downstream artifacts now lean on a
shallow-only extract; the Theorist should consider whether deeper pages
of the source PDF would change those downstreams' framing. This is the
trigger that activates the enrichment loop on accumulated demand,
rather than on each new citation.

**Route to:** Theorist. Action: "evaluate per `enrichment-loop.md` §4
sufficiency check; if a deeper read is warranted, emit an
`extract-enrichment-proposal` packet to PM."

**Exceptions:**

- Extracts with `enrichment_state: enriched` or `saturated` are exempt
  (they already absorbed enrichment effort).
- Extracts whose downstream count is exactly one are exempt — single
  use does not justify re-spending the page budget.
- Extracts under loop-breaker cooldown per `enrichment-loop.md` §9 are
  exempt until the cooldown window expires.

---

## 3. Gap report format

After each scan the Archivist appends to `store/pm/tasks.md` and emits a
summary comment in `store/index.md`:

```
## Integrity report — <ISO timestamp>

- G1 Orphan claim: [[claim-foo]] (age 12d) → Theorist
- G3 Uncriticized high-stakes: [[deriv-<project>-example]] → Critic (L2)
- G10 Uningested PDF: cochrane-2023-ftpl-extended.pdf → Archivist self-task
- G11 Stale enrichment: [[ext-<source>-<year>-<topic>]] (3 downstream, oldest 21d) → Theorist
```

---

## 4. Thresholds (tunable, current defaults)

| Threshold | Default | Used by |
|---|---|---|
| Orphan cooling-off period | 7 days | G1 |
| Routine-critique review window | 3 days | G4 |
| Stale-comprehension trigger window | on paper entering `drafting` | G9 |
| Stale-enrichment downstream count | ≥ 2 | G11 |
| Stale-enrichment age window | 14 days | G11 |

Threshold changes land in this file; re-sync with `scripts/sync-protocols.sh`.

---

## 5. Interactions with other protocols

### `protocol/ingestion-spec.md`

G5, G6, G10, G11 all reference fields defined there: `enrichment_state`,
the Enrichment log, Model fragments, and the `updated` frontmatter
timestamp. A schema change to extracts requires re-checking these
detectors.

### `protocol/enrichment-loop.md`

G11 is the trigger that activates the loop on accumulated demand. The
loop's saturation flag and cooldown rules (`enrichment-loop.md` §9)
suppress re-firing of G11 on extracts that have already absorbed effort
or are inside their cooldown window.

### `protocol/handoff-format.md`

Each gap routes via a handoff packet whose `gap_trigger` field carries
the gap code (`G1` … `G11`). Format and required fields per
`handoff-format.md`.

### `protocol/phase-gates.md`

G8 and G9 are the structural feeders for Gate D (Writer drafting →
compile) and Gate B (handoff acceptance for Tutor) respectively.

### `protocol/argument-protocol.md`

G3 and G4 trigger argument-thread creation; the Critic's L1 vs. L2
choice is governed by `critique-rigor.md`, not here.

---

## 6. Invariants

1. **Detection is mechanical.** Every detector is a script-implementable
   predicate over frontmatter fields, link sets, and timestamps. No
   detector calls an LLM.
2. **Gaps route, never auto-fix.** The Archivist emits a PM task; the
   target agent does the work. The two exceptions (G5, G10) route to
   the Archivist itself but still pass through PM as a logged
   self-task.
3. **No silent rewrites.** G7 specifically forbids auto-renaming of
   `[[id]]` references; renames go through a [RESEARCHER]-authorized migration
   task.
4. **Closed gap-code list.** G-codes are added only by editing this
   file; ad-hoc gap codes in PM tickets are an integrity violation.

---

## 7. Non-gaps (explicitly NOT triggers)

- **Disagreements between claims** — that's a Theorist research
  question, not a structural gap.
- **Open argument threads in general** — only a problem when gated by
  G3/G4/G8.
- **Drafts-in-progress (`status: draft`)** — the whole point of draft
  status is to exempt the item from most gap rules. Only G10
  (uningested) and G7 (broken link) fire on draft-status items.
- **First-citation enrichment trigger** — G11 fires only on
  accumulated demand (≥ 2 downstream), never on the first citation;
  forcing enrichment on every citation would defeat the loop's
  budget-control purpose.

---

## 8. Cross-references

- `protocol/ingestion-spec.md` — extract schema this file's detectors
  read (patched).
- `protocol/enrichment-loop.md` — defines the saturation, cooldown, and
  rate-ceiling rules that govern G11 (patched).
- `protocol/handoff-format.md` — packet format that carries
  `gap_trigger` (patched).
- `protocol/phase-gates.md` — gates fed by G8 and G9.
- `protocol/argument-protocol.md` — thread shape consumed by G3/G4
  routing.
- `protocol/critique-rigor.md` — L1/L2 selection for G3/G4 routes.
- `protocol/store-schema.md` — universal frontmatter and link
  conventions all detectors rely on.
- `skills/archivist/SKILL.md` — implements the scan dispatch.
- `skills/pm/SKILL.md` — when drafted, consumes gap reports and routes
  per the Route-to column.
