# Obsidian Guide — Working With This Vault

Daily workflow guide for using Obsidian on top of the team-of-agents knowledge store. The vault lives at `store/` inside each instantiated project; Obsidian is your primary surface for reading, navigating, and hand-editing it. Agents write into the same files, so Obsidian and the agents share the filesystem.

If you are reading this for the first time, start at Section 1. Otherwise jump to whichever section matches the question at hand.

## Contents

1. First-time setup
2. Core concepts mapped to vault objects
3. Daily reading workflow
4. Daily writing workflow
5. Working alongside the agents
6. Dashboards reference
7. Git workflow
8. Hotkey cheatsheet
9. Troubleshooting
10. Pointers into the rest of the system

---

## 1. First-time setup

Time required: 10 minutes.

1. Install Obsidian from obsidian.md if it is not already installed.
2. Open the vault. File → Open folder as vault → select this project's `store/` directory. Obsidian picks up the shipped `.obsidian/` configuration automatically.
3. Enable community plugins. Settings → Community plugins → Turn on community plugins. Accept the third-party plugin notice.
4. Install required plugins. Settings → Community plugins → Browse. Install and enable each plugin listed as "Required" in [`PLUGINS.md`](PLUGINS.md). Dataview is the only hard requirement today.
5. Install recommended plugins. Templater, Obsidian Git, and Excalidraw are recommended for day-to-day work. Optional but worth the five minutes.
6. Reload the vault. Cmd/Ctrl-R picks up newly installed plugins.
7. Verify dashboards. Open [`dashboards/orphans.md`](dashboards/orphans.md). If Dataview is installed correctly the table renders with either rows or "No results". If it renders as a raw code block, Dataview is not enabled yet.
8. Pin key views. Right-click [`dashboards/paper-readiness.md`](dashboards/paper-readiness.md) and [`dashboards/open-arguments.md`](dashboards/open-arguments.md) in side panes and pin them so they persist across reloads.

You are set up. Jump to Section 3 for daily reading, Section 4 for daily writing.

## 2. Core concepts mapped to vault objects

| Obsidian feature | Vault surface | Example |
|---|---|---|
| Wikilink `[[target]]` | Every cross-file reference. | In `claims/claim-[project]-lur.md`, `[[deriv-[project]-modified-tvc]]` points at the derivation that proves it. |
| Backlinks panel | Cross-checks Archivist's `links.downstream`. Toggle with Cmd-Shift-B. | Open `deriv-[project]-modified-tvc.md`; the panel shows every file that cites it. |
| Tag pane | YAML `tags: [ftpl, [project], asset-pricing]` is indexed here. | Click `#[project]` to list every [PROJECT]-related file across all layers. |
| Graph view | Cmd-G. Color groups shipped in `.obsidian/graph.json`. | Blue = claims, green = derivations, orange = arguments, yellow = notes, purple = models, grey = extracts, red = papers. Orphans show up as disconnected dots. |
| Quick switcher | Cmd-O. Fuzzy-find any file by name. | Type a keyword to jump from anywhere to `deriv-[project]-modified-tvc`. |
| Vault search | Cmd-Shift-F. Full-text across file + frontmatter. | Query `status: open path:arguments` lists every open argument thread. |
| Dataview dashboards | Files under `dashboards/` run live DQL against frontmatter. | `dashboards/draft-derivations.md` always shows the current `status: draft` set with no manual refresh. |
| Properties panel | Right sidebar, Cmd-Shift-P. Edits YAML frontmatter as a form. | Flip a claim's `status` from `proposed` to `derived` without opening the YAML block. |

Rule of thumb: anything in `store-schema.md` is already Obsidian-native. You do not configure anything extra.

## 3. Daily reading workflow

**Morning (5 minutes).** Open [`dashboards/gap-ledger.md`](dashboards/gap-ledger.md). Review what the Archivist raised. Anything Critic-bound or Mathematician-bound that needs a priority bump? Note it. Then open [`dashboards/open-arguments.md`](dashboards/open-arguments.md) and scan for threads idle past your tolerance.

**Deep reading.** When auditing a claim or derivation, Cmd-Click on wikilinks to open them in new panes. A useful three-pane layout: main pane = claim, right pane = derivation, far-right pane = argument thread. Read all three in parallel without losing your place.

**Cross-paper work.** For synthesis across sources, lean on the tag pane. `#ftpl` surfaces every FTPL-tagged file; filter further with the tag pane's search box. The graph view is good for spotting clusters: a dense cluster of claims around one model indicates accumulated theoretical depth; an isolated cluster is an idea that has not yet been connected in.

