# Store Schema — the Three-Layer Knowledge Vault

**Owners:** Archivist (enforcement), every other agent (consumer).
**Loaded by:** every `skills/<agent>/SKILL.md`.
**Status:** Provisional.

**Purpose.** Define the contract every agent in the system obeys — the
directory layout, universal frontmatter, status vocabulary, ID
convention, and linking rules for the three-layer knowledge vault. The
Archivist enforces this schema; every other agent reads and writes
through it.

---

## 1. Scope

In scope: directory layout under `store/`, universal frontmatter on
every Layer-2 artifact and Layer-1 extract, status vocabulary per
type, ID convention, linking rules, and the Archivist's per-save
linking pass.

Out of scope: per-artifact content formats (those live in each
artifact's own protocol — `ingestion-spec.md` for extracts,
`argument-protocol.md` for threads, etc.), phase-gate transitions
(`phase-gates.md`), rigor levels (`critique-rigor.md`), enrichment
lifecycle (`enrichment-loop.md`).

---

## 2. Layout

At the root of an instantiated project:

```
store/
├── library/                # LAYER 1 — external knowledge
│   ├── pdf/                #   original PDFs (author-year-slug.pdf)
│   ├── extracts/           #   one .md per PDF (ingestion-spec.md)
│   └── catalog.md          #   cross-linked catalog
├── claims/                 # LAYER 2 — atomic theoretical claims
├── derivations/            # LAYER 2 — auditable math
├── arguments/              # LAYER 2 — Theorist↔Critic threads, sparring logs
├── models/                 # LAYER 2 — full model specs (versioned)
├── notes/                  # LAYER 2 — technical notes (Theorist syntheses)
├── index.md                #   auto-maintained TOC
├── papers/                 # LAYER 3 — furnished documentation
│   └── <slug>/
│       ├── main.tex
│       ├── main.pdf
│       └── sections/
├── latex/                  # LAYER 3 — shared LaTeX stack
│   ├── cls/                #   class files (working-paper.cls, ...)
│   ├── bib/                #   master.bib and topical bibs
│   ├── preamble/           #   reusable \input-able preamble fragments
│   └── figures/            #   shared TikZ / figures
├── pm/
│   └── tasks.md            #   PM task ledger
└── tutor/
    ├── responses/          #   author's questionnaire answers
    └── comprehension.md    #   running comprehension map
```

---

## 3. Universal file header

Every Layer-2 markdown file and every Layer-1 extract MUST begin with
YAML frontmatter. Unknown keys are permitted but ignored by the
integrity check.

```yaml
---
id: <unique-slug>             # required, kebab-case, globally unique in this vault
type: <one of: library-extract | claim | derivation | argument | model | note | paper>
created: YYYY-MM-DD
updated: YYYY-MM-DD
status: <type-specific; see §4>
tags: [<short topical tags>]
links:
  upstream:                   # files this depends on
    - "[[<id>]]"
    - "[[<id>]]"
  downstream:                 # files that depend on this
    - "[[<id>]]"
---
```

`links.upstream` / `links.downstream` are maintained by the Archivist's
linking pass, not by hand. Agents may seed them in drafts; the
Archivist reconciles.

**`updated:` semantics.** `updated:` is bumped only when the file's
**body or non-link frontmatter** changes. Script-driven mutations to
`links.downstream` from the Archivist's per-save link-pass do NOT bump
`updated:` — the field tracks content recency, not metadata churn. See
`archivist-script-contract.md` for the mechanical rule.

### Wikilink array encoding

Any frontmatter field whose value is a list of vault wikilinks —
including `links.upstream`, `links.downstream`, the `covers:` field
on notes, the `upstream:` field on arguments, and the
`translates_notation_from:` field on notes — MUST use a YAML **block
sequence** whose items are **quoted strings**, each string containing
one `[[id]]`.

```yaml
# Canonical forms:

# 1. Zero links (empty list):
downstream: []

# 2. One link:
upstream:
  - "[[ext-<source>-<year>-<topic>]]"

# 3. Multiple links:
upstream:
  - "[[note-ftpl-valuation-synthesis]]"
  - "[[ext-<source>-<year>-<topic>]]"
  - "[[claim-<project>-example]]"
```

