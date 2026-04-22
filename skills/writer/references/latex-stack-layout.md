# LaTeX Stack Layout

Authoritative reference for the vault's shared LaTeX infrastructure.
Read this before any `draft` or `maintain-stack` dispatch.

This file is Writer-facing only; it does not duplicate schema or
handoff contracts that live in `protocol/`. Its job is to pin down
the physical file tree, the class-inheritance chain, the package
load order, the masthead parameterisation, and the operational
procedures that keep the stack compiling.

---

## 1. File tree

```
store/
├── papers/                                 # Layer-3 output directory
│   │
│   ├── latex/                              # SHARED LaTeX STACK
│   │   ├── cls/
│   │   │   ├── workingpaper.cls            # shared base (~260 lines)
│   │   │   ├── assetlover.cls                   # thin brand wrapper
│   │   │   └── fulbright.cls               # thin brand wrapper (university)
│   │   │
│   │   ├── preamble/
│   │   │   └── math-macros.tex             # project-agnostic utilities
│   │   │                                   #   (\E, \Var, \dd, \pd, \norm, ...)
│   │   │
│   │   ├── bib/
│   │   │   └── master.bib                  # shared citation reservoir
│   │   │
│   │   ├── figures/                        # vault-shared diagrams
│   │   │   └── logos/
│   │   │       ├── black_full.png          # Ochna
│   │   │       ├── black_simple.png        # Ochna
│   │   │       └── Stacked-Formal-Lock-Up.png  # Fulbright
│   │   │
│   │   └── CHANGELOG.md                    # append-only stack-edit log
│   │
│   └── <slug>/                             # one folder per paper
│       ├── main.tex                        # entry point
│       ├── sections/                       # \input-ed section files
│       │   ├── 00-abstract.tex
│       │   ├── 01-introduction.tex
│       │   └── ...
│       ├── figures/                        # paper-local figures
│       ├── Makefile                        # convenience wrapper
│       ├── build.log                       # emitted by Writer on compile
│       └── main.pdf                        # compiled output
```

**Rationale for colocating `latex/` inside `papers/`.** The shared stack
sits exactly one level above every `main.tex`, so the relative path is
always `../latex/…`. That makes `\input`, `\documentclass`, and
`\bibliography` resolvable by pure relative-path lookup — no
`TEXINPUTS` / `BIBINPUTS` environment variables, no kpathsea magic,
no symlinks. A bare `pdflatex main.tex` from the paper directory
compiles end-to-end.

The one cost: `latex/` participates in the Obsidian vault graph under
`papers/`. Dataview queries that filter by path need to exclude
`papers/latex/**`. See `dashboards/*.md` for the exclusion idiom.

---

## 2. Class inheritance chain

```
  \documentclass{../latex/cls/<brand>}
             │
             │  \LoadClass{../latex/cls/workingpaper}
             ↓
    workingpaper.cls          ← shared base (~85% of class code)
             │
             │  \LoadClass{article}
             ↓
      article.cls             ← TeX Live system
```

### Why two layers

The base class (`workingpaper.cls`) owns:

- package loading (and load-order invariants);
- math operators (`\argmax`, `\argmin`, `\plim`);
- theorem environments (plain / definition / remark families);
- the `\graphicspath` ladder;
- the masthead machinery (commands + `\maketitle`);
- `anonymous` class option;
- `\AtBeginDocument` body-size hook and PDF metadata wiring;
- the apacite + hyperref compat patch.

The brand class (`assetlover.cls`, `fulbright.cls`, …) owns:

- `\documentclass{…}` surface name;
- default masthead copy (`\classification`, `\subject`);
- brand logo (`\logofile`, `\logoscale`, `\mastheadbottomskip`);
- brand colour tokens (`assetloveraccent`, `fulbrightcrimson`);
- body-size overrides if the brand is not 11pt (Fulbright is 12pt);
- section-heading size overrides via `\wp@sectionsize` and siblings
  (mutable macros captured lazily by `\titleformat` — see §4).

**Do NOT** `\documentclass{workingpaper}` directly in a paper. A
paper always goes through a brand class. If no existing brand fits,
add one via `maintain-stack` (see §12).

### Path-in-argument pattern