**End of session.** Open [`dashboards/orphans.md`](dashboards/orphans.md). Any row is a dangling thread: link it, supersede it, or reject it. The Archivist will keep raising G1 tasks for orphans otherwise.

## 4. Daily writing workflow

You rarely write full files from scratch. Most writing is editing what the agents produced, noting a thought to hand off, or capturing a correction.

**Inserting a new artifact.** Cmd-Shift-T opens the template picker. Pick `claim`, `derivation`, `argument`, `note`, `model`, or `paper`. The skeleton inserts with YAML frontmatter pre-filled (date fields auto-stamp if Templater is installed; with core Templates alone, fill them manually). Replace `<slug>` with the actual kebab-case slug, fill the sections, save.

**Wikilinks.** Type `[[` and Obsidian autocompletes against every vault file. Use the shortest unambiguous form. If two files share a slug across folders, use `[[folder/slug]]`.

**What NOT to hand-edit.** Never edit `links.upstream` or `links.downstream` in frontmatter. The Archivist owns those. If you want to signal a new relationship, drop the `[[wikilink]]` in the body; the next linking pass folds it into `links.upstream` automatically.

**Status transitions.** Edit `status` in the properties panel (right sidebar, Cmd-Shift-P) or directly in the frontmatter. Allowed transitions per type are listed in `store-schema.md`. Moving a claim to `accepted`, or a paper to `drafting`, triggers phase-gate checks from PM on the next task touching the file.

**Quick captures.** For thoughts that are not yet ready to become structured claims, use `notes/scratch-YYYY-MM-DD.md`. The Theorist can later promote pieces of it into structured claims or a proper technical note.

**Frontmatter hygiene.** The required keys (`id`, `type`, `created`, `updated`, `status`) must never go missing. Templates pre-fill them; if you strip a key, the next Archivist integrity check flags the file.

## 5. Working alongside the agents

Agents run from Claude invocations outside Obsidian. When they save a file, Obsidian auto-reloads it in the background. You do not need to close and reopen. A file being read in one pane keeps its scroll position through a background rewrite.

**Coordination rule.** Do not edit a file while an agent has it open for write. The task ledger at `pm/tasks.md` shows which tasks are `status: in-progress` and what files they target (`target_path` in the task packet). If the file you want to touch is listed, wait for the response packet.

**After an agent response.** Open the touched file, read the agent's output, inspect the audit block at the bottom of the response packet in `pm/tasks.md`, and decide: accept, return with selected-text comments, or open a follow-up task.

**Sparring with the Theorist.** This is the one case where you work in real time with an agent. The Theorist writes an `arguments/<slug>.md` thread and updates `notes/<slug>.md` as the conversation progresses. Keep `arguments/<slug>.md` open in a side pane while you talk; it is where parked and unresolved threads live, and the Tutor reads that list directly when generating your next questionnaire.

**Respect the audit blocks.** Every response packet carries an agent-specific audit block: the Mathematician's four-item checklist, Critic's orthogonality paragraph (L2), Theorist's parked-threads list (sparring), Writer's build log, Tutor's tier delta, Archivist's gap codes. These are the agent telling you what they noticed that the body of the work does not say. Read them.

## 6. Dashboards reference

Every file under `dashboards/` is a read-only view. You do not link to dashboards from claims, papers, or any other vault node — they exist to visualize state, not to be cited. The Archivist's linking pass skips the folder entirely.

| Dashboard | What it shows | When to act |
|---|---|---|
| [`orphans.md`](dashboards/orphans.md) | Layer-2 files with no upstream and no downstream links. | Any row means a dangling artifact. Link it, supersede it, or reject it before the next Archivist scan raises G1. |
| [`open-arguments.md`](dashboards/open-arguments.md) | Argument threads with `status: open`. | Any paper citing a target of an open argument is blocked from `status: compiled`. Close or park. |
| [`draft-derivations.md`](dashboards/draft-derivations.md) | Derivations still at `status: draft`. | They cannot anchor paper claims. Send back to Mathematician for an audit pass. |
| [`gap-ledger.md`](dashboards/gap-ledger.md) | Archivist-raised gap tasks (G1–G10) not yet closed. | Triage daily. High-priority gaps get escalated to PM for routing. |
| [`comprehension-gaps.md`](dashboards/comprehension-gaps.md) | Concepts Tutor has flagged tier `GAP` or `NEW`. | Schedule review time; these are concepts you cannot defend on demand. |
| [`paper-readiness.md`](dashboards/paper-readiness.md) | Per-paper open blockers: cited proposed-claims plus open-argument threads. | Check before starting a drafting session. Non-empty means do not start drafting yet. |

