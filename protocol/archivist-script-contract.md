# Archivist Script Contract — Mechanical Vault-Integrity Tools

**Owners:** Archivist (agent side: consumer of script output);
repository tooling (script side).
**Loaded by:** `skills/archivist/SKILL.md`.
**Status:** Provisional.

**Purpose.** Define the I/O contract for the mechanical command suite
under `scripts/archivist/` that the Archivist agent reads but does
not re-implement. This covers the command surface, inputs, outputs,
exit codes, idempotency guarantees, and the boundary between what
lives in the script and what stays in the agent.

The contract is locked in Phase 3 (this doc). Concrete implementation
is Phase 4 — until then, the agent may run these steps manually, but
every manual run must match the output shape specified here so later
script deployment is a drop-in.

---

## 1. Scope

In scope: deterministic, high-frequency, pure parse-and-transform
work — invariant checks, backlink inversion, gap detection (G1–G11),
integrity-report appending, enrichment-patch application.

Out of scope: ingestion (reading a PDF, writing an extract), topical
retrieval, suggested-links proposals, and any other work that
requires judgement. Those stay on the agent side (see §4).

### Why the split exists

Mechanical tasks share three properties that LLMs handle badly:

- **Determinism** — the same input must produce the same output
  every time, or downstream tools stop being able to trust upstream.
- **High frequency** — per-save scans run 50×/day at a realistic
  vault size; paying LLM cost per scan is prohibitive.
- **Pure parse-and-transform** — no judgement, no creativity, no
  domain reasoning. Every decision is a table lookup or a graph
  walk.

Ingestion, retrieval-by-topic, and suggested-links proposals have
the opposite shape (judgement-bound, low-frequency,
domain-reasoning) and stay with the agent.

---

## 2. Command surface

All commands live under `scripts/archivist/`. Each takes JSON on
stdin (or flags), emits JSON on stdout, and emits structured log
lines on stderr.

| Command | Purpose | Frequency |
|---|---|---|
| `archivist-invariants` | Validate frontmatter / IDs / link targets for a file or the whole vault. | per save; full run on PM request. |
| `archivist-linkpass` | Update `links.downstream` on every upstream target referenced by a changed file. | per save. |
| `archivist-gapscan` | Run detectors G1–G11; emit gap rows. | light scan per save; full scan on PM request. |
| `archivist-index` | Regenerate `store/index.md` (TOC + latest integrity-report stub). | per save. |
| `archivist-integrity-report` | Append the run's findings to `store/index.md` under a dated heading. | per save; full scan. |
| `archivist-id-check` | Check `id` / `bibtex_key` uniqueness across the vault. | per save; full run on PM request. |
| `archivist-apply-enrichment` | Apply an approved `extract-enrichment-proposal` patch to a Layer-1 extract. | on PM dispatch, after proposal review. |

### archivist-invariants

**Input** (flags):

- `--file <path>` — single-file scan.
- `--all` — whole-vault scan.
- `--changed-since <ISO-date>` — scan files with `updated:` ≥ given
  date.

**Output** (JSON on stdout):

```json
{
  "scanned": 42,
  "ok": 40,
  "failures": [
    {
      "file": "store/claims/claim-foo.md",
      "rule": "frontmatter.required-key",
      "key": "status",
      "message": "missing required frontmatter key `status`"
    },
    {
      "file": "store/derivations/deriv-bar.md",
      "rule": "status.vocabulary",
      "observed": "done",
      "allowed": ["draft", "audited", "superseded"],
      "message": "status=done is not in vocabulary for type=derivation"
    }
  ]
}
```

**Exit codes:** `0` clean; `1` one or more invariant failures; `2`
schema-parse error on the script's input; `3` IO error.

Rules enforced (full list; the script owns this):

- `frontmatter.valid-yaml` — parses as YAML.
- `frontmatter.required-key` — `id`, `type`, `created`, `updated`,
  `status` present (plus type-specific required keys per
  `store-schema.md` §3).
- `frontmatter.id-matches-filename` — `<id>.md` is the file name.
- `frontmatter.id-unique` — no duplicate `id` across the vault.
- `status.vocabulary` — `status` is in the type's vocabulary per
  `store-schema.md` §4.
- `enrichment-state.vocabulary` — `enrichment_state` ∈ {`shallow`,
  `enriched`, `saturated`} on `library-extract` files.
