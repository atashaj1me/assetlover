# BibTeX conventions — shared `master.bib`, apacite citations

Reference for the Writer agent. Defines the authority, shape, and
discipline of the vault's shared bibliography. Every citation in every
Layer-3 paper resolves through `master.bib`; this file is the contract.

Companion to `latex-stack-layout.md` (which owns `.cls`, preamble, and
compile sequence). Load-order and hyperref interaction details live
there; this doc owns bib entries, keys, and cite commands.

---

## 1. Authority

`store/papers/latex/bib/master.bib` is the **single canonical
bibliography** for the vault. Every paper cites against it; no paper
ships its own private `.bib`.

The rule:

> If a citation key is not in `master.bib`, the paper cannot compile
> that reference. The fix is an Archivist `ingest` dispatch that
> appends the entry. **Fabricating a BibTeX entry inline or in a
> sidecar `.bib` is prohibited.**

Why:

1. **Cross-paper reuse.** A citation key entered once for paper A is
   available to paper B without re-entry. Typos stay fixed; DOIs stay
   consistent; author-name spelling stays consistent.
2. **Archivist coupling.** Ingested PDFs in Layer-1 (`library/pdf/`)
   are paired one-to-one with `master.bib` entries via the Archivist's
   ingestion pass. A missing citation in `master.bib` is also a
   missing library extract; fixing one fixes both.
3. **Audit trail.** Every bib entry has a provenance — the PDF it was
   ingested from, the extract that summarises it. Inline `\bibitem`
   or sidecar `.bib` entries have no provenance and defeat the audit.

The Writer never edits `master.bib` during a `draft` or `revise`
dispatch. Bib edits happen only in a `maintain-stack` dispatch (for
reorganization, normalization, deduplication) or via Archivist
`ingest` (for new entries). See §11.

---

## 2. File location and scope

```
store/papers/latex/bib/
└── master.bib        # single file, flat (no @string, no @preamble)
```

One file. No splitting by topic, author, or year. `master.bib` grows
monotonically; entries are append-only in the Archivist-ingest
workflow. Reorganizations (sort, dedupe, DOI normalization) happen as
a `maintain-stack` dispatch and are logged in
`store/papers/latex/CHANGELOG.md` with the entry count delta.

Per-paper `.bib` subsetting (e.g., `store/papers/<slug>/refs.bib`
containing only the keys that paper cites) is an **explicit
non-feature** for now. apacite + bibtex reads the full `master.bib`
at ~5–10ms per kilobyte on modern machines; the performance budget is
not a concern at current scale. If the vault's `master.bib` ever
exceeds ~10 MB or build time ever exceeds ~10s we revisit. Until
then, every paper's preamble says:

```latex
\bibliography{../latex/bib/master}
```

The path-in-argument pattern (see `latex-stack-layout.md` §10) means
bibtex finds the file without any `BIBINPUTS` env-var setup.

---

## 3. Citation-key convention

Keys follow **Google-Scholar–style**:

```
<lastname-of-first-author><4-digit-year><first-significant-title-word>
```

All lowercase. No hyphens, underscores, or camelCase. No diacritics
(ASCII only in the key; diacritics preserved in the `author` field —
see §5).

Examples from the current `master.bib`:

| Entry | Key |
|---|---|
| Cochrane (2023), *The Fiscal Theory of the Price Level* | `cochrane2023fiscal` |
| Campbell & Cochrane (1999), *By force of habit…* | `campbell1999force` |
| Hansen & Jagannathan (1991), *Implications of security market data…* | `hansen1991implications` |
| Mehra & Prescott (1985), *The equity premium: A puzzle* | `mehra1985equity` |
| Fernández-Villaverde et al. (2015), *Fiscal volatility shocks…* | `fernandez2015fiscal` |

Rules for picking the "first significant title word":

- Skip articles (`a`, `an`, `the`), prepositions, and conjunctions.
- Skip single-letter words.
- Use the **first noun** or the first word that conveys topic. For
  *"The Fiscal Theory of the Price Level"* → `fiscal`. For *"By force
  of habit"* → `force`. For *"A simple model for study of the
  determination…"* → `simple`.
- Case-fold diacritics: "Fernández" → `fernandez`; "Lengwiler" stays
  `lengwiler`; "Schmitt-Grohé" → `schmitt` (first author's surname
  only, no hyphen).