Two dashboards (`gap-ledger`, `comprehension-gaps`) assume per-file layout for tasks and comprehension tiers. If the current single-file layouts stay (`pm/tasks.md`, `tutor/comprehension.md`), those dashboards list the files themselves and you filter inside with Cmd-F. See the notes at the top of each dashboard.

## 7. Git workflow

The vault is a regular directory of markdown and JSON files; any git remote works. Two common paths:

**Command-line git.** Run from the instantiated project root (not inside `store/`). The project root contains `CLAUDE.md`, the `store/` directory, and anything else you layered on. Suggested cadence: commit after each agent response packet lands and is reviewed, so each commit corresponds to one task closure.

**Obsidian Git plugin.** If installed, it commits and pushes from inside Obsidian on a schedule or on demand. Recommended settings: automatic commits every 30 minutes, no automatic push (push manually so you can review the diff first).

**.gitignore.** Add these entries to the project's `.gitignore`:

```
store/.obsidian/workspace.json
store/.obsidian/workspace-mobile.json
store/.obsidian/cache
store/.obsidian/plugins/*/data.json
store/library/pdf/*.pdf
```

Per-user Obsidian state (which panes are open, pin positions) must never be committed. Plugin data files rebuild from frontmatter, so they are disposable. PDFs are excluded by convention; the extracts under `library/extracts/` are the committed record of what a PDF contained.

## 8. Hotkey cheatsheet

Defaults from the shipped [`.obsidian/hotkeys.json`](.obsidian/hotkeys.json):

| Shortcut | Action |
|---|---|
| Cmd-O | Quick switcher |
| Cmd-Shift-F | Vault search |
| Cmd-P | Command palette |
| Cmd-G | Graph view |
| Cmd-Shift-B | Toggle backlinks panel |
| Cmd-Shift-O | Outline panel |
| Cmd-Shift-P | Properties panel |
| Cmd-Shift-G | Tag pane |
| Cmd-Shift-T | Insert template (picker) |

Obsidian's built-in defaults for pane split (Cmd-Shift-Enter), new tab (Cmd-T), and navigation (Cmd-Alt-Left/Right) are unchanged.

## 9. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Dataview shows raw DQL | Plugin not enabled | Settings → Community plugins → enable Dataview. |
| Backlinks panel empty despite existing wikilinks | Stale cache | Settings → Files & Links → Re-index, or reload the vault. |
| Wikilink renders in red | Target missing or renamed | Rename one side so filename matches slug. The G7 scan will catch these on the next pass. |
| Properties panel missing | Core Properties plugin off | Settings → Core plugins → Properties view → Enable. Shipped config enables it already. |
| Template insertion does nothing | Template folder path not set | Settings → Core plugins → Templates → Template folder location → `.obsidian/templates`. |
| Graph view is empty | New vault with no content | Expected. Ingest one PDF via the Archivist to populate. |
| Hand-edit overwritten by agent | You edited a file mid-task | Check `pm/tasks.md` task status before editing. Recovery: core File Recovery plugin stores snapshots for the configured window. |
| Dashboard shows zero rows where you expect some | Frontmatter key mismatch | Open a sample file and check its frontmatter against the template in `.obsidian/templates/`. A missing or renamed key breaks the query. |

## 10. Pointers into the rest of the system

This guide is author-facing. The system-facing contracts live **outside this vault**, in the team-of-agents template repo. Open them in a separate editor when you need the authoritative spec.

| Document (in the skills repo) | Purpose |
|---|---|
| `protocol/store-schema.md` | Vault schema. Every agent obeys it; every template in this vault matches it. |
| `protocol/ingestion-spec.md` | What the Archivist produces from each PDF. |
| `protocol/gap-taxonomy.md` | G1–G10 gap codes and routing rules. |
| `protocol/handoff-format.md` | Task packet and response packet formats used in `pm/tasks.md`. |
| `protocol/argument-protocol.md` | Theorist-Critic argument thread structure. (In draft.) |
| `protocol/critique-rigor.md` | L1 vs L2 Critic rigor triggers. (In draft.) |
| `protocol/tutor-questionnaire.md` | Tutor questionnaire generation and scoring. (In draft.) |
| `protocol/phase-gates.md` | PM routing and phase-gate rules. (In draft.) |
| `skills/<agent>/SKILL.md` | Per-agent skill definition — what each agent does, its I/O contract, its audit requirements. |

If anything in this guide conflicts with the protocol docs, trust the protocol docs. They are the source of truth; this guide paraphrases them for the author's reading path.

If you want to change behavior this guide describes (hotkeys, plugin choices, dashboard queries), edit the shipped files under `.obsidian/` or `dashboards/` directly. Propagate back to the template repo later so new projects inherit the change.
