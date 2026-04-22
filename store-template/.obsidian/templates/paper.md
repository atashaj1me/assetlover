---
id: paper-<slug>
type: paper
created: {{date:YYYY-MM-DD}}
updated: {{date:YYYY-MM-DD}}
status: outline
authors: [[RESEARCHER]]
venue:
load_bearing_claims: []
tags: []
links:
  upstream: []
  downstream: []
---

## Title

<working title>

## Abstract (placeholder)

One paragraph, rewritten by Writer once sections stabilize.

## Contribution

One sentence — what does this paper give the literature that isn't already there?

## Structure (outline)

1. Introduction
2. Related work
3. Model setup — links to [[model-<slug>]]
4. Main result — cites [[claim-<slug>]]
5. Proof / derivation — cites [[deriv-<slug>]]
6. Robustness
7. Discussion
8. Conclusion

## Load-bearing claims

List each claim this paper's headline result depends on. Each must reach `status: accepted` before Writer can move this paper to `status: drafting`.

- [[claim-<slug>]] — role

## Open argument threads targeting cited material

- [[arg-<slug>]] — must close before `status: compiled`

## LaTeX build target

- Entry: `papers/<slug>/main.tex`
- Shared stack: `latex/cls/working-paper.cls`, `latex/bib/master.bib`, `latex/preamble/`

## Log

- {{date:YYYY-MM-DD}} — outline created.
