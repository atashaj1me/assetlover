# Instantiating a New Research Project

This template produces a fresh project directory with the knowledge-vault skeleton
ready for the seven skills to operate on. Skills themselves are uploaded once to
Claude (from `skills/`); they are not copied per project.

## Steps

1. **Create the project directory.**

   ```
   cp -R store-template/ ~/Desktop/<project-slug>/store
   cd ~/Desktop/<project-slug>
   ```

2. **Drop Layer-1 source PDFs** into `store/library/pdf/`. These are the external
   canon the project engages with (e.g. Cochrane FTPL 2023, Wickens 2012).

3. **Open `store/` as an Obsidian vault** (File → Open folder as vault). Obsidian
   picks up the shipped `.obsidian/` config. On first open:
   - Settings → Community plugins → turn on community plugins.
   - Install every plugin listed as **Required** in `store/PLUGINS.md` (Dataview
     is mandatory; Templater / Obsidian-Git / Excalidraw recommended).
   - Reload the vault; dashboards under `store/dashboards/` become live.
   - Read `store/OBSIDIAN_GUIDE.md` for daily workflow.
   - Add `.obsidian/workspace.json` and Dataview cache files to the project's
     `.gitignore` if version-controlling.

4. **Seed a project-level `CLAUDE.md`** at the project root pointing at the vault:

   ```markdown
   This project uses the Macroeconomics Team-of-Agents system.
   Knowledge vault root: ./store
   Default author: [Your Name]
   Default theoretical lens: neoclassical DSGE / asset-market (Cochrane-style)
   ```

5. **First run**: invoke the Archivist to ingest every PDF in `store/library/pdf/`.
   This populates `store/library/extracts/` and `store/library/catalog.md`.

6. **Begin research**: invoke PM (or the Theorist directly for sparring sessions).

## What lives where inside an instantiated project

| Path | Owner | Purpose |
|---|---|---|
| `store/library/pdf/` | [RESEARCHER] | External source PDFs |
| `store/library/extracts/` | Archivist | Shallow ingestion index cards (Layer 1) |
| `store/library/catalog.md` | Archivist | Cross-linked catalog of all sources |
| `store/claims/` | Theorist | Atomic theoretical claims |
| `store/derivations/` | Mathematician | Auditable math derivations |
| `store/arguments/` | Critic / Theorist | Challenge threads, sparring logs |
| `store/models/` | Theorist | Full model specs (versioned) |
| `store/notes/` | Theorist | Technical notes (cross-paper syntheses) |
| `store/index.md` | Archivist | Auto-maintained TOC |
| `store/papers/<slug>/` | Writer | Working-paper drafts (Layer 3) |
| `store/latex/` | Writer | Shared LaTeX stack (cls, bib, preamble, figures) |
| `store/pm/tasks.md` | PM | Task ledger |
| `store/tutor/` | Tutor | Questionnaires, responses, comprehension map |
| `store/dashboards/` | Author | Read-only Dataview dashboards (orphans, open arguments, draft derivations, gap ledger, comprehension gaps, paper readiness) |
| `store/.obsidian/` | Author | Obsidian per-vault config — shipped as seed; customize freely |
| `store/OBSIDIAN_GUIDE.md` | Author | Daily workflow guide for using Obsidian with this vault |
| `store/PLUGINS.md` | Author | Install list for Obsidian community plugins |

## Upgrading an existing project when the template changes

Re-run the relevant protocol sync; project data under `store/` is preserved. The
protocol docs live inside each uploaded skill's `references/`, so a template
update reaches existing projects via a fresh skill upload, not by editing the
project directory.
