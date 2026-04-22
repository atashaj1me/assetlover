# Ingestion Spec — Layer-1 Library Extracts

**Owners:** Archivist (authoring + integrity checks), Theorist (enrichment
proposals via `protocol/enrichment-loop.md`).
**Loaded by:** `skills/archivist/SKILL.md`, `skills/theorist/SKILL.md`.
**Status:** Provisional.

**Purpose.** Define the file format the Archivist produces when a new PDF
lands in `store/library/pdf/` — a **technical-at-ingestion, deepening-on-use**
index card that other agents can find, link, and grow. This protocol sets the
schema; the lifecycle that grows an extract from `shallow` → `enriched` →
`saturated` lives in `protocol/enrichment-loop.md` (patched in the same
change set).

---

## 1. Scope

Ingestion reads **only** the easily-locatable high-signal sections of a paper:

- Abstract (verbatim).
- Author-declared keywords, if present.
- Introduction (first 1–2 pages or first section).
- Conclusion (last section).
- Setup / model section — declarations only (agents, constraints, information
  structure, equilibrium concept), not the derivations.
- Page numbers visible in the table of contents or section headers.

Ingestion does NOT:

- Read full proofs, appendices, or robustness sections (that's enrichment).
- Reformulate the paper's results in vault-canonical notation (that's the
  Theorist's technical note).
- Propose critiques (that's the Critic).

If the PDF has no OCR layer, the Archivist emits a PM task asking for a
re-OCR'd copy and stops — no partial extract is created.

**The shallow-but-technical rule.** Ingestion is *shallow* in coverage (only
the listed sections) but *technical* in vocabulary. The Archivist must speak
formal economics — write FOC, transversality, no-Ponzi, AR(1) shock as the
paper writes them, page-anchored. Plain-English paraphrases of technical
content are forbidden in the body sections that carry math (Key ideas,
Setup, Model fragments). This is what gives the Theorist enough signal to
decide whether a deeper read is worth the page budget.

---

## 2. Output file

One `store/library/extracts/<id>.md` per source PDF. Filename equals `id`.

---

## 3. Frontmatter

```yaml
---
id: ext-<author>-<year>-<slug>
type: library-extract
source_pdf: ../pdf/<filename>.pdf      # relative path from extracts/
authors: [<Last, First>, ...]
year: YYYY
venue: <journal | working paper series | book | chapter>
doi_or_url: <if available>
bibtex_key: <author><year><short-title>  # used by Writer's master.bib
tags: [<topical: ftpl, asset-pricing, dsge, ha-hank, ...>]
status: ingested                        # ingested | archived
enrichment_state: shallow               # shallow | enriched | saturated
created: YYYY-MM-DD
updated: YYYY-MM-DD
links:
  upstream: []                          # leaf node — no vault upstream
  downstream: []                        # populated by Archivist linking pass
---
```

`status` tracks the universal lifecycle (still in active use vs. archived).
`enrichment_state` tracks where the file sits in the enrichment loop. New
extracts ship `status: ingested`, `enrichment_state: shallow`. Both fields
are mutated only by Archivist dispatches; no other agent edits frontmatter
directly.

---

## 4. Body sections

All ten sections present in this order. Sections that have no content yet
ship with their header and a single `_(none yet)_` line — never absent.

### `## Abstract (verbatim)`

Copied exactly from the PDF, including any author-supplied italics. Quote
marks around the block.

### `## Keywords`

Five to ten items, one line, comma-separated. Prefer author-provided
keywords. If none, the Archivist selects topical terms from title +
abstract + conclusion.

### `## Key ideas (technical)`

Three to seven bullets. Each bullet:

- States the idea in **technical economics** vocabulary, not plain
  English. Use the paper's own symbols where the symbol carries meaning
  (Q, B, M/P, π, β, …).
- Names the **mechanism** in one phrase (e.g., "Euler-equation pin-down
  of price level via real debt valuation").
- Includes a **formal expression** when the idea is an equation, identity,
  or condition: a single line of math in the paper's notation.
- Carries a **page anchor**: `— p. <n>` or `— pp. <m>–<n>`.
- Drawn from abstract + intro + conclusion only.

Example bullet:
`- Government valuation equation: B/P = Σ E[β^t s_t]; ties price level
to expected real surpluses, not money supply — p. 4.`

### `## Setup (technical)`

The paper's setup as the paper writes it, page-anchored to the section
where each line appears:

- Agents and their objectives — one line each, in the paper's notation.
- Constraints (budget, production, market clearing) — one line each.
- Information structure / shocks — one line.
- Equilibrium concept — one line, if stated.

If the paper does not declare one of these, mark it `(not stated)`.
Faithful to the paper's notation — no translation; the Theorist's
technical note does the translation.

### `## Notation cheat-sheet`

Two-column table of the paper's primary symbols and their one-line
meanings, as used in the abstract, intro, setup, and Model fragments
sections. This table is what the Theorist will translate into the
vault's canonical notation.

| Symbol | Meaning (as in this paper) | First appears |
| ------ | -------------------------- | ------------- |
| —      | —                          | p. —          |

### `## Model fragments`

Page-anchored formal model elements **as the paper writes them**, cited
not derived:

- Objective function.
- Budget / resource constraints.
- First-order conditions, Euler equations, transversality / no-Ponzi
  conditions.
- Pricing kernels, valuation equations.
- Shock processes (AR(1), Markov chains, etc.).

Each fragment is a code block tagged with the page:

```
[p. 7]  max E_0 Σ β^t u(c_t)  s.t.  c_t + b_{t+1}/(1+r) = y_t + b_t
```

The Archivist transcribes; it does not derive, simplify, or interpret.
A fragment that requires algebra to extract from the page is flagged
for the Theorist via an enrichment proposal — not extracted at
ingestion.

### `## Page-anchored quotes`

Three to ten verbatim quotes the Archivist judged most useful as anchors
— definitions, core assumptions, headline results. Each quote tagged
with page number:

```
> "<verbatim>" — p. <n>
```

### `## Related work in this vault`

Populated by the Archivist linking pass. Each item is a `[[wikilink]]`
to another extract, claim, or note, with a one-line reason:

```
- [[ext-<source>-<year>-<topic>]] — shares FTPL valuation equation framing.
- [[claim-<project>-example]] — this paper's §4 supports the LUR term.
```

### `## Suggested links (Archivist)`

Machine-proposed links awaiting human confirmation. Authored only by the
Archivist linking pass, never edited by other agents. [RESEARCHER] or the
Theorist promotes accepted suggestions into `## Related work in this
vault` and removes rejected ones.

### `## Enrichment log`

Append-only, populated **only** by the Archivist's `apply-enrichment`
dispatch (see `protocol/enrichment-loop.md` §7). Each entry records one
applied enrichment patch:

```
- 2026-04-21 · enriched · pages 12–18 · +3 model fragments, +2 cheat-sheet rows
  · proposal: theorist-ext-<source>-<year>-<topic>-001 · delta_estimate: 0.18
- 2026-04-23 · saturated · pages 33–40 · +1 model fragment, +0 cheat-sheet rows
  · proposal: theorist-ext-<source>-<year>-<topic>-002 · delta_estimate: 0.04
```

Hand-edits to this log are an integrity violation.

---

## 5. Lifecycle states

| `enrichment_state` | Set by | Meaning |
|---|---|---|
| `shallow` | Archivist `ingest` (new file) | Only the sections from §1 read. Theorist may propose enrichment. |
| `enriched` | Archivist `apply-enrichment`, when `delta_estimate ≥ 0.05` | Deeper sections incorporated; further proposals allowed. |
| `saturated` | Archivist `apply-enrichment`, when `delta_estimate < 0.05` | Marginal returns exhausted; further proposals require user override per `enrichment-loop.md` §2. |

State transitions are one-directional: `shallow` → `enriched` → `saturated`.
A file does not regress to a lower state. Full re-ingestion (e.g., new PDF
revision) creates a fresh extract under a new `id`.

---

## 6. Integrity checks the Archivist runs after ingestion

1. `source_pdf` resolves to a file that exists.
2. `bibtex_key` is unique across the vault (no two extracts share a key).
3. At least one `tags` entry.
4. All ten body sections present (empty-but-headered is acceptable for
   `Related work`, `Suggested links`, and `Enrichment log` at ingestion;
   the other seven must carry content).
5. Filename matches `<id>.md`.
6. No content outside the ten defined sections except the frontmatter.
7. `enrichment_state: shallow` and `status: ingested` at first write.
8. Every page anchor in Key ideas, Setup, Notation cheat-sheet, Model
   fragments, and Page-anchored quotes resolves to a page number within
   the PDF's actual page range.

Failures raise an Archivist self-repair task before the extract is
announced to the rest of the vault.

---

## 7. Interactions with other protocols

### `protocol/enrichment-loop.md`

Defines how `enrichment_state` advances. The Theorist proposes; PM
gates; the Archivist's `apply-enrichment` dispatch is the only writer
that mutates `enrichment_state` and appends to the Enrichment log. Page
budgets (3 / 7 / 15) are set there, not here.

### `protocol/gap-taxonomy.md`

Gap code `G11 (stale enrichment)` fires when an extract's
`enrichment_state` is `shallow` but downstream claims or notes citing it
have changed — see `gap-taxonomy.md` (patched). Gap code `G6 (stale
model)` extends to validate that Model fragments cited by a vault model
still match the latest enrichment.

### `protocol/handoff-format.md`

The `extract-enrichment-proposal` packet (Theorist → PM) and the
`apply-enrichment` response packet (Archivist → PM) are defined in
`handoff-format.md` (patched). Both reference this spec for what fields
land in which body section.

### `protocol/phase-gates.md`

Gate F requires a `light`-tier sufficiency check before a `deep`-tier
Theorist `synthesize` task runs against a `shallow` extract. Gate D
refuses paper compilation when a cited Model fragment / Notation
cheat-sheet row lives on a `shallow` extract (see `phase-gates.md`,
patched).

### `protocol/archivist-script-contract.md`

The `apply-enrichment` script command is defined in
`archivist-script-contract.md` (patched). Its JSON I/O matches the
patch fields produced by the Theorist.

---

## 8. Invariants

1. **Ten sections, in order.** Body section count and order are fixed.
   Adding or reordering a section requires a change to this protocol,
   not a per-file deviation.
2. **Page anchors are mandatory** in every section that carries math
   (Key ideas, Setup, Notation cheat-sheet, Model fragments,
   Page-anchored quotes).
3. **Enrichment log is append-only** and written only by
   `apply-enrichment`. Hand-edits are integrity violations.
4. **No translation at ingestion.** The Archivist transcribes the
   paper's notation; vault-canonical notation appears only in the
   Theorist's technical note.
5. **Shallow-but-technical.** Plain-English paraphrases of technical
   content are forbidden in Key ideas, Setup, and Model fragments.
6. **One extract per source PDF.** A new edition or revision gets a new
   `id`, not an in-place rewrite.

---

## 9. Non-goals

- **Summaries in [RESEARCHER]'s notation** — Theorist's job (`notes/`).
- **Derivations or proofs** — Mathematician's job (`derivations/`).
- **Critiques of the paper** — Critic's job (`arguments/`).
- **Quality judgements** ("good paper" / "aligned with [PROJECT]") —
  Theorist or [RESEARCHER].
- **Deep-read content at ingestion** — that's the enrichment loop.

An extract is a **card in a filing cabinet**: locatable, linked, and
just rich enough — in the paper's own technical vocabulary — to decide
whether to pull the full PDF.

---

## 10. Cross-references

- `protocol/enrichment-loop.md` — lifecycle that drives
  `enrichment_state` transitions (patched).
- `protocol/gap-taxonomy.md` — G6 / G11 detect stale enrichment
  (patched).
- `protocol/handoff-format.md` — packet shapes for enrichment proposals
  and applies (patched).
- `protocol/phase-gates.md` — Gate B uses `enrichment_state` for
  Theorist task acceptance (patched).
- `protocol/archivist-script-contract.md` — script-side contract for
  `apply-enrichment` (patched).
- `protocol/store-schema.md` — universal frontmatter and linking
  conventions this spec inherits.
- `skills/archivist/SKILL.md` — when revised, dispatches `ingest`,
  `link`, and `apply-enrichment` per this spec.
- `skills/theorist/SKILL.md` — `synthesize` reads extracts and may emit
  enrichment proposals.