```latex
\documentclass{../latex/cls/assetlover}
```

`\documentclass{<name>}` ultimately calls `\InputIfFileExists{<name>.cls}`,
which does honour relative paths. Because the paper's CWD is
`store/papers/<slug>/`, the relative path `../latex/cls/assetlover`
resolves cleanly. Inside `assetlover.cls`, the follow-up
`\LoadClass{../latex/cls/workingpaper}` resolves by the same rule
(the CWD did not change; only the file being *read* did).

`\PassOptionsToClass{...}{../latex/cls/workingpaper}` uses the same
path key so options (e.g. `anonymous`) pass through correctly.

---

## 3. Package load order (invariants)

Order inside `workingpaper.cls` is deliberate. Do not permute without
a regression compile on at least one paper.

```
graphicx
xcolor[dvipsnames]          ← early, so later packages see colours
cmbright                    ← body font (CM Bright Sans)
lmodern                     ← Roman family for \rmfamily in headings
anyfontsize
amsmath
amsthm                      ← MUST come before newtxmath
newtxmath                   ← math font (provides \openbox, amssymb)
bm
fancyhdr
geometry{margin=0.8in}
parskip                     ← non-indent paragraph spacing
titlesec
pgfplots
float
enumitem
dirtytalk                   ← \say{...}
booktabs
tabularx
apacite                     ← bib style (apacite.bst)
appendix[toc,page]
↓ (\NAT@parse predefine)
hyperref[colorlinks,...]    ← LAST
```

### Three invariants

**I1. `amsthm` before `newtxmath`.**
Violation symptom:
```
! LaTeX Error: Command \openbox already defined.
```
Root cause: `newtxmath` defines `\openbox` on load; `amsthm` then
tries to define its own. Load `amsthm` first and it claims the name.

**I2. `\NAT@parse` pre-defined before `hyperref`.**
Violation symptom (third pdflatex pass only, after bibtex has
emitted `\bibcite` entries into `.aux`):
```
! Undefined control sequence. \hyper@@link -> ...
```
Root cause: hyperref, at package-load time, checks
`\@ifundefined{NAT@parse}`. If true (natbib not loaded), hyperref
installs its *own* `\bibcite` whose body is a non-robust
`\hyper@@link`. apacite's `\protected@edef\@citeP{...}` then expands
that non-robust macro in an unexpandable context, crashing TeX.
apacite tries to fool hyperref by defining `\NAT@parse` itself, but
only in `\AtBeginDocument` — too late.

Fix (already in `workingpaper.cls`):
```latex
\@ifundefined{NAT@parse}{%
  \def\NAT@parse{This is a fake natbib command to fool hyperref.}%
}{}
% then:
\RequirePackage[colorlinks=true, allcolors=BlueViolet]{hyperref}
```

**I3. `hyperref` last.**
Standard LaTeX rule — hyperref patches many other packages, so it
needs to run after all its targets have loaded. The only package
loaded after hyperref in our stack is `apacite` (not true — apacite
loads before hyperref), so this is respected.

If a new `maintain-stack` dispatch adds a package, it almost always
goes *before* the `\NAT@parse` block. Anything after hyperref is
suspect.

---

## 4. Fonts and heading sizes

### Font families

| Surface | Family | Source |
|---|---|---|
| Body text | CM Bright Sans | `cmbright` + `\renewcommand{\sfdefault}{cmss}` |
| Section headings | Latin Modern Roman | `lmodern` + `\rmfamily` captured by `\titleformat` |
| Math | Times-compatible | `newtxmath` |

The `\rmdefault` dance in `workingpaper.cls` is subtle:

