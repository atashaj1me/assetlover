---
id: claim-macrofin-canonical-sdf-form
type: claim
created: 2026-04-22
updated: 2026-04-22
status: draft
sourced_from: [[note-cochrane-2017-macro-finance]]
tags: [sdf, macro-finance, asset-pricing, canonical-form]
links:
  upstream:
    - "[[note-cochrane-2017-macro-finance]]"
    - "[[ext-cochrane-2017-macro-finance]]"
  downstream: []
---

## Statement

Every macro-finance model that successfully matches the equity premium,
the risk-free rate, and the time-variation of returns under
representative-agent pricing can be written with a stochastic discount
factor of the form

```
M_{t+1} = β · ( C_{t+1} / C_t )^{-γ} · note-local-Y_{t+1}
```

where `β ∈ (0, 1)` is a subjective discount factor, `γ ≥ 0` is a
curvature parameter, and `note-local-Y_{t+1}` is a strictly positive
model-class-specific *recession-related state variable* whose
conditional density moves systematically with the business cycle.
Different model classes instantiate `note-local-Y` differently:

| Model class | `note-local-Y_{t+1}` |
|---|---|
| Habit (Campbell–Cochrane 1999) | `(note-local-S_{t+1} / note-local-S_t)^{-γ}` with surplus ratio `note-local-S = (C - note-local-X^{hab})/C` |
| Long-run risks (Bansal–Yaron) | function of expected-growth and consumption-volatility state |
| Rare disasters (Barro, Gabaix) | disaster-intensity indicator |
| Recursive utility (Epstein–Zin) | function of continuation-value/consumption ratio |
| Idiosyncratic risk (Constantinides–Duffie) | cross-sectional dispersion term |
| Heterogeneous preferences (Gârleanu–Panageas) | wealth-share of risk-tolerant agent |
| Intermediary pricing (He–Krishnamurthy, Brunnermeier–Sannikov) | intermediary net worth / wealth |
| Probability distortions (Hansen–Sargent, §2.7–2.8) | density ratio of distorted to rational probability |

All instances share the same functional role: they introduce an extra
source of conditional variation into `M` that is negatively correlated
with asset payoffs in recessions, generating time-varying risk premia
without requiring implausibly large `γ`.

## Restatement in canonical notation

`note-local-Y_{t+1}` is the placeholder for the canon-extension symbol
`𝒴_{t+1}` currently under [RESEARCHER] ratification (see
[[note-cochrane-2017-macro-finance]] Next steps §
notation-canon-extension-proposal). Until ratified, claims and
derivations downstream must use `note-local-Y` verbatim.

## Source anchors

- [[ext-cochrane-2017-macro-finance]] p. 948: "Many of the apparently
  diverse ideas of macro-finance ... have about the same form. There
  is an extra, recession-related state variable, `Y`, so the discount
  factor is modified to `M_{t+1} = β (C_{t+1}/C_t)^{-γ} Y_{t+1}`."
- [[ext-cochrane-2017-macro-finance]] p. 982 (repeated in concluding
  §5): "Many of the apparently diverse ideas of macro-finance that
  account for these facts have about the same form."
- Individual instantiations: habit p. 952, long-run risks §2.2, rare
  disasters §2.4, recursive §2.3, idiosyncratic §2.5, heterogeneous
  §2.6, intermediary §2.9, distortions §2.7–2.8.

## Scope and precondition

Holds under:
- representative-agent pricing (or aggregation of heterogeneous agents
  onto a pricing kernel),
- time-separable utility with a CRRA-like kernel component (the
  `(C'/C)^{-γ}` factor).

The claim's strength depends on the *sense* of "successfully matches":
Cochrane defends it as a descriptive unification, not as a theorem.
The unification is tight for habit, long-run risks, rare disasters,
and recursive utility; it is looser (but still defensible per
Cochrane's own §2.9, p. 972) for intermediary asset pricing, which
operates on a heterogeneous-agent structure the representative-agent
formalism subsumes only under aggregation assumptions.

## Role in macro-finance

This claim is the **unifying lemma** of the survey. Every chapter in
Cochrane (2017) §2 is an instance; the survey's normative § 4 thesis
(recessions-are-risk-premium phenomena — see
[[claim-recessions-are-risk-premium-phenomena]]) follows only if this
canonical form is the right frame for thinking about business-cycle
variation in asset prices.

## Role in current project

Any fiscal-theory valuation equation `B_t/P_t = E_t Σ M_{t,t+j} s_{t+j}`
uses some `M` as its discount factor. Using a constant-`M` approximation
throws away exactly the mechanism Cochrane argues dominates business-cycle
variation. Using the canonical macro-finance form requires specifying an
instantiation of `note-local-Y`. The natural first choice is habit (see
[[claim-habit-augmented-sdf]]); other candidates (long-run risk, rare
disasters, intermediaries) remain open.

## Known open issues

- **Claim strength.** "Every successful model can be written this
  way" is a descriptive unification, not a theorem. A careful Critic
  (L1 standard, L2 if this claim ever becomes load-bearing for a
  paper) should:
  - Probe whether intermediary-pricing models genuinely aggregate to
    a rep-agent kernel or only approximately.
  - Check whether behavioral / misperception classes (§2.10) fit the
    mould or escape it.
- **`note-local-Y` is abstract.** Any derivation that cites this
  claim must ground out in a specific instantiation before yielding a
  measurable prediction.
- **Notation canon.** Four of the symbols in this claim body
  (`note-local-Y`, `note-local-S`, `note-local-X^{hab}`,
  `note-local-S^{hab}`) carry `note-local-*` placeholders pending
  canon ratification.
- **Status trajectory.** `proposed` → `derived` is blocked: this is a
  unification claim, not an equation to be derived. A Mathematician
  could *reproduce* the habit instantiation (`note-local-Y =
  (S'/S)^{-γ}` from the Campbell–Cochrane FOC) as a derivation, which
  partially supports this claim by existence of a first instance; the
  full unification claim, however, will rest on a Critic-cleared
  narrative argument rather than a single derivation.

## Triggered follow-ups

- Mathematician: derive the habit instantiation `M = β(C'/C)^{-γ}
  (S'/S)^{-γ}` from the Campbell–Cochrane FOC on `u(C-X^{hab})` — see
  [[claim-habit-augmented-sdf]]. (Partial support for this claim.)
- Critic: standard-referee review when this claim first ships as
  upstream of a paper-bound claim. L2 triggered only if a paper's
  load-bearing thesis rests directly on this unification.
- Theorist (self): when new papers enter the vault, verify each fits
  the canonical form OR flag it as an exception and update this claim.
- Tutor: include in note-comprehension quiz for
  [[note-cochrane-2017-macro-finance]].
