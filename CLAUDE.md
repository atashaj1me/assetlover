# AssetLover — New Project Setup

This is a new AssetLover research project. Before taking any other action,
ask the researcher the following questions **one block at a time** and wait
for their answer before moving to the next:

---

**Q1 — Research question**
What is the central question or hypothesis you are investigating?

**Q2 — Sub-field and theoretical lens**
What is your primary sub-field and theoretical lens?
*(e.g. DSGE / FTPL / growth theory / IO / development / asset pricing)*
This determines which notation canon slot (§III of `store/notes/notation-canon.md`) to pre-populate.

**Q3 — Author and affiliation**
What is your name and institutional affiliation?
*(Used in LaTeX paper templates — `\author{...}` in every paper you draft)*

**Q4 — Seed papers**
Are there specific papers you want to ingest first?
Drop PDFs into `store/library/pdf/` and name them here; the Archivist
will be dispatched immediately after setup.

**Q5 — Notation preferences**
Do you have existing symbol conventions that should be locked into
`store/notes/notation-canon.md` §III before synthesis begins?
*(e.g. "I use M for the SDF, not Λ" — write them down now so every
agent uses your conventions from day one)*

---

After the researcher answers all five questions, do the following:

1. **Write answers into this file** under a `## Project context` heading below.
2. **Update `store/notes/notation-canon.md` §III** with any confirmed
   notation from Q5.
3. **Create the first task block** in `store/pm/tasks.md` to ingest the
   seed papers from Q4 (if any were named).

---

## System reference

- **Vault root:** `./store`
- **Skills:** all 7 directories under `skills/` in the AssetLover repo
  (upload once to Claude; re-run `bash scripts/sync-protocols.sh` before re-uploading)
- **Notation canon:** `store/notes/notation-canon.md` — all agents load this on every call
- **Task ledger:** `store/pm/tasks.md` — append-only; PM is the sole dispatcher
- **LaTeX class for new papers:** `store/papers/latex/cls/assetlover.cls`
  (use `fulbright.cls` for Fulbright-formatted submissions)
- **Example artifacts:** `store/claims/`, `store/library/extracts/`, `store/notes/`
  contain a worked Cochrane (2017) macro-finance example showing correct file structure

---

## Project context

*(Fill in after setup conversation)*
