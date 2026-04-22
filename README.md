# AssetLover — Macroeconomics Team-of-Agents
Version: 1.0 
Dated: 22 April, 2026

**Description:** A seven-agent AI research system for academic economics, designed for economic research. Upload seven Claude skills once; instantiate the vault template for each new project; the agents handle ingestion, synthesis, derivation, critique, writing, and comprehension tracking — end to end from source PDF to compiled SSRN-styled working paper.

---
**Author:** Nguyen Chi Thang (Fulbright University Vietnam & Ochna Research)

***Contact me via:*** thang.nguyen@ochnaresearch.work or thang.nguyen.240184@student.fulbright.edu.vn

**Author's Note:** While working on my marcoeconomic research (spoiler: about land-use right in Vietnam and China), I find that it's very tricky to have a well maintained literature review. My folder for doing literature review and writing study notes is a mess. So what I thought is what if I can use Claude Code to create a research vault where all of related literature, paper extractions, and all notes related to the research can be organized. This is why I create this project. To be honest, this repo is best-suited for macroeconomic research, but if you twist it a bit almost every research can be applicable. Have fun!

**P/S:** I paid Anthropic 70 USD to have access to Claude Code and extra-usage. If you find this repo helpful for your research, please help me buy more token or help me optimize token usage (or debugging)! My bank account is:

|Bank| Bank account|
|---|---|
| Techcombank (Vietnam) | 19072199466013|


---

## Prerequisites

| Tool | Purpose | Link |
|---|---|---|
| **Obsidian Desktop** (free) | Vault viewer and file navigator | obsidian.md |
| **Claude** (claude.ai) | Claude Code feature required | claude.ai |
| **pdflatex + bibtex** | Paper compilation only (optional) | MacTeX / TeX Live |

---

## Quick Start

**One-time setup (per machine):**

1. Clone or download this repo: `git clone <repo-url> assetlover`
2. Run `bash scripts/sync-protocols.sh` — must exit 0, 0 WARN lines
3. Upload each directory under `skills/` to Claude as a separate skill
4. See [SETUP.md](SETUP.md) for detailed installation steps

**Per-project setup:**

1. `cp -R store-template/ ~/Desktop/<project-name>/`
2. Open `~/Desktop/<project-name>/` in Obsidian Desktop; install required plugins (see [PLUGINS.md](store-template/PLUGINS.md))
3. Open the project directory in Claude Code — `CLAUDE.md` will guide you through initial setup
4. Drop a seed PDF into `store/library/pdf/` and call the Archivist skill

---

## Seven Agents

| Agent | Role |
|---|---|
| **Archivist** | Converts PDFs into Layer-1 extracts; answers "what do we have on X?" queries; runs ingestion pipeline |
| **PM** | Routes all agent tasks; enforces phase gates A–F; owns the append-only task ledger |
| **Theorist** | Synthesizes source papers into notes + claims; real-time sparring partner; translates to your notation canon |
| **Mathematician** | Produces auditable step-by-step derivations with explicit assumptions, givens, and 9-item audit checklist |
| **Critic** | Challenges claims and derivations with L1/L2 adversarial threads; enforces mutual-cancellation discipline |
| **Writer** | Turns converged Layer-2 artifacts into compiled LaTeX working papers under a shared stack |
| **Tutor** | Generates comprehension quizzes after new material lands; scores responses; tracks per-concept tier ladder |

---

## Three-Layer Knowledge Architecture

```
store/
├── library/              ← Layer 1: external knowledge
│   ├── pdf/              source PDFs
│   └── extracts/         Archivist ingestion index cards
├── claims/               ← Layer 2: endogenous knowledge
├── derivations/
├── arguments/
├── models/
├── notes/
├── papers/               ← Layer 3: furnished documentation
│   ├── latex/            shared LaTeX stack (cls, preamble, bib, figures)
│   └── <slug>/           one folder per paper: main.tex, main.pdf, Makefile
├── pm/tasks.md           append-only task ledger
└── tutor/                comprehension tier maps
```

---

## Repository Layout

| Path | Purpose |
|---|---|
| `skills/<name>/` | Upload-able Claude skill packages (7 agents). Each contains `SKILL.md` and a self-contained `references/` folder. |
| `protocol/` | Canonical protocol docs — single source of truth. `scripts/sync-protocols.sh` copies the relevant ones into each skill's `references/`. |
| `store-template/` | Seed directory for new projects. Copy to `~/Desktop/<project-name>/` per project. |
| `scripts/` | Repo maintenance: protocol sync, archivist deterministic scripts. |
| `docs/` | Operational documentation. |

---

## Documentation

| Document | Purpose |
|---|---|
| [TEMPLATE_INSTANTIATE.md](TEMPLATE_INSTANTIATE.md) | Full project setup and instantiation guide |
| [SETUP.md](SETUP.md) | Prerequisites, plugin installation, first-time Claude skill upload |
| [docs/user-guide.md](docs/user-guide.md) | Daily workflow: ingestion → synthesis → derivation → paper |
| [store-template/OBSIDIAN_GUIDE.md](store-template/OBSIDIAN_GUIDE.md) | Obsidian navigation tips and hotkeys |
| [docs/protocol-format-standard.md](docs/protocol-format-standard.md) | Format contract for protocol docs |

---

## Re-uploading Skills

After editing any `SKILL.md` or protocol file:

```bash
bash scripts/sync-protocols.sh   # must exit 0, 0 WARN
# Then re-upload the changed skill package to Claude
```

---

*Built by Nguyen Chi Thang. For questions and issues, open a GitHub issue.*