### Year collisions

When two entries share the same `<author><year>` prefix but different
topics, append a lowercase letter suffix before the keyword:

```
cochrane2009asset      # Asset pricing: Revised edition
cochrane2001long       # Long-term debt and optimal policy…
cochrane2005bond       # Bond risk premia (with Piazzesi)
```

The keyword itself usually disambiguates; the letter-suffix is a
fallback used only when two entries would otherwise collide on every
field:

```
cochrane2023fiscal     # The Fiscal Theory of the Price Level (book)
cochrane2023fiscala    # (hypothetical) a 2023 Cochrane paper also starting "Fiscal…"
```

Prefer changing the keyword over adding a letter where possible.

### Multi-author entries

The key uses the **first author's surname only**, regardless of how
many co-authors. `bansal2004risks` is Bansal & Yaron;
`bansal2010long` is Bansal, Kiku & Yaron; `fernandez2015fiscal` is
Fernández-Villaverde, Guerrón-Quintana, Kuester & Rubio-Ramírez.

Do not encode co-author initials or "et al" suffixes into the key.

### "Jr", "Sr", "von", "de", "van der"

Particles and suffixes do not enter the key. "Lucas Jr, Robert E" →
`lucas1978asset`. "de la Fuente" → `delafuente` (spaces collapsed,
particle kept). "von Neumann" → `vonneumann`. Do not pick up "Jr"
as part of the surname.

---

## 4. Entry types and required fields

`master.bib` uses standard BibTeX entry types. apacite accepts the
full set; the ones that occur in macro research are:

### `@article` — journal paper

```bibtex
@article{cochrane2005bond,
  title={Bond risk premia},
  author={Cochrane, John H and Piazzesi, Monika},
  journal={American Economic Review},
  volume={95},
  number={1},
  pages={138--160},
  year={2005},
  publisher={American Economic Association}
}
```

Required: `title`, `author`, `journal`, `year`.
Strongly preferred: `volume`, `number`, `pages`, `publisher`.
Optional: `doi`, `url` (apacite renders `doi` if present; prefer it
over `url`).

### `@book` — monograph

```bibtex
@book{cochrane2023fiscal,
  title={The Fiscal Theory of the Price Level},
  author={Cochrane, John H},
  year={2023},
  publisher={Princeton University Press}
}
```

Required: `title`, `author`, `year`, `publisher`.
Optional: `edition`, `address`, `isbn`.

### `@incollection` — chapter in an edited volume

```bibtex
@incollection{gertler2010financial,
  title={Financial intermediation and credit policy in business cycle analysis},
  author={Gertler, Mark and Kiyotaki, Nobuhiro},
  booktitle={Handbook of monetary economics},
  volume={3},
  pages={547--599},
  year={2010},
  publisher={Elsevier}
}
```

Required: `title`, `author`, `booktitle`, `year`, `publisher`.
Strongly preferred: `pages`, `editor`, `volume`.

### `@inproceedings` — conference paper

```bibtex
@inproceedings{davig2006endogenous,
  title={Endogenous monetary policy regime change [with comments]},
  author={Davig, Troy and Leeper, Eric M and Clarida, Richard H and Lindé, Jesper},
  booktitle={NBER international seminar on macroeconomics},
  volume={2006},
  number={1},
  pages={345--391},
  year={2006},
  organization={The University of Chicago Press Chicago}
}
```

### `@techreport` — working paper / NBER / central-bank WP

```bibtex
@techreport{werning2011managing,
  title={Managing a liquidity trap: Monetary and fiscal policy},
  author={Werning, Ivan},
  year={2011},
  institution={National Bureau of Economic Research}
}
```

Required: `title`, `author`, `year`, `institution`.
Strongly preferred: `number` (report number).

### `@misc` — SSRN, mimeo, draft, slides

```bibtex
@misc{woodford2001fiscal,
  title={Fiscal requirements for price stability},
  author={Woodford, Michael},
  year={2001},
  publisher={National Bureau of Economic Research Cambridge}
}
```

`@misc` is the catch-all. Prefer a more specific type when the source
has one.

### `@unpublished` — circulated draft not yet deposited