1. Set `\rmdefault` = `cmss` (initial; doesn't matter, soon flipped).
2. `\titleformat{\section}{\normalfont … \rmfamily}{…}…` — this
   captures `\rmfamily` as a *token*, resolved at typeset time.
3. Flip `\rmdefault` = `lmr`. Now when a section is typeset,
   `\rmfamily` activates Latin Modern Roman — only for headings.
4. Body text uses `\sfdefault` = `cmss` (CM Bright Sans).

### Heading-size macros (override points)

```latex
\providecommand{\wp@sectionsize}     {\fontsize{13pt}{16pt}}
\providecommand{\wp@subsectionsize}  {\fontsize{12pt}{15pt}}
\providecommand{\wp@subsubsectionsize}{\fontsize{12pt}{14pt}}
```

Three `\providecommand`s → brand classes can `\renewcommand` them
without re-calling `\titleformat`. The values are looked up lazily
at typeset time. Example from `fulbright.cls` (12pt body):

```latex
\renewcommand{\wp@sectionsize}     {\fontsize{14pt}{17pt}}
\renewcommand{\wp@subsectionsize}  {\fontsize{13pt}{16pt}}
\renewcommand{\wp@subsubsectionsize}{\fontsize{12pt}{15pt}}
```

Body size is set by an `\AtBeginDocument` hook. Brand-class hooks
register *after* the base-class hook, so they win:

```latex
% fulbright.cls
\AtBeginDocument{%
  \fontsize{12pt}{15pt}\selectfont
}
```

---

## 5. Masthead machinery

Public commands (callable from the brand class OR the paper):

| Command | Purpose | Default |
|---|---|---|
| `\classification{...}` | top-right classification line | `` (empty) |
| `\subject{...}` | top-right subject/category line | `` (empty) |
| `\logofile{...}` | top-left logo filename (via `\graphicspath`) | `` (empty) |
| `\logoscale{...}` | `\includegraphics[scale=...]` for the logo | `1` |
| `\mastheadbottomskip{...}` | vertical gap between masthead and title | `-5pt` |

Each command `\renewcommand`s an internal `\wp@<name>` macro that
`\maketitle` reads. Empty slots are suppressed — if `\logofile` is
never set, the left half of the masthead is blank.

### `anonymous` class option

```latex
\documentclass[anonymous]{../latex/cls/assetlover}
```

Sets `\ifwp@anonymous` true. `\maketitle` then prints `Author(s)
withheld for blind review` instead of `\@author`, and PDF metadata
records `pdfauthor={Anonymous}`. Used for SSRN / double-blind
submissions.

---

## 6. `\graphicspath` resolution ladder

```latex
\graphicspath{%
  {./}%                           1. current paper dir (main.tex's CWD)
  {./figures/}%                   2. per-paper figures subfolder
  {./logo/}%                      3. legacy per-paper logo folder
  {../latex/figures/}%            4. vault-shared figures
  {../latex/figures/logos/}%      5. vault-shared brand logos
}
```

`\includegraphics{black_full.png}` searches in this order, first hit
wins. Brand logos live in (5), so the brand class can say
`\logofile{black_full.png}` without a path prefix — the paper does
not need to know where logos come from.

Adding a paper-local figure: drop it in `store/papers/<slug>/figures/`
and cite by basename. Adding a shared figure: use `maintain-stack`
to migrate it to `store/papers/latex/figures/`.

---

## 7. Math operators, macros, and notation

### In the class (`workingpaper.cls`)

```latex
\DeclareMathOperator*{\argmax}{arg\,max}
\DeclareMathOperator*{\argmin}{arg\,min}
\DeclareMathOperator*{\plim}{plim}
```

These three live in the class because they're load-bearing (cited in
canonical econ notation). Do NOT duplicate them in `math-macros.tex`.

### In the preamble fragment (`math-macros.tex`)

Project-agnostic utilities: `\E`, `\Prob`, `\Var`, `\Cov`, `\Et`, `\R`,
`\N`, `\Z`, `\Cset`, `\Rpp`, `\Normal`, `\iidsim`, `\todist`, `\toprob`,
`\toas`, `\dd`, `\pd`, `\pdtwo`, `\pdmix`, `\abs`, `\norm`, `\inner`,
`\set`, `\given`, `\indic`, `\sign`, `\diag`, `\tr`, `\rk`, `\spn`,
`\Span`, `\proj`, `\vect`, `\mat`, `\transpose`, `\inv`, `\eqsep`,
`\where`, `\suchthat`.

`\input`-ed by every paper:
```latex
\input{../latex/preamble/math-macros}
```

### Canon enforcement — NOT in the stack