- `dates.monotonic` — `created ≤ updated`, both ISO-8601.
- `links.upstream-resolves` — every `[[id]]` in `links.upstream`
  resolves to a vault file.
- `links.body-resolves` — every `[[id]]` in the body resolves
  (this is **G7** as invariant failure, not as silent repair).
- `bibtex-key.unique` — no `bibtex_key` collisions in
  `library/extracts/`.
- `extract.page-anchor-range` — every page anchor in a
  `library-extract` falls within the source PDF's page count.
- `extract.sections-present` — all ten body sections from
  `ingestion-spec.md` §4 are present.
- `enrichment-log.append-only` — an `Enrichment log` section, once
  non-empty, is never shortened or rewritten in place.

### archivist-linkpass

**Input:** `--file <path>` — the file whose body or
`links.upstream` changed.

**Output** (JSON):

```json
{
  "file": "store/claims/claim-foo.md",
  "updates": [
    {"target": "store/library/extracts/ext-cochrane-2023.md", "added_to": "links.downstream"},
    {"target": "store/models/model-<project>-v0.md", "added_to": "links.downstream"}
  ],
  "implicit_upstream_added": [
    {"id": "claim-bar", "reason": "body [[wikilink]] not in links.upstream"}
  ]
}
```

**Behavior:**

1. Parse the changed file's frontmatter `links.upstream` and every
   `[[id]]` occurrence in the body.
2. For each resolved upstream target file, add the changed file's
   `id` to the target's `links.downstream` if not already present.
3. For each body `[[id]]` not in `links.upstream`, append it to
   `links.upstream` in the changed file's frontmatter.
4. **Do not bump `updated:`** on either the changed file or the
   upstream targets as a result of link-only mutations. `updated:`
   reflects content changes only; the link-pass is mechanical
   plumbing.

**Exit codes:** `0` clean; `1` at least one target was missing (G7
surface — the script stops and emits the failure; it does not
rewrite references silently); `3` IO error.

### archivist-gapscan

**Input:**

- `--light --file <path>` — scan only gaps that could be triggered
  by the changed file's subtree.
- `--full` — run all detectors across the whole vault.

**Output** (JSON):

```json
{
  "mode": "light",
  "gaps": [
    {
      "code": "G1",
      "target": "store/claims/claim-foo.md",
      "details": {"age_days": 12, "upstream_count": 0, "downstream_count": 0},
      "route": "theorist",
      "action": "link or deprecate"
    },
    {
      "code": "G11",
      "target": "store/library/extracts/ext-<source>-<year>-<topic>.md",
      "details": {"enrichment_state": "shallow", "downstream_count": 3, "oldest_downstream_age_days": 21, "cooldown_active": false},
      "route": "theorist",
      "action": "evaluate per enrichment-loop.md §4 sufficiency check"
    },
    {
      "code": "G10",
      "target": "store/library/pdf/cochrane-2023-ftpl.pdf",
      "details": {"has_extract": false},
      "route": "archivist",
      "action": "ingest per ingestion-spec.md"
    }
  ]
}
```

Detectors are coded per `gap-taxonomy.md` §G1–G11. The script is the
sole owner of the detectors; the agent never re-implements them.

**Exit codes:** `0` scan complete (gaps present or not — a scan
with gaps is not a failure, just a report); `3` IO error.

### archivist-index

**Input:** none (scans the whole vault).

**Output:** rewrites `store/index.md` with:

- TOC grouped by Layer, then by type.
- Per-file rows: `[[id]]` · `type` · `status` · `updated`.
- A `## Integrity report — <latest>` section that points at the
  last dated entry in the file (the latest entry stays in place;
  older ones are appended-over-time, never deleted — append-only
  invariant).

Emits on stdout:

```json
{"files_indexed": 128, "orphans": 3, "latest_report_date": "2026-04-19"}
```

### archivist-integrity-report

**Input** (flags):

- `--append --gaps-json <file>` — append a new dated section to
  `store/index.md` using the JSON from `archivist-gapscan`.
