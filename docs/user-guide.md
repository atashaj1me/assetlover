# User Guide — Macroeconomics Team-of-Agents

Operational documentation for the AssetLover research workflow.
Written from the Phase 4 acceptance run (2026-04-22).

---

## 1. Starting a new project

**One-time setup (already done):** Upload all seven skill packages from
`skills/<name>/` to Claude as separate skills. The description field in
each SKILL.md becomes the skill's callable name. Do this once; re-upload
only when SKILL.md files change.

**Per-project instantiation:**

```
cp -r store-template/ ~/Desktop/<project-slug>/
cd ~/Desktop/<project-slug>/
```

Open the directory in Obsidian. Verify:
- Dataview dashboards in `store/.obsidian/` render without errors.
- Template hotkeys are active (see `store/OBSIDIAN_GUIDE.md`).
- `CLAUDE.md` exists at the root — this is the project context file Claude Code reads.

Seed `CLAUDE.md` with:
```
Knowledge vault root: ./store
Research question: <your question>
Default theoretical lens: <e.g. neoclassical DSGE / asset-market (Cochrane-style FTPL)>
Active PDF: library/pdf/<filename>.pdf
```

Drop your seed PDF into `store/library/pdf/` and open a Claude Code session
in the project directory.

---

## 2. Agent invocation — quick reference

All agents are invoked by calling the relevant skill. Each dispatch command
is spelled out in the agent's SKILL.md; the table below gives the daily-use
shortcuts.

| Agent | When to call | Key dispatch |
|---|---|---|
| **Archivist** | New PDF to ingest; link-pass needed after batch artifact creation | `ingest pdf/<filename>.pdf` |
| **PM** | Open new task; promote argument thread; check phase gate | `triage` / `promote <id>` / `close <id>` |
| **Theorist** | Synthesize a paper into a note + claims; derive a result; spar on a draft claim | `synthesize <extract-id>` / `derive <model-id>` / `spar <claim-id>` |
| **Mathematician** | Formal auditable derivation; audit an existing derivation; revise | `derive <model-id> <goal-statement>` |
| **Critic** | Open L1/L2 critique on a derivation; continue a thread | `open-thread <deriv-id>` / `respond-in-thread <arg-id>` |
| **Writer** | Draft LaTeX paper from Layer-2 artifacts; compile; revise | `draft <slug> <claim-ids>` / `compile <slug>` |
| **Tutor** | Generate comprehension quiz; score your responses | `generate-quiz <covered-ids>` / `score-response <response-file>` |

**Context file:** Every call should be made from a Claude Code session
opened in the instantiated project directory. The agents read `CLAUDE.md`
and `store/notes/notation-canon.md` on every call — keep these files
current.

---

## 3. Typical daily workflow

### Ingesting a new paper

1. Drop PDF into `store/library/pdf/`.
2. Call **Archivist** `ingest <filename>`. Output: `store/library/extracts/ext-<slug>.md`.
3. Verify the extract has: correct BibTeX key, notation translation table,
   10 body sections in order, `enrichment_state: shallow`.
4. Archivist auto-runs link-pass — check that `catalog.md` is updated.

### Synthesizing a paper into vault knowledge

1. Call **PM** `triage` with reason "synthesize on <extract-id>".
   PM writes a task block to `store/pm/tasks.md`.
2. Call **Theorist** `synthesize <extract-id>`. Output: one technical note
   (`note-<slug>.md`) + N claim files.
3. PM updates the task to `done`; Archivist link-pass updates extract's
   `links.downstream`.

### Deriving a new result

1. Verify a model file exists (`store/models/model-<slug>.md`).
2. Call **Mathematician** `derive <model-id> "<goal statement>"`. Output:
   `store/derivations/deriv-<slug>.md` with explicit A-list, G-list, and
   numbered steps.
3. Call **PM** to open an L2 argument thread if the derivation introduces
   an original result (i.e. not a textbook identity).
4. Call **Critic** `open-thread <deriv-id>`. Output: `store/arguments/arg-<slug>-l2.md`
   with three independent challenges + mutual-cancellation paragraph.

### Writing a paper

1. Confirm the PM task for the paper has `gate: A` cleared (L2 argument
   thread exists and is `open` or `converged`).
2. Call **Writer** `draft <paper-slug> <claim-ids> <deriv-ids>`. Output:
   `store/papers/<slug>/main.tex` and `main.pdf`.