The vault's **symbol vocabulary** (what `\Lambda_{t,t+1}` *means*,
which letter is the SDF, which is the price level, …) lives in
`store/notes/notation-canon.md`, NOT in a macro file. The canon is
descriptive prose + tables; it does not ship LaTeX commands.

The Writer's job is to *consult* the canon and render symbols
accordingly. New symbols are NEVER added via `\newcommand` in
`main.tex`; they go through a canon-extension proposal (Theorist)
and, if they warrant a rendering shortcut, get added to
`math-macros.tex` via a `maintain-stack` dispatch.

---

## 8. Theorem environments

Three AMS styles, each with section-scoped numbering:

| Style | Body | Head | Environments |
|---|---|---|---|
| `plain` | italic | bold | `theorem`, `proposition`, `lemma`, `corollary` |
| `definition` | roman | bold | `definition`, `model`, `example` |
| `remark` | roman | italic | `remark`, `assumption` |

`proof` comes from `amsthm` and is not `\newtheorem`'d.

Claim-to-environment mapping (the Writer follows this at `draft` time):

| Claim `type:` field | LaTeX environment |
|---|---|
| `theorem` | `theorem` |
| `proposition` | `proposition` |
| `lemma` | `lemma` |
| `corollary` | `corollary` |
| `definition` | `definition` |
| `assumption` | `assumption` |
| `model` | `model` |
| `remark` | `remark` |

If a claim has a bespoke `type:` the Writer doesn't recognise, flag
via `suggested_handoff` to PM — do not invent a new environment.

---

## 9. Abstract environment

Customised in `workingpaper.cls`:
```latex
\renewenvironment{abstract}
  {\noindent\fontsize{10pt}{12pt}\selectfont\textbf{Abstract\quad}\ignorespaces}
  {\par}
```

Left-flush, 10pt, inline bold label. No indentation, no
centering, no italics. Compact working-paper style.

---

## 10. Bibliography

Set at the class level:
```latex
\renewcommand{\refname}{References}
\bibliographystyle{apacite}
```

In `main.tex`:
```latex
\bibliography{../latex/bib/master}
```

The path-in-argument form means `bibtex` finds `master.bib` via
relative-path resolution — no `BIBINPUTS` env var needed. See
§13 for the full compile sequence.

For `master.bib` schema and citation-key conventions, see
`references/bibtex-conventions.md`.

---

## 11. Per-paper folder shape (at `draft` time)

```
store/papers/<slug>/
├── main.tex                  # \documentclass, \input, frontmatter,
│                             # \bibliography, glue between sections
├── sections/
│   ├── 00-abstract.tex       # \begin{abstract} ... \end{abstract}
│   ├── 01-introduction.tex
│   ├── 02-model.tex
│   ├── 03-result.tex
│   └── 04-conclusion.tex
├── figures/                  # paper-local .pdf / .png / .tikz
├── Makefile                  # one-line targets (see §13)
├── build.log                 # Writer-emitted per-compile log
└── main.pdf                  # compiled output
```

### Naming conventions

- **Slug:** kebab-case, short, descriptive. `fiscal-theory-valuation`,
  not `cochrane_extension_paper`.
- **Section files:** `NN-<topic>.tex`, zero-padded numeric prefix for
  stable sort. The prefix is ordinal, not structural — renumbering
  is a `revise` dispatch.
- **Figure files:** basename is descriptive; PDF preferred over PNG
  for line art.

### Cross-reference idiom

Every theorem, proposition, figure, table gets a `\label{…}` in the
section file and is `\ref{…}`'d from elsewhere. Label prefixes:

| Object | Prefix |
|---|---|
| theorem/prop/lemma/corollary | `thm:` |
| definition/model/assumption | `def:`, `mdl:`, `as:` |
| equation | `eq:` |
| figure | `fig:` |
| table | `tab:` |
| section | `sec:` |
| appendix | `app:` |

Renaming a label is a cascade — every `\ref{…}` in the paper must
update in the same `revise` dispatch. `build.log`'s "Unresolved
references" check is the audit.

---

## 12. Adding a new brand class

Scenario: [RESEARCHER] co-authors a paper with Faculty X at University Y;
their house style wants its own masthead.

**Dispatch:** `maintain-stack` with `target_file:
store/papers/latex/cls/<brand>.cls`.