Reserved for circulating drafts to co-authors before SSRN
upload. Use sparingly.

### Fields never to add

- `abstract={...}` — bloats `master.bib`, lives in the Layer-1
  extract instead.
- `keywords={...}` — same.
- `month={...}` — apacite does not render month in the default style;
  adding it is harmless but clutters diffs.
- `file={...}` (Zotero/Mendeley artifact pointing at a local PDF
  path) — strip on ingest.

---

## 5. Diacritics, accents, non-ASCII

Author names with diacritics are preserved using BibTeX escape
sequences in the `author` field:

```bibtex
author={Fern{\'a}ndez-Villaverde, Jes{\'u}s and Guerr{\'o}n-Quintana, Pablo
        and Kuester, Keith and Rubio-Ram{\'\i}rez, Juan}
```

Common escapes:

| Character | BibTeX form |
|---|---|
| á | `{\'a}` |
| é | `{\'e}` |
| í | `{\'\i}`  *(dotless i + acute)* |
| ó | `{\'o}` |
| ú | `{\'u}` |
| ñ | `{\~n}` |
| ü | `{\"u}` |
| ç | `{\c c}` |
| ø | `{\o}` |
| ß | `{\ss}` |

The key itself remains ASCII (§3): `fernandez2015fiscal`, not
`fernández2015fiscal`. Archivist's ingest pass normalises on append.

---

## 6. Title capitalisation

apacite downcases titles per APA style by default. To **preserve
proper-noun capitalisation** (country names, model names, person
names), wrap the protected word in braces:

```bibtex
title={Monetary policy rules and macroeconomic stability in the {U}nited {S}tates},
title={A framework for {geoeconomics}},
title={The {N}eo-{F}isher effect: Econometric evidence from empirical and optimizing models},
```

Rule of thumb: brace-protect anything that would be wrong when
rendered as lowercase.

Do NOT brace-protect the entire title. apacite's style is to
downcase; fighting it with `title={{...}}` produces inconsistent
bibliographies.

---

## 7. apacite command cheatsheet

The vault's bibstyle is `apacite`, declared by `workingpaper.cls`.
Do not override per-paper. apacite ships a family of cite commands;
use the one that reads correctly in prose.

| Command | Renders as | Use when |
|---|---|---|
| `\cite{key}` | `(Cochrane, 2023)` | Citation at the end of a claim. Default choice. |
| `\citeA{key}` | `Cochrane (2023)` | Author is the subject of the sentence. |
| `\citeNP{key}` | `Cochrane 2023` | No parens — inside another parenthetical. |
| `\citeauthor{key}` | `Cochrane` | Author only; year irrelevant. |
| `\citeyear{key}` | `(2023)` | Year in parens; author already named. |
| `\citeyearNP{key}` | `2023` | Year only. |
| `\shortcite{key}` | `(Cochrane, 2023)` | Identical to `\cite` in apacite; do not use — write `\cite`. |
| `\nocite{key}` | *(no render)* | Force `.bbl` entry without cite. Use sparingly. |
| `\nocite{*}` | *(no render)* | Include every `master.bib` entry. Prohibited. |

### Usage examples from running prose

```latex
% The claim frames an external result.
The risk-free rate puzzle \cite{weil1989equity} compounds the equity
premium anomaly.

% The author is the subject of the sentence.
\citeA{cochrane2023fiscal} formalises the government budget identity
as an asset-pricing equation for nominal debt.

% Nested in an existing parenthetical.
(see \citeNP{hansen1991implications} for the SDF bound).

% Author-only; the year has already been established.
The original \citeauthor{lucas1978asset} tree economy assumes a
representative consumer.

% Year-only; the author appears in the prose.
Mehra and Prescott \citeyear{mehra1985equity} document the puzzle.
```

### Multi-cite

Separate keys with commas. apacite renders them alphabetically by
author, chronologically within author:

```latex
\cite{cochrane2009asset,hansen1991implications,lucas1978asset}
```

renders as

> (Cochrane, 2009; Hansen & Jagannathan, 1991; Lucas, 1978)

No spaces around the commas inside `\cite{...}`. No manual author
reordering — apacite handles it.

### Prenote / postnote

```latex
\cite[ch.~3]{cochrane2023fiscal}        % (Cochrane, 2023, ch. 3)
\cite[see][p.~42]{cochrane2023fiscal}   % (see Cochrane, 2023, p. 42)
```

