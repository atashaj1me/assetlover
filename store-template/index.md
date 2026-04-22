# Vault index — 2026-04-22

Total files: 23  |  Orphans (no status): 10

## Layer 1 — External knowledge

| ID | Type | Status | Updated |
|---|---|---|---|
| [[ext-cochrane-2017-macro-finance]] | library-extract | ingested | 2026-04-21 |

## Layer 2 — Endogenous knowledge

| ID | Type | Status | Updated |
|---|---|---|---|
| [[claim-habit-augmented-sdf]] | claim | draft | 2026-04-22 |
| [[claim-macrofin-canonical-sdf-form]] | claim | draft | 2026-04-22 |
| [[claim-recessions-are-risk-premium-phenomena]] | claim | draft | 2026-04-22 |
| [[claim-sdf-pricing-identity]] | claim | draft | 2026-04-22 |
| [[notation-canon]] | reference-note | active |  |
| [[note-cochrane-2017-macro-finance]] | technical-note | draft | 2026-04-21 |

## PM / Tutor / other

| ID | Type | Status | Updated |
|---|---|---|---|
| [[comprehension]] | unknown |  |  |
| [[comprehension-gaps]] | unknown |  |  |
| [[draft-derivations]] | unknown |  |  |
| [[gap-ledger]] | unknown |  |  |
| [[open-arguments]] | unknown |  |  |
| [[orphans]] | unknown |  |  |
| [[paper-readiness]] | unknown |  |  |

## Other

| ID | Type | Status | Updated |
|---|---|---|---|
| [[arg-<slug>]] | argument | open | {{date:YYYY-MM-DD}} |
| [[claim-<slug>]] | claim | proposed | {{date:YYYY-MM-DD}} |
| [[deriv-<slug>]] | derivation | draft | {{date:YYYY-MM-DD}} |
| [[model-<slug>]] | model | draft | {{date:YYYY-MM-DD}} |
| [[note-<slug>]] | note | draft | {{date:YYYY-MM-DD}} |
| [[paper-<slug>]] | paper | outline | {{date:YYYY-MM-DD}} |
| [[OBSIDIAN_GUIDE]] | unknown |  |  |
| [[PLUGINS]] | unknown |  |  |
| [[catalog]] | unknown |  |  |

## Integrity report — 2026-04-22

**Trigger:** Theorist `synthesize` dispatch on
[[ext-cochrane-2017-macro-finance]]. One note (`note-cochrane-2017-macro-finance`)
and four co-created claims landed; extract's `links.downstream` and
"Related work" body section reconciled by link-pass emulation.

**Invariants probe (`archivist-invariants` emulation, whole-vault):**

| Rule | Result |
|---|---|
| `frontmatter.valid-yaml` | pass (6 files inspected) |
| `frontmatter.required-key` | pass — all 6 files carry `id`, `type`, `created`, `updated`, `status`, `tags`, `links`; extract carries extract-specific required fields; note carries `covers`, `lens_position`, `lens_translated` |
| `frontmatter.id-matches-filename` | pass — all 6 |
| `frontmatter.id-unique` | pass — 6 distinct ids |
| `status.vocabulary` | pass — `ingested` (extract), `draft` (note), `proposed` ×4 (claims) all within §4 status vocabulary |
| `enrichment-state.vocabulary` | pass — `shallow` (only applies to extract) |
| `dates.monotonic` | pass — `created ≤ updated` on all files; extract `updated` unchanged (2026-04-21) because its only mutation was link-pass-driven; note + 4 claims `created == updated == 2026-04-22` |
| `links.upstream-resolves` | pass — note → ext (resolves); each claim → note + ext (resolves); `claim-habit-augmented-sdf` and `claim-recessions-are-risk-premium-phenomena` additionally cite sibling claims (resolves) |
| `links.body-resolves` | pass — every `[[wikilink]]` in note and claim bodies resolves to an existing file in the vault |
| `bibtex-key.unique` | pass — `cochrane2017macrofinance` remains the only key |
| `extract.page-anchor-range` | pass — all 31 anchors fall within pp. 945–982; note and claim page references all fall within the same range |
| `extract.sections-present` | pass — ten body sections in correct order |
| `note.sections-present` | pass — all ten mandatory note sections present in `note-cochrane-2017-macro-finance.md` in correct order (One-paragraph summary, Lens position, Notation translation table, Setup in canonical notation, Key ideas, Methodology/mechanism, What this gives us for the current project, Deviations/issues, Source pointers, Next steps for PM) |
| `claim.sections-present` | pass — each of the 4 claims carries Statement + Source anchors + Scope and precondition + Role + Known open issues + Triggered follow-ups |
| `enrichment-log.append-only` | trivially pass — still empty at `enrichment_state: shallow` |

**Link-pass (`archivist-linkpass` emulation):**