### Brand-class template

```latex
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{<brand>}[YYYY/MM/DD v0.1 <brand> working-paper class]

% =====================================================================
%  <BRAND> WORKING-PAPER CLASS
%  File: store/papers/latex/cls/<brand>.cls
% ---------------------------------------------------------------------
%  Usage (in store/papers/<slug>/main.tex):
%
%     \documentclass{../latex/cls/<brand>}
%     ...
% =====================================================================

% Options -- forwarded to the shared base.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{../latex/cls/workingpaper}}
\ExecuteOptions{a4paper,11pt}       % or 12pt for larger-body brands
\ProcessOptions\relax

\LoadClass{../latex/cls/workingpaper}

% Optional: 12pt body override
% \AtBeginDocument{\fontsize{12pt}{15pt}\selectfont}
% \renewcommand{\wp@sectionsize}     {\fontsize{14pt}{17pt}}
% \renewcommand{\wp@subsectionsize}  {\fontsize{13pt}{16pt}}
% \renewcommand{\wp@subsubsectionsize}{\fontsize{12pt}{15pt}}

% Brand defaults
\classification{<default classification line>}
\subject{}
\logofile{<brand-logo>.png}
\logoscale{1}
\mastheadbottomskip{-5pt}

% Brand colours (available to the document body)
\definecolor{<brandname>primary}{HTML}{HHHHHH}
\definecolor{<brandname>accent}{HTML}{HHHHHH}

\endinput
```

### Rules

- **Thin wrapper only.** A brand class does NOT re-declare packages,
  re-set math operators, or re-define theorem environments. Those
  live in `workingpaper.cls`.
- **Logo in `store/papers/latex/figures/logos/`.** Base name only in
  `\logofile`; `\graphicspath` handles resolution.
- **Colours named with the brand prefix** (`<brand>primary`,
  `<brand>accent`) — authors use them with `\textcolor`, `\color`, or
  inside `\definecolor` aliases.
- **Registered in the changelog** (see §14).

---

## 13. Compile sequence

### Full build (three pdflatex passes + bibtex)

```
$ pdflatex main.tex            # pass 1 — produces .aux with \citation{...}
$ bibtex main                  # reads .aux, writes .bbl
$ pdflatex main.tex            # pass 2 — reads .bbl, writes \bibcite{...} to .aux
$ pdflatex main.tex            # pass 3 — resolves \cite against \bibcite, finalises refs
```

No environment variables needed — `\documentclass{../latex/cls/<brand>}`,
`\input{../latex/preamble/math-macros}`, and `\bibliography{../latex/bib/master}`
each resolve via relative-path lookup from the paper's CWD.

### Makefile (convenience wrapper)

```makefile
MAIN       := main
TEX        := pdflatex -interaction=nonstopmode -halt-on-error
BIBTEX     := bibtex

.PHONY: all quick clean distclean
all: $(MAIN).pdf
$(MAIN).pdf: $(MAIN).tex
	$(TEX) $(MAIN).tex
	$(BIBTEX) $(MAIN)
	$(TEX) $(MAIN).tex
	$(TEX) $(MAIN).tex
quick:
	$(TEX) $(MAIN).tex
clean:
	rm -f $(MAIN).aux $(MAIN).log $(MAIN).out $(MAIN).bbl $(MAIN).blg \
	      $(MAIN).toc $(MAIN).lof $(MAIN).lot $(MAIN).synctex.gz
distclean: clean
	rm -f $(MAIN).pdf
```

`make` and a manual three-pass are behaviourally identical. Writer
uses the Makefile by preference because it's more auditable under
CI-like tooling.

### Common pass-3-only failures

| Symptom | Root cause | Fix |
|---|---|---|
| `\hyper@@link -> ...` undefined | apacite + hyperref 2024 clash | Pre-define `\NAT@parse` before hyperref loads (already in base class); do NOT patch `main.tex`. |
| `Label(s) may have changed. Rerun` | pass-count underrun | Ensure three passes; `make clean && make all`. |
| `Citation 'foo' undefined` after bibtex | missing entry in master.bib | Stop, raise Archivist `ingest` dispatch. |
| `Reference `eq:foo' undefined` | label typo or `\label` lost | Grep for the label; fix typo or restore `\label`. |