Use for page anchors when quoting verbatim or when the claim cites a
specific theorem in a long book. Prefer page anchors for anything
load-bearing.

---

## 8. Caption-local cite protection

Inside `\caption{...}` (tables and figures), `\cite{...}` must be
wrapped in `\protect`:

```latex
\caption{Annualised moments, U.S.\ 1889--1978 \protect\cite{mehra1985equity}.}
```

Why: `\caption`'s argument is processed twice (once for the floating
caption, once for the list-of-figures / list-of-tables entry).
Without `\protect`, apacite's `\cite` expands the first time and
fails the second. The symptom is a compile error of the form
`Argument of \@citex has an extra }`.

This applies to `\caption` specifically. `\footnote{... \cite{...}}`
does not need `\protect` in modern LaTeX. Section headings
(`\section{...}`) do not need it either (apacite is robust to
`\section` expansion).

Rule: if a cite appears in a caption, wrap it in `\protect`. Every
other context is fine without.

---

## 9. Missing citation — stop-the-line workflow

The Writer hits a missing citation during `draft` or `revise` when:

- A Theorist note cites a paper whose key is not in `master.bib`.
- A Critic argument thread references a source not yet ingested.
- [RESEARCHER]'s handoff prompt names a paper by author + year that has no
  ingested entry.

**Writer response: stop the draft. Do NOT fabricate.**

Specific steps:

1. Stop translating that paragraph. Leave a placeholder comment so
   the resumption point is obvious:

   ```latex
   % TODO[ingest]: Schmitt-Grohé & Uribe 2007, Optimal simple and
   % implementable monetary and fiscal rules — cite key unknown, pending
   % Archivist ingest.
   ```

2. Return a response packet (per `handoff-format.md`) with:

   ```yaml
   status: blocked
   suggested_handoff: "Archivist — ingest Schmitt-Grohé & Uribe 2007,
   Optimal simple and implementable monetary and fiscal rules; missing
   from master.bib. Resume draft at §3 paragraph 2."
   ```

   Name the paper with enough specificity that Archivist does not
   need to guess (author, year, title if known, venue if known).

3. PM routes to Archivist. Archivist locates or fetches the PDF,
   drops it in `library/pdf/`, produces `library/extracts/<slug>.md`,
   and appends the entry to `master.bib`.

4. PM re-dispatches the `draft` / `revise` to the Writer (fresh
   session or continued) with the resumption point named.

The stop-the-line is non-negotiable. A fabricated BibTeX entry is
**worse than a failing compile**: the compile fails loudly and gets
fixed; a fabricated entry compiles, ships, and gets reused by a
sibling paper before anyone notices the author's middle initial is
wrong or the volume number is invented.

### Worked example of the prohibited path

```latex
% DO NOT DO THIS.
% Anywhere in the paper:
\cite{fakesource2020}
% ...at the end of main.tex:
\begin{thebibliography}{99}
\bibitem{fakesource2020} Made-Up Author (2020), "Plausible Title,"
Plausible Journal, 1(1), 1-20.
\end{thebibliography}
```

Both the inline `\bibitem` and the key that never makes it to
`master.bib` are forbidden. The Writer refuses both.

---

## 10. Archivist ingest protocol (Writer-facing slice)

Full ingestion protocol lives in `store-schema.md` and the
Archivist's skill. The Writer's interface to ingest is minimal:

**When the Writer triggers an ingest:**
- Missing citation during `draft` / `revise` (§9).

**What Archivist produces:**
- `store/library/pdf/<slug>.pdf` — the source PDF.
- `store/library/extracts/<slug>.md` — the extract card.
- An append to `store/papers/latex/bib/master.bib` with the new entry.
- Links added to the catalog and any relevant `[[wikilinks]]`.

**What the Writer does when the `draft` resumes:**
- The entry is now in `master.bib`. Check the key matches §3.
- Remove the `TODO[ingest]` placeholder.
- Write the cite normally: `\cite{<new-key>}`.
- Compile proceeds.

The Writer never appends to `master.bib` during a `draft` or
`revise`. The ingest workflow is single-agent (Archivist) for the
exact reason in §1: provenance and consistency.