**Why.** YAML's flow-sequence form `[[a], [b]]` parses as a nested
list of one-element lists, not as two Obsidian wikilinks. Obsidian's
Properties pane validates the YAML and raises "Invalid properties"
when it encounters this shape. Quoting each wikilink as a string and
using a block sequence disambiguates cleanly — every parser (YAML,
Obsidian, Archivist scripts) sees a list-of-strings.

**Scope.** This rule applies to *every* list-of-wikilinks field across
every artifact type, **including lists that currently hold a single
item** — shape uniformity beats one-off scalar forms when the field is
conceptually a list. It does NOT apply to `tags:` (bare strings, flow
sequence `[a, b, c]` is fine), nor to fields whose value is
conceptually a *single* wikilink (e.g. `supersedes:`, `sourced_from:`),
which take a bare quoted string (`sourced_from: "[[note-<slug>]]"`).

**Enforcement.** Invariant #8 (§10) — the `archivist-invariants` script
rejects any frontmatter flow-sequence containing `[[…]]` tokens.

### Type-specific additions

Some types add required fields on top of the universal header:

| type | Additional required fields | Defined in |
|---|---|---|
| `library-extract` | `source_pdf`, `authors`, `year`, `bibtex_key`, `enrichment_state` | `ingestion-spec.md` |
| `derivation` | `derives`, `from_model`, `techniques` | `skills/mathematician/SKILL.md` |
| `argument` | `target`, `rigor_level` | `argument-protocol.md` |
| `note` | `covers`, `translates_notation_from` | `skills/theorist/SKILL.md` |
| `paper` | `load_bearing_claims` | `skills/writer/SKILL.md` (when drafted) |

---

## 4. Status vocabulary (by type)

| type | allowed `status` values |
|---|---|
| `library-extract` | `ingested`, `archived` |
| `claim` | `proposed`, `derived`, `criticized`, `accepted`, `superseded`, `rejected` |
| `derivation` | `draft`, `audited`, `superseded` |
| `argument` | `open`, `converged`, `parked`, `escalated` |
| `model` | `draft`, `current`, `superseded` |
| `note` | `draft`, `reviewed`, `superseded` |
| `paper` | `outline`, `drafting`, `compiled`, `submitted` |

Status transitions are controlled by the owning agent. Phase-gate rules
live in `phase-gates.md` — e.g. `paper` cannot move to `compiled` if
any cited claim is still `proposed`.

**Note on extracts.** `library-extract` uses two separate fields:
`status` (lifecycle: `ingested` → `archived`) and `enrichment_state`
(coverage depth: `shallow` → `enriched` → `saturated`). See
`ingestion-spec.md` §3 and §5; `enrichment-loop.md` §2 for the
enrichment lifecycle.

---

## 5. ID convention

`<type-shorthand>-<kebab-slug>`:

- `ext-<source>-<year>-<topic>` — library extract.
- `claim-<project>-example` — claim.
- `deriv-<project>-example` — derivation.
- `arg-<project>-example` — pairs with the derivation it challenges.
- `model-<project>-v0` — model.
- `note-ftpl-valuation-synthesis` — technical note.
- `paper-<project>-v1` — paper.

The slug after the type shorthand must be unique **within the type**.
Across types, overlap is allowed (the `deriv-` / `arg-` pair is
intentional).

---

## 6. Linking rules

1. **Every non-leaf file must link to at least one upstream source.**
   A claim must cite at least one extract or prior claim. A derivation
   must cite a model or a set of claims. An argument must cite the
   claim/derivation it targets. (Leaf files are `library-extract`s —
   they link out to PDFs, not to vault files.)
2. **Wikilinks are the only canonical link format:** `[[id]]` or
   `[[id|label]]`. No bare markdown links between vault files.
3. **Backlinks are derived, not authored.** The Archivist writes
   `links.downstream` based on a whole-vault scan; authors only write
   `links.upstream`.
4. **No orphans.** A file with neither upstream nor downstream links
   (except library extracts, which may start orphaned) raises an
   Archivist gap (G1).

---

## 7. Linking pass (Archivist algorithm)

Per-save link-pass runs as a **deterministic script**, not as an agent
call. See `archivist-script-contract.md` for the command surface. The
steps it performs:

