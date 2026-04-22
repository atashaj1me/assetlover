# Setup Guide

Step-by-step installation for first-time AssetLover users.

---

## 1. System requirements

| Requirement | Notes |
|---|---|
| macOS or Linux | Scripts use bash; Windows users need WSL or Git Bash; you can help me to build a Windows version! |
| Git | For cloning this repo |
| Obsidian Desktop (free) | Required for the Obsidian vault interface |
| Claude account (claude.ai) | Skills / Projects feature required |
| pdflatex + bibtex | **Optional** — only needed if you want to compile papers to PDF |

---

## 2. Install optional tools

### Obsidian

Download the free desktop app from [obsidian.md](https://obsidian.md).
No account required.

### pdflatex (for paper compilation)

**macOS:**
```bash
# Install MacTeX (full, ~4 GB) or BasicTeX (minimal)
brew install --cask mactex-no-gui
# or for minimal install:
brew install --cask basictex && sudo tlmgr update --self && sudo tlmgr install collection-latexrecommended
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt install texlive-latex-extra texlive-bibtex-extra bibtex
```

---

## 3. Clone this repository

```bash
git clone <repo-url> assetlover
cd assetlover
```

---

## 4. Sync protocol references

```bash
bash scripts/sync-protocols.sh
```

This copies canonical protocol files into each skill's `references/` folder.
**Must exit 0 with no WARN lines before you upload any skills.**

---

## 5. Upload skills to Claude (WITH Claude Code access!!!)

1. Go to [claude.ai](https://claude.ai) and open **Projects** or **Skills**
2. For each directory under `skills/`:
   - Upload the entire folder as one skill
   - The skill's name is taken from the `name:` field in `SKILL.md`
3. Upload order does not matter
4. Skills are shared across all your projects — upload once per machine

**Skill packages to upload (7 total):**

```
skills/archivist/
skills/pm/
skills/theorist/
skills/mathematician/
skills/critic/
skills/writer/
skills/tutor/
```

---

## 6. Instantiate your first project

```bash
cp -R store-template/ ~/Desktop/my-project/
```

Then:
1. Open `~/Desktop/my-project/` in Obsidian as a new vault
2. Obsidian will prompt you to trust and enable the Shell Commands plugin — approve it
3. Install the two required community plugins listed in [store-template/PLUGINS.md](store-template/PLUGINS.md):
   - **Dataview** — powers the six research dashboards
   - **Obsidian Shell Commands** — triggers archivist scripts on file save
4. Open the project in Claude Code: `cd ~/Desktop/my-project && claude`
5. Claude will read `CLAUDE.md` and guide you through the initial setup questions

---

## 7. Troubleshooting

### `bibtex: command not found` or `BIBINPUTS` error

Set `BIBINPUTS` before running bibtex from inside a paper folder:
```bash
cd store/papers/<slug>
BIBINPUTS=.:../latex/bib//: bibtex main
```
Or use the companion `Makefile` which sets this automatically:
```bash
make
```

### Obsidian Shell Commands plugin asks to trust scripts

Click "Allow" when prompted. The scripts run from `scripts/archivist/` and only
read/write files inside your vault directory.

### Skills not responding / using stale behavior

You may have edited a protocol file or SKILL.md without re-uploading. Run:
```bash
bash scripts/sync-protocols.sh   # must exit 0
```
Then re-upload the changed skill package to Claude.

### pdflatex error: `\bibliographystyle` already declared

Remove any `\bibliographystyle{...}` line from your `main.tex` — the
`assetlover.cls` (or `fulbright.cls`) class already declares the bibliography
style internally.

### `\citealt` undefined control sequence

The LaTeX stack uses **apacite**, not natbib. Replace natbib commands:
- `\citealt{key}` → `\citeNP{key}`
- `\citep{key}` → `\cite{key}`
- `\citet{key}` → `\citeA{key}`