- Extract `links.downstream` updated from `[]` to
  `[[note-cochrane-2017-macro-finance]], [[claim-sdf-pricing-identity]],
  [[claim-macrofin-canonical-sdf-form]], [[claim-habit-augmented-sdf]],
  [[claim-recessions-are-risk-premium-phenomena]]`.
- Extract "Related work in this vault" body section mechanically
  synchronized from `links.downstream`.
- Note `links.downstream` remains `[]` — no further artifacts cite it
  yet; claims that it sources are *downstream-of-note-from-frontmatter*
  but the linkpass convention stores the note's downstream wrt other
  artifacts (not wrt its co-created claims, which already cite it via
  their `upstream`).
- Note "links.upstream" resolves to [[ext-cochrane-2017-macro-finance]];
  correct single-upstream shape.
- Claims' `links.upstream` each resolves; no orphans.
- Per the script-contract, link-pass mutations to `links.downstream`
  and the "Related work" mirror section on the extract do NOT bump
  `updated:`. Extract's `updated:` stays at 2026-04-21.

**Gap scan (`archivist-gapscan --light` emulation):**

| Gap | Count | Detail |
|---|---|---|
| G1 (orphan claim) | 0 | All 4 claims have ≥1 upstream; library-extracts exempt by design. |
| G2 (underived claim) | 4 | `claim-sdf-pricing-identity`, `claim-macrofin-canonical-sdf-form`, `claim-habit-augmented-sdf`, `claim-recessions-are-risk-premium-phenomena` are all `proposed` with no derivation pointing at them. **Expected** — Theorist output is pre-Mathematician. Raised as self-tasks in the response packet, P2 unless flagged higher. |
| G3 (uncriticized high-stakes) | 1 candidate | `claim-recessions-are-risk-premium-phenomena` is tagged `load-bearing-candidate`. G3 does NOT trigger yet because the claim is not cited in any Layer-3 paper and has no age threshold passed (created today). Will trigger L2 critique gate under `critique-rigor.md` T1 when first cited in a paper draft. Advisory flag only. |
| G4 (uncatalogued citation) | 0 | Only vault-internal references in bodies. No new external citations introduced (the FTPL 2023 book and Campbell–Cochrane 1999 JPE are named as *future ingest targets* in claim bodies but are not cited as authorities for a claim). |
| G5 (broken link) | 0 | |
| G6 (stale model) | 0 | No models in vault. |
| G7 (broken link in body) | 0 | |
| G8 (writeup without argument closure) | 0 | No papers. |
| G9 (comprehension gap) | 1 pending | Tutor trigger fired for note landing (P1 per `tutor-questionnaire.md`); questionnaire not yet issued. Expected — not a gap, a scheduled task. |
| G10 (uningested PDF) | 0 | Cochrane_Survey_17.pdf remains the only PDF and is ingested. |
| G11 (stale enrichment) | 0 | Extract has 5 downstream artifacts (threshold ≥ 2), but `updated: 2026-04-21` is today-minus-one, far under the 14-day threshold. Will become eligible on 2026-05-05 unless revisited. **Advisory flag for PM:** with 5 downstream now depending on this shallow extract, an enrichment to `enriched` may be productive before 14 days; PM may pre-schedule. |

**Structural observations (advisory, not gaps):**

- Note's `lens_position: asset-market` matches the source paper's native
  framing; no `lens-foreign` tag propagates to claims. Clean case —
  future synthesis of an NK-framed source will exercise the translation
  machinery.
- Four `note-local-*` placeholders in the note and claim bodies
  (`note-local-Y`, `note-local-X^{hab}`, `note-local-S`,
  `note-local-σ_{EIS}`) are flagged pending [RESEARCHER] ratification.
  Notation-canon-extension proposal packet is attached to the note's
  Next steps section.
- **Canon-file gap (escalation candidate):** `store/latex/preamble/notation.tex`
  and `store/notes/notation-canon.md` are absent from the template. The
  theorist SKILL.md references both as "Load on every call." This is a
  **P0 structural gap on the template itself**, not on this vault's
  contents. Escalate to the design/PM level — see response packet.
- Five sibling claims will eventually want argument threads
  (`arg-*`) once a Critic L1 or L2 runs. None exists today; no G3
  trigger because no stakes threshold is passed yet.

**Orphans, broken links, gaps requiring immediate action:** none.

**Environment caveat (identical to 2026-04-21 report):** This test
writes under `store-template/`, which is the seed skeleton for
instantiated projects, NOT an instantiated vault. Per the Theorist
SKILL.md contract ("You never operate on the meta-repo `Claude Skills
Editors/`"), these test artifacts should be reverted before the next
instantiation test unless [RESEARCHER] wants the Cochrane 2017 note + claim
bundle seeded into every new project created from this template.

## Integrity report — 2026-04-22T07:02:07Z

- Files scanned: 6; invariant failures: 0
- No gaps detected
- Self-repairs performed: none
- Open Archivist self-tasks: 0