- `--show-latest` — print the most recent dated section to stdout
  (used by the agent's starting-posture rule).

**Output:** the dated section. Format:

```markdown
## Integrity report — 2026-04-19T14:22:08Z

- Files scanned: 42; invariant failures: 0
- G1 Orphan claim: [[claim-foo]] (age 12d) → Theorist
- G3 Uncriticized high-stakes: [[deriv-<project>-example]] → Critic (L2)
- G10 Uningested PDF: cochrane-2023-ftpl-extended.pdf → Archivist self-task
- G11 Stale enrichment: [[ext-<source>-<year>-<topic>]] (3 downstream, oldest 21d) → Theorist
- Self-repairs performed: none
- Open Archivist self-tasks: 2
```

**Append-only invariant:** prior sections are never rewritten.
Corrections go under a new dated section referencing the earlier
one.

### archivist-id-check

**Input:** `--file <path>` (on new-file creation) or `--all`.

**Output:** `{"collisions": []}` on success; the script exits `1`
on collision and the collision list names every offending file.

### archivist-apply-enrichment

Implements the apply side of the enrichment loop (see
`protocol/enrichment-loop.md` §7). The agent does not write patches
by hand; it dispatches to this command with the proposal id and
lets the script mutate the target extract.

**Input** (stdin JSON):

```json
{
  "proposal_id": "enrich-ext-<source>-<year>-<topic>-001",
  "target_extract": "store/library/extracts/ext-<source>-<year>-<topic>.md",
  "patch": {
    "additions": {
      "key_ideas_technical": [
        {"text": "...", "page": 12}
      ],
      "setup_technical": [...],
      "notation_cheatsheet": [...],
      "model_fragments": [
        {"page": 14, "code": "max E_0 Σ β^t u(c_t) s.t. ..."}
      ],
      "page_anchored_quotes": [...]
    },
    "corrections": [],
    "delta_estimate_proposed": 0.18,
    "pages_read": [7, 8, 9, 12, 13, 14]
  }
}
```

**Seven mechanical steps the script performs:**

1. **Parse + validate** the proposal against the extract-patch
   schema. Any unknown field or out-of-section addition → reject
   with exit `2`.
2. **Validate page anchors** — every `page` number falls within
   the source PDF's page count; every `corrections` entry
   references a line that exists in the extract.
3. **Apply additions** to the named body sections, preserving the
   ten-section order from `ingestion-spec.md` §4.
4. **Apply corrections** (if any) — replace the referenced lines
   in place; corrections are bounded to typo/page-anchor fixes
   and never modify existing technical content (the script
   refuses body rewrites; material disagreements must land as a
   new proposal, not a correction).
5. **Append to the Enrichment log** one line of the form defined
   in `ingestion-spec.md` §4 (`## Enrichment log`). The script
   is the sole writer of this section.
6. **Compute `delta_estimate_measured`** from the ratio of
   added-lines to pre-existing-lines in the patched sections.
   Compare against `delta_estimate_proposed`; both are emitted
   in the response.
7. **Set `enrichment_state`** per the saturation threshold in
   `enrichment-loop.md` §2: `enriched` if
   `delta_estimate_measured ≥ 0.05`, `saturated` otherwise.
   Bump `updated:` (this *is* a content change).

**Output** (JSON):

```json
{
  "proposal_id": "enrich-ext-<source>-<year>-<topic>-001",
  "target_extract": "store/library/extracts/ext-<source>-<year>-<topic>.md",
  "enrichment_state_before": "shallow",
  "enrichment_state_after": "enriched",
  "delta_estimate_proposed": 0.18,
  "delta_estimate_measured": 0.21,
  "pages_read": 6,
  "rescan_required": true,
  "rescan_reason": "2 downstream claims cite sections whose Model fragments gained formal content"
}
```

**`rescan_required` computation.** The script walks the extract's
`links.downstream` and flags `true` if any downstream artifact
cites a body section that the patch added to (specifically: Model
fragments, Notation cheat-sheet rows, or Key ideas (technical)
bullets). PM reads this flag to decide whether to emit a
`rescan-budget-request` to [RESEARCHER] per `handoff-format.md` §7.3.

**Exit codes:** `0` clean apply; `1` proposal violates the patch
schema or a correction attempts to rewrite existing technical
content; `2` stdin parse error; `3` IO error; `4` loop-breaker
violation (cooldown active, weekly rate ceiling exceeded, or
target already `saturated`).

---

## 3. Per-save dispatch (the script as PM's own tool)

Per-save integrity is **not an agent call.** It is a chain of
script calls that PM invokes directly, with zero LLM in the loop:

```
on save to store/**/*.md (except library/pdf/, papers/*/main.pdf, pm/tasks.md):
    archivist-invariants --file <path>          # exit ≠0 → stop, emit PM task
    archivist-linkpass    --file <path>          # updates backlinks
    archivist-gapscan     --light --file <path>  # detect G1–G11 locally
    archivist-integrity-report --append --gaps-json <out>
    archivist-index                              # regenerate TOC
```

Every step is deterministic. The whole chain finishes in
milliseconds on a 500-file vault and leaves an append-only audit
trail in `store/index.md` and `store/pm/tasks.md`.

`archivist-apply-enrichment` is **not** in the per-save chain — it
only fires on PM dispatch after an approved proposal.

---

## 4. On-demand agent dispatches (LLM work only)

PM invokes the Archivist agent for exactly one of the following,
one per call.

### Dispatch A — `ingest`

**Trigger:** new PDF in `library/pdf/`, or PM/[RESEARCHER] asks.

**Script calls the agent makes:**

- After producing the `library/extracts/<id>.md`, call
  `archivist-linkpass` on the new file, then `archivist-gapscan
  --light`, then `archivist-integrity-report --append`.
- Agent never calls `archivist-invariants` for other files (that
  is the per-save chain's job).

**Output:** new extract file on disk + the standard
dispatch-response packet per `handoff-format.md`.

### Dispatch B — `retrieve`

**Trigger:** any agent or [RESEARCHER] sends a retrieval request to PM.

**Response is typed JSON, not free-form prose:**

```json
{
  "query": "transversality in FTPL",
  "matches": [
    {
      "id": "claim-<project>-example",
      "type": "claim",
      "status": "derived",
      "title": "Modified transversality under stochastic LUR",
      "path": "store/claims/claim-<project>-example.md",
      "snippet_requested": false
    },
    {
      "id": "deriv-<project>-example",
      "type": "derivation",
      "status": "audited",
      "title": "Derivation of the modified TVC",
      "path": "store/derivations/deriv-<project>-example.md",
      "snippet_requested": false
    }
  ],
  "gaps_detected_during_retrieval": [
    {"code": "G5", "target": "citation 'Benigno 2020' in claim-<project>-example"}
  ]
}
```

Snippets are included **only if the caller asked for them**. Raw
file contents are returned **only if the caller asked for them**
(separate follow-up call, not the default).

Retrieval never invents IDs or statuses. If the LLM is uncertain,
the match is dropped, not included with a caveat.

### Dispatch C — `suggested-links-batch` (weekly)

**Trigger:** a PM cron task, one run per week, or explicit [RESEARCHER]
request.

The agent loads every file modified in the last 7 days, runs a
keyword/tag-overlap search against the rest of the vault, and
writes a single bundled proposal to
`store/pm/suggested-links-<ISO-date>.md`. The proposal is a list;
none of it is auto-inserted into target files. [RESEARCHER] or the
Theorist promotes accepted suggestions into each file's body
under `## Related work in this vault`.

This dispatch replaces the per-save suggested-links step that
used to live in `store-schema.md` §Linking pass. Moving it out of
per-save reduces the LLM call rate on the dominant trigger from
every-save to weekly.

### Dispatch D — `apply-enrichment`

**Trigger:** PM approved an `extract-enrichment-proposal`
(`handoff-format.md` §7.1) and routes the patch to the Archivist.

The agent does exactly two things:

1. Hand the proposal to `archivist-apply-enrichment` via stdin
   JSON.
2. Read the script's JSON response and emit the corresponding
   response packet per `handoff-format.md` §7.2, including the
   `rescan_required` flag.

The agent does not interpret the patch, does not re-validate the
page anchors, does not second-guess the saturation threshold.
That is all script surface. The agent is present only to satisfy
the protocol shape (a task requires an agent response).

---

## 5. Boundary rules (what script owns, what agent owns)

| Concern | Owner | Rationale |
|---|---|---|
| YAML parsing, required-key check, vocabulary check | Script | Pure parse. |
| Link resolution (`[[id]]` → file) | Script | Index lookup. |
| Backlink inversion | Script | Graph walk. |
| Gap detection G1–G11 | Script | Rule-table. |
| Integrity-report formatting | Script | Template. |
| `store/index.md` TOC | Script | Sort + render. |
| ID / bibtex-key collision check | Script | Set membership. |
| Enrichment-patch application, delta computation, state transition | Script | Deterministic math + append. |
| Ingestion (read PDF, write extract) | Agent | Language work. |
| Topical retrieval | Agent | Query understanding. |
| Sufficiency check (does the shallow extract suffice?) | Agent | Judgement. |
| Enrichment-proposal authoring | Agent | Judgement. |
| Suggested-links proposals | Agent | Similarity judgement. |
| Promoting a suggested link | **Human** ([RESEARCHER] or Theorist) | Editorial. |

If a new concern appears that isn't in either column, the default
is **script**. The agent grows only when a judgement call is
genuinely required.

---

## 6. Failure escalation

Scripts do not negotiate, retry, or hide failures:

- Invariant failure → non-zero exit + JSON failure list. PM sees
  the failure, opens an `archivist` self-task or routes to the
  file's owner.
- G7 broken link → invariant failure (not silent repair). The
  owning agent fixes the reference or [RESEARCHER] confirms the
  deletion.
- ID collision → halt; the newer file is rejected until the
  author renames.
- Script crash (exit 3, IO) → PM raises a p0 `#infra` task to
  [RESEARCHER].
- Enrichment-patch schema violation or rewrite attempt (exit 1) →
  PM rejects the proposal back to the Theorist per
  `enrichment-loop.md` §6.
- Loop-breaker violation (exit 4) → PM surfaces to [RESEARCHER] per
  `enrichment-loop.md` §9; no silent bypass.

---

## 7. Interactions with other protocols

### `protocol/enrichment-loop.md`

Defines the lifecycle that `archivist-apply-enrichment`
implements; the saturation threshold the script reads; the
loop-breakers exit code 4 reports against.

### `protocol/ingestion-spec.md`

Defines the extract schema the script reads and writes, including
the ten body sections and the `Enrichment log` the script is the
sole author of.

### `protocol/gap-taxonomy.md`

Defines gap codes G1–G11 the `archivist-gapscan` script detects.

### `protocol/store-schema.md`

Universal frontmatter and linking rules every command enforces.

### `protocol/handoff-format.md`

Packet shapes the agent dispatches use to carry script output.

### `protocol/phase-gates.md`

Gate rules PM imposes on transitions driven by script output
(e.g. Gate F's sufficiency-check requirement, Gate D's
enrichment-state check).

---

## 8. Invariants

1. **Scripts are deterministic.** Same inputs → same JSON. No
   timestamps inside the returned data except the
   integrity-report header and the Enrichment-log entry, both
   generated once per run.
2. **Scripts are idempotent.** Re-running the same command
   against unchanged vault state produces no writes. Re-running
   `archivist-apply-enrichment` with the same `proposal_id` after
   a successful apply is a no-op with exit `0`.
3. **Scripts never LLM.** No external API calls. Pure local
   parse and transform.
4. **Append-only.** Integrity reports, the PM ledger, and the
   Enrichment log are never rewritten. Corrections append new
   dated entries.
5. **Agent never reruns script work.** If the agent needs
   invariant results, it reads the latest integrity-report
   section or calls the script — never re-checks the rules
   in-conversation.
6. **`updated:` means content.** Frontmatter `updated:` is bumped
   only when the file's body or non-link frontmatter changes.
   Script-driven mutations to `links.downstream` do not bump
   `updated:`; `apply-enrichment` does (because it adds body
   content).
7. **No judgement in scripts.** Every script decision is a table
   lookup, a graph walk, or an arithmetic comparison. Anything
   that would require the script to "decide" rather than
   "compute" is rejected to the agent.

---

## 9. Non-goals

- **Content format of `library/extracts/<id>.md`** —
  `ingestion-spec.md`.
- **Gap codes and their routing** — `gap-taxonomy.md`.
- **Three-layer vault layout and universal frontmatter** —
  `store-schema.md`.
- **Agent-to-agent message shape** — `handoff-format.md`.
- **PM routing rules and phase gates** — `phase-gates.md`.
- **Enrichment lifecycle, page budgets, loop-breakers** —
  `enrichment-loop.md`.

---

## 10. Cross-references

- `protocol/enrichment-loop.md` — lifecycle
  `archivist-apply-enrichment` implements (patched).
- `protocol/ingestion-spec.md` — extract schema the commands read
  and write (patched).
- `protocol/gap-taxonomy.md` — gap codes `archivist-gapscan`
  detects (patched).
- `protocol/handoff-format.md` — packet shapes dispatches use
  (patched).
- `protocol/phase-gates.md` — gates PM imposes on script output
  (patched).
- `protocol/store-schema.md` — universal frontmatter every command
  enforces.
- `skills/archivist/SKILL.md` — consumer of this contract.
