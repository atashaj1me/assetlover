# Protocol Format Standard

**Owner:** repo maintainer.
**Applies to:** every file under `protocol/`.
**Status:** Locked (this doc + the protocol files retrofit to it land in the
same change set as `enrichment-loop.md`).

**Purpose.** Codify the structural conventions every protocol doc in this
repo follows so that (a) future authoring is mechanical, (b) cold-loaded
Claude Code sessions know what to expect when they open a `protocol/*.md`
file, and (c) consistency probes have a fixed target.

This is a **format spec**, not a protocol — protocols govern how the
research system runs; this governs how protocol files are written.

---

## 1. Title and header block

Every protocol file opens with:

```markdown
# <Protocol Name>

**Owners:** <agent(s) responsible for the spec content>
**Loaded by:** <which SKILL.md files reference this protocol>
**Status:** Draft | Provisional | Locked

**Purpose.** <One paragraph stating what this protocol governs.>

<Optional context paragraph — e.g., "This protocol is the canonical
contract for X. Sibling protocol patches that follow from it are listed
in §N.">

---
```

**Status vocabulary** (closed list):

| Value | Meaning |
|---|---|
| `Draft` | First pass, awaiting reviewer approval. |
| `Provisional` | Reviewed and in use, but expected to change as later phases / agents land. |
| `Locked` | Stable; changes require a new design-review round. |

The horizontal rule (`---`) after the header block is required.

---

## 2. Top-level section structure

- Top-level sections use **numbered** `##` headings: `## 1. Title`,
  `## 2. Title`, …
- Section numbering is contiguous and never skips.
- Sub-sections under a top-level use `###` headings and are **not
  numbered** (sub-section ordering is flexible; numbered subs add
  rigidity without payoff).
- Separate top-level sections with a horizontal rule (`---`) on its own
  line.

This convention buys: (a) cross-reference by section number from other
docs (`see §6 of enrichment-loop.md`), (b) visual cadence when reading
long protocols, (c) clear "you're entering a new top-level concept"
signal.

---

## 3. Inline emphasis

Use bold lead-ins to mark key concepts and procedure steps within prose.
This is the primary visual aid for skim-reading.

- **For concept callouts**:
  `**Saturation threshold (default).** An enrichment patch with …`
- **For procedure steps** with explanatory text per item:
  `1. **Validate** the proposal against the §5 schema. On schema violation, …`
- **For state values, gap codes, agent names** mentioned in prose:
  inline backticks (`` `enriched` ``, `` `G11` ``, `` `Theorist` ``).

Avoid bare italics for emphasis — bold is the spec's emphasis vocabulary.

---

## 4. Tables

Pipe tables are the canonical container for:

- Vocabularies (status values per type, gap codes, category tags).
- State machines (lifecycle transitions, gate triggers).
- Lookup / routing (PM routing table, gap-to-agent routing).
- Tier ladders, budget tiers, priority levels.

Header row is mandatory. Empty rows (`| — | — |`) are acceptable as
placeholder for future fill-in.

---

## 5. Code blocks

Choose the language tag by content:

| Content | Tag | Used for |
|---|---|---|
| Schemas | `yaml` | Frontmatter blocks, packet shapes, state records. |
| Script I/O | `json` | Stdin/stdout shapes for deterministic scripts. |
| Example artifacts | `markdown` | Sample notes, sample integrity reports, sample messages. |
| Flow diagrams | (no tag) | ASCII pipelines, lifecycle arrows. |
| Inline shell | `bash` | Sync commands, CLI examples. |

Flow diagrams in plain code blocks (no language tag) keep them
monospace-aligned without triggering syntax highlighters that mangle
them.

---

## 6. Standard sections (where applicable)

A protocol uses these section names verbatim when the content is
present:

| Section | Position | Contents |
|---|---|---|
| `## N. Scope` | early (often §1 or §2) | Which agents, which file surfaces, what's in vs. out of scope. |
| `## N. Invariants` | late, before Non-goals | Numbered list of non-negotiable rules. |
| `## N. Interactions with other protocols` | second-to-last functional section | One sub-section per related protocol; describes what this one expects or changes in the other. |
| `## N. Non-goals` | near the end | Bulleted list with bold lead-ins; "this protocol does NOT cover X" items. |
| `## N. Cross-references` | final section | Bulleted list of related `protocol/*.md` and `skills/*/SKILL.md` files with one-line relation each. |

Not every protocol needs every section. A short protocol may skip
Interactions and Cross-references; a single-purpose protocol may not
have Non-goals. But when these sections appear, they go in the order
above.

---

## 7. Cross-references

The final section of a protocol uses this shape:

```markdown
## N. Cross-references

- `protocol/<other>.md` — <one-line relation>.
- `protocol/<other>.md` — <one-line relation> (patched).
- `skills/<agent>/SKILL.md` — <one-line relation>.
- `skills/<agent>/SKILL.md` — when drafted, inherits the role defined here.
```

Annotate `(patched)` if the change set landing this protocol also
modifies the cross-referenced doc.

---

## 8. Invariants

When the protocol carries non-negotiable rules, list them as a numbered
list with bold lead-ins:

```markdown
## N. Invariants

1. **Append-only.** No message in a thread is edited or deleted after
   posting. Corrections are posted as new messages referencing the
   original.
2. **Thread-target binding.** `id` mirrors `target` slug. One thread
   per target by default; second threads get `-b`, `-c` suffixes.
```

Invariants are the audit surface — a consistency probe greps for them
and a violation here is always a hard failure, never a warning.

---

## 9. What this standard does NOT mandate

- **Word count / length.** Some protocols are 100 lines, others are
  600. Length follows content, not format.
- **Section count.** A protocol with three top-level concepts has three
  numbered sections plus the standard close. A complex one has more.
- **Diagrammatic style.** ASCII art, mermaid (if rendered), or no
  diagram — author choice.
- **Voice.** Imperative ("Theorist must …") and descriptive ("Theorist
  emits …") are both acceptable; pick one per protocol and stay
  consistent.

---

## 10. Maintenance

When a protocol changes:

1. Edit the file under `protocol/`.
2. Run `bash scripts/sync-protocols.sh` to refresh every dependent
   skill's `references/` copy.
3. Run `bash scripts/sync-protocols.sh check` to confirm clean.
4. If the change is structural (new section, format normalization),
   skim this standard for any rule the change implicitly relies on.

There is no separate "protocol-CI" — drift is caught by the consistency
probes documented in `docs/milestone-process.md` Section C.

---

## 11. Cross-references

- `docs/milestone-process.md` — verification standard; consistency
  probes that catch protocol drift.
- `protocol/enrichment-loop.md` — the protocol that established the
  format standard codified here.
- `scripts/sync-protocols.sh` — the sync mechanism this standard
  references.