1. Parse the frontmatter of the changed file and every file referenced
   in its `links.upstream`.
2. For each upstream target, add the changed file's ID to the target's
   `links.downstream` if not present.
3. Scan the body of the changed file for `[[id]]` occurrences; treat
   any that are not already in `links.upstream` as implicit upstream
   and add them.
4. Update `store/index.md` TOC.
5. Emit an integrity report (new orphans, broken `[[links]]`, stale
   downstream refs on files whose upstream was renamed or deleted).
   Broken `[[links]]` surface as **G7 invariant failures**, not as
   silent self-repairs.

**Suggested-links proposals run on a weekly batch**, not per-save. See
`archivist-script-contract.md` §Dispatch C. Proposals land in
`store/pm/suggested-links-<date>.md`; [RESEARCHER] or the Theorist promotes
accepted suggestions into each file's `## Related work in this vault`
section.

---

## 8. Canonical notation (living document)

To keep claims and derivations consistent across papers, symbols used
in Layer 2 must match the canonical set maintained in
`latex/preamble/notation.tex` (also mirrored as plain text in
`notes/notation-canon.md`). When a Theorist technical note translates
a paper's notation, the `translates_notation_from` frontmatter field
records the mapping.

Changes to the canon are Theorist-owned; see `skills/theorist/SKILL.md`
for the notation-canon protection convention.

---

## 9. Interactions with other protocols

### `protocol/ingestion-spec.md`

Defines the extract body shape and the `enrichment_state` field this
schema references.

### `protocol/enrichment-loop.md`

Governs `enrichment_state` transitions for extracts.

### `protocol/argument-protocol.md`

Defines the `target` / `rigor_level` fields on argument frontmatter
and the thread body shape.

### `protocol/handoff-format.md`

Task/response packets live outside the vault (`pm/tasks.md` is their
ledger), but they share frontmatter conventions with this schema.

### `protocol/archivist-script-contract.md`

Implements the linking pass and integrity checks this schema
prescribes.

### `protocol/phase-gates.md`

Reads status and `enrichment_state` fields to enforce transitions.

---

## 10. Invariants

1. **Valid YAML header.** Frontmatter is valid YAML with required keys
   (`id`, `type`, `created`, `updated`, `status`).
2. **Filename = id.** `id` matches its filename (`<id>.md`).
3. **Closed-list status.** `status` is in the allowed vocabulary for
   the file's `type`.
4. **Resolvable wikilinks.** Every `[[link]]` in body or frontmatter
   resolves to a file in the vault.
5. **Unique IDs.** No duplicate `id` across the vault.
6. **Date monotonicity.** `created` ≤ `updated`, and both are ISO
   dates.
7. **No hand-edited backlinks.** `links.downstream` is never written by
   agents; only the Archivist's linking pass writes it.
8. **Wikilink array encoding.** Frontmatter fields whose values are
   lists of wikilinks use a YAML block sequence of quoted strings (see
   §3, "Wikilink array encoding"). Flow-sequences containing bare
   `[[…]]` tokens are forbidden: they parse as nested lists and break
   Obsidian's Properties pane.

---

## 11. Non-goals

- **Per-artifact content formats** — those belong to the owning
  agent's skill or sibling protocol (`ingestion-spec.md`, Theorist's
  note template, Mathematician's derivation template, etc.).
- **Phase-gate transitions** — `phase-gates.md`.
- **Critic rigor levels** — `critique-rigor.md`.
- **Tutor comprehension tiers** — `tutor-questionnaire.md`.

---

## 12. Cross-references

- `protocol/ingestion-spec.md` — extract body and `enrichment_state`
  field.
- `protocol/enrichment-loop.md` — extract-state lifecycle.
- `protocol/argument-protocol.md` — argument thread shape.
- `protocol/handoff-format.md` — task/response packet conventions.
- `protocol/archivist-script-contract.md` — linking-pass
  implementation.
- `protocol/phase-gates.md` — status-transition gates.
- `protocol/critique-rigor.md` — argument rigor levels.
- `protocol/tutor-questionnaire.md` — comprehension map structure.
- `skills/archivist/SKILL.md` — schema enforcer.