### Benign warnings (suppress in `build.log` "Suppressed" section)

- `Package pgfplots Warning: running in backwards compatibility mode`
- `Package hyperref Warning: Token not allowed in a PDF string (Unicode)`
  from `\textbf`, `\textit`, or superscripts in `\title` / `\author`
- `LaTeX Font Warning: Some font shapes were not available, defaults substituted`

---

## 14. Changelog discipline

Every `maintain-stack` dispatch appends one line to
`store/papers/latex/CHANGELOG.md`:

```
YYYY-MM-DD  <file>  <one-line change summary>  [<dispatch-id or PM-task-id>]
```

Example entries:
```
2026-04-22  cls/workingpaper.cls          add \NAT@parse predefine to fix apacite+hyperref third-pass failure  [pm-task-042]
2026-04-22  cls/workingpaper.cls          relocate graphicspath for papers/latex/ colocation  [pm-task-043]
2026-04-25  cls/brandxyz.cls              new brand class for XYZ University co-author  [pm-task-055]
2026-05-02  bib/master.bib                append cochrane-2023-fiscal per Archivist ingest  [pm-task-061]
```

Newest entry on top. Lines are immutable — an error is corrected by
a new line, not an edit to the old one.

Archivist's G-scan reads `CHANGELOG.md` to decide which papers need
a `compile` dispatch after a stack edit.

---

## 15. Obsidian / vault interactions

- **Markdown outside the latex tree only.** Anything `.md` inside
  `papers/latex/` is a stack artifact (e.g., `CHANGELOG.md`) and
  should not be wikilinked from claims / derivations. Dashboards
  exclude the path.
- **`main.pdf` is not a vault node.** PDFs are opened externally;
  Obsidian shows them as attachments. The Writer does not create a
  companion `.md` summary.
- **`build.log` is plain text**, grep-friendly by design. Archivist's
  scan reads sections by header (`## Passes`, `## Warnings (non-benign)`,
  `## Unresolved citations`).

---

## 16. Known limitations

- **Per-paper `.bib` subsetting is NOT supported by the current
  layout.** A paper uses the whole `master.bib`; bibtex only
  includes cited keys into the rendered references, so bloat is not
  visible. If subset-per-paper becomes necessary (e.g., a submission
  venue insists on it), the workaround is a `maintain-stack`
  dispatch generating a per-paper subset via
  `bibtool -x <slug>.aux -o <slug>.bib master.bib`, cited as
  `\bibliography{<slug>}`. Not standard practice; surface it as
  `suggested_handoff` if requested.
- **Windows compatibility untested.** Path-in-argument with forward
  slashes works in pdflatex on Linux and macOS; on Windows,
  pdflatex accepts forward slashes too, but the Makefile uses
  POSIX-only `rm`. A `clean.bat` companion is a future
  `maintain-stack` dispatch if Windows support is needed.
- **Biber / biblatex untested.** The stack is apacite + bibtex.
  Switching to biblatex would require removing the `\NAT@parse`
  workaround and may conflict with the APA citation rendering.
  Not a Writer concern at present; flag as `maintain-stack` if the
  submission venue demands biblatex.

---

## 17. Quick reference (for Writer dispatches)

| Task | File touched | Dispatch type |
|---|---|---|
| Scaffold a new paper | `store/papers/<slug>/` (new) | `draft` |
| Fix a paragraph / citation / typo | `store/papers/<slug>/sections/…` | `revise` |
| Rebuild after upstream change | nothing (compile only) | `compile` |
| Add a new brand class | `store/papers/latex/cls/<brand>.cls` | `maintain-stack` |
| Edit shared base class | `store/papers/latex/cls/workingpaper.cls` | `maintain-stack` |
| Add a math-macros entry | `store/papers/latex/preamble/math-macros.tex` | `maintain-stack` |
| Append a BibTeX entry | `store/papers/latex/bib/master.bib` | `maintain-stack` (or Archivist `ingest`) |
| Migrate a figure to shared | `store/papers/latex/figures/` | `maintain-stack` |

Every stack edit lands a `CHANGELOG.md` line (§14) and a regression
compile on at least one downstream paper.