---

## 11. Maintain-stack: bib-entry edits

A `maintain-stack` dispatch against `master.bib` happens when:

- A bulk field update is needed (e.g., backfilling DOIs after a
  CrossRef pass).
- Duplicate entries must be merged (two entries for the same paper
  with different keys — always a sign of earlier inconsistency).
- Entry formatting must be normalised (e.g., ensuring every
  `@article` has `volume` + `number` + `pages`).
- The file has grown enough that sorting helps human readability
  (apacite does not care about bib-file order, but humans do when
  eyeballing diffs).

Writer rules for bib maintain-stack edits:

1. **Preserve every existing key.** Renaming a key breaks every
   paper that cites it. If a key must change (e.g., from
   `cochrane23` to `cochrane2023fiscal`), the rename is a
   multi-paper cascade that the Writer performs across every
   `store/papers/<slug>/main.tex` in one dispatch, noted in the
   response packet.
2. **No silent field changes.** If the author's middle initial was
   wrong in the original entry, the correction is fine — and also
   gets noted in the CHANGELOG with "corrected author field per
   source PDF".
3. **DOI normalisation.** Prefer plain `doi={10.xxxx/yyyy}` (no URL
   prefix). apacite auto-hyperlinks when hyperref is loaded.
4. **Author-field normalisation.** Format is `Last, First Middle
   and Last, First Middle and …`. apacite parses `and`-separated
   lists; do not use commas as author separators.
5. **Regression compile.** After any bib edit, recompile one paper
   that cites the edited entry to confirm the `.bbl` still renders.
   Log in the response packet.

Every bib edit gets a CHANGELOG entry in `store/papers/latex/CHANGELOG.md`:

```
2026-04-22  maintain-stack  master.bib
  Normalised 14 author fields (comma → `and` separator).
  Merged duplicate {cochrane23asset, cochrane2009asset} → {cochrane2009asset}.
  Regression: test-writer-showcase recompiled clean.
```

---

## 12. Prohibited patterns

Summarising rules that appear throughout this doc in one list:

1. **No inline `\bibitem`.** No `\begin{thebibliography}` in any
   `main.tex`. The only bibliography mechanism is
   `\bibliography{../latex/bib/master}` + bibtex.
2. **No sidecar `.bib` files.** Not per-paper, not per-author, not
   "temporary". `master.bib` is the only bib file.
3. **No fabricated entries.** A citation whose key is not in
   `master.bib` is a stop-the-line event (§9).
4. **No `\nocite{*}`.** The bibliography lists only what the paper
   actually cites. Padding the references section is an academic-
   integrity tell.
5. **No `\newcommand{\mycite}{...}`-style cite wrappers.** Use
   apacite commands directly; paper-local cite macros break the
   grep-for-citations pass that Archivist's G-scan depends on.
6. **No `\href` to external papers.** Bibliographic references go
   through `\cite`. `\href` is for in-paper cross-links (website,
   data repo).
7. **No manual numeric citations** (`[1]`, `[2]`, …). apacite is
   author-year; the numeric alternative is biblatex+biber, which
   the vault deliberately does not use (see
   `latex-stack-layout.md` §16).

---

## 13. Quick reference

| Task | Command |
|---|---|
| Cite one paper, parenthetical | `\cite{key}` |
| Cite one paper, in-text author | `\citeA{key}` |
| Cite inside a `\caption{…}` | `\protect\cite{key}` |
| Cite with page anchor | `\cite[p.~42]{key}` |
| Cite multiple (alphabetical auto) | `\cite{keyA,keyB,keyC}` |
| Cite inside an existing parenthetical | `\citeNP{key}` |
| Author only | `\citeauthor{key}` |
| Year only (parens) | `\citeyear{key}` |
| Missing key | **Stop. Recommend Archivist ingest.** |
| Append to bib during draft | **Refuse.** Only via Archivist or maintain-stack. |

### Writer's decision tree on a citation need

```
Is the key in master.bib?
├─ Yes. Pick the apacite command that reads best (§7) and write it.
│  Is the cite inside \caption{...}? Wrap in \protect.
└─ No. Stop the draft. Return suggested_handoff = "Archivist — ingest
   <author><year><title>; missing from master.bib." Resume after PM
   re-dispatch.
```