3. If BibTeX errors occur, check:
   - No `\bibliographystyle` in `main.tex` — the `assetlover.cls` class declares it.
   - Use apacite citation commands (`\cite`, `\citeNP`, `\citeA`) — not
     natbib variants (`\citealt`, `\citep`, `\citet`).
4. Call **Writer** `compile <slug>` after any LaTeX edits to verify clean build.

### Answering a Tutor quiz

1. Open the questionnaire file the Tutor generated in
   `store/tutor/questionnaires/<date>-<slug>.md`.
2. Create the response file at the path specified in `response_file:` frontmatter.
3. Write free-text answers in the format:
   ```
   ## Q1
   [your answer]
   ## Q2
   [your answer]
   ```
4. Call **Tutor** `score-response <response-file>`. Output: tier updates in
   `store/tutor/comprehension.md`.
5. **Important:** A RED score on Q3 or Q4 of any research quiz triggers a PM
   task blocking the paper from advancing to Layer 3 (phase gate G9). Resolve the
   comprehension gap before calling Writer `compile`.

---

## 4. PM task ledger (`store/pm/tasks.md`)

The ledger is append-only. Each task block has the structure:

```yaml
task_id: task-YYYYMMDD-<slug>
type: synthesize | derive | critique | draft | quiz
status: open | in-progress | done | blocked
dispatch: <agent> <command> <args>
gate: A | B | C | D | E | F   # phase gate that must be cleared first
depends_on: [task-id-1, task-id-2]
payload:
  ...
acceptance:
  - criterion 1
  - criterion 2
```

To check what is blocking the current paper:
1. Open `store/pm/tasks.md`.
2. Find all tasks with `status: open` or `status: blocked`.
3. Check the `gate:` field — gate A requires an L2 argument thread; gate B
   requires Tutor GREEN on Q3/Q4; gates C–F are reserved for later phases.
4. Call **PM** `triage` if no task exists for the work you want to do — the
   PM will create the task block and identify dependencies.

---

## 5. Notation canon

`store/notes/notation-canon.md` is the single source of truth for symbol
assignments. Agents read it on every call; the LaTeX preamble in
`store/papers/latex/preamble/math-macros.tex` should stay in sync.

**To add a new symbol:**

1. The Theorist will propose `note-local-*` placeholders in the synthesizing
   note when no canon symbol exists (e.g. `note-local-ρ` before LUR notation
   is ratified).
2. Review the notation proposal attached to the note's "Next steps" section.
3. If you approve, add the symbol to `notation-canon.md` §III and to
   `math-macros.tex`. The Theorist will replace `note-local-*` placeholders
   on its next call.

**Do not** let placeholders persist into a Writer `draft` call — Writer
will error on undefined LaTeX macros.

---

## 6. Known open items from the Phase 4 acceptance run

See the phase-4 milestone archive in the development repo for the full list
of open items surfaced during the acceptance run. The main structural
limitation of v0.1: the Critic A7 assumption gap (derivation uses household
TVC to conclude `lim_T E_t[Λ_{t,T}] → 0` without explicitly assuming `r* > 0`
bounded away from zero) and the Obsidian dashboard visual verification
(acceptance run operated entirely through Claude Code file I/O — verify
dashboards render in Obsidian Desktop before treating a project as
production-ready).

---

## 7. Re-uploading skills

When you edit a SKILL.md or any file under `skills/<name>/references/`, you
must re-upload that skill package to Claude before the updated version takes
effect.

Before re-uploading:

```bash
cd <path-to-assetlover-repo>
bash scripts/sync-protocols.sh
```

This copies the canonical `protocol/*.md` files into each skill's
`references/` directory. The script must exit 0 with 0 WARN lines before
uploading. Never upload a stale `references/` directory.

---

## 8. Pointers

| Resource | Path |
|---|---|
| Template vault | `store-template/` |
| All 7 skill packages | `skills/{archivist,pm,theorist,mathematician,critic,writer,tutor}/` |
| All 10 protocols | `protocol/*.md` |
| LaTeX class + preamble | `store-template/papers/latex/` (also `store/papers/latex/` in instantiated projects) |
| Protocol sync script | `scripts/sync-protocols.sh` |
| Phase 4 milestone archive | `docs/phase-4-instantiation.md` |
| Process verification standard | `docs/milestone-process.md` |
