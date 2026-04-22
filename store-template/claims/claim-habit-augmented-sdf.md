---
id: claim-habit-augmented-sdf
type: claim
created: 2026-04-22
updated: 2026-04-22
status: draft
sourced_from: [[note-cochrane-2017-macro-finance]]
tags: [sdf, habits, macro-finance, campbell-cochrane, asset-pricing]
links:
  upstream:
    - "[[note-cochrane-2017-macro-finance]]"
    - "[[ext-cochrane-2017-macro-finance]]"
    - "[[claim-macrofin-canonical-sdf-form]]"
  downstream: []
---

## Statement

Under Campbell–Cochrane (1999) external habit preferences with period
utility

```
u(C_t) = ( C_t - note-local-X^{hab}_t )^{1-γ} / ( 1 - γ )
```

and a slow-moving external habit `note-local-X^{hab}_t` that evolves
approximately as

```
note-local-X^{hab}_t ≈ note-local-φ^{hab} · note-local-X^{hab}_{t-1}
                       + note-local-λ^{hab} · C_t,
```

the representative-agent stochastic discount factor takes the form

```
M_{t+1} = β · ( C_{t+1} / C_t )^{-γ} · ( note-local-S_{t+1}
                                         / note-local-S_t )^{-γ}
```

where `note-local-S_t ≡ ( C_t - note-local-X^{hab}_t ) / C_t` is the
surplus consumption ratio. This is the habit instantiation of the
canonical macro-finance form `M = β (C'/C)^{-γ} note-local-Y` (see
[[claim-macrofin-canonical-sdf-form]]) with `note-local-Y =
(note-local-S'/note-local-S)^{-γ}`.

Equivalently, the local relative risk aversion in the habit model is

```
- C · u''(C) / u'(C) = γ · C / ( C - note-local-X^{hab} )
                     = γ / note-local-S,
```

which rises sharply as consumption approaches habit in recessions —
the mechanism that generates time-varying risk premia.

## Restatement in canonical notation

Four `note-local-*` placeholders pending canon ratification:
`note-local-X^{hab}` (habit / subsistence), `note-local-S` (surplus
ratio), `note-local-φ^{hab}`, `note-local-λ^{hab}`. See
[[note-cochrane-2017-macro-finance]] Next steps for the full
proposal packet.

## Source anchors

- [[ext-cochrane-2017-macro-finance]] p. 949 — habit utility form
  `u(C) = (C − X)^{1−γ} / (1 − γ)` and local risk aversion `γ/S`.
- [[ext-cochrane-2017-macro-finance]] p. 950 — approximate habit
  accumulation `X_t ≈ φ X_{t-1} + λ C_t`.
- [[ext-cochrane-2017-macro-finance]] p. 951 — continuous-time
  risk-free-rate identity (Eq. 3) implied by this SDF.
- [[ext-cochrane-2017-macro-finance]] p. 952 — the SDF itself,
  `M = e^{-δ} (C'/C)^{-γ} (S'/S)^{-γ}`.
- [[ext-cochrane-2017-macro-finance]] p. 982 — Cochrane identifies
  habits as his preferred macro-finance instantiation.

## Scope and precondition

Holds under:
- Campbell–Cochrane (1999) calibration: external habit (the
  representative agent does not internalize its effect on
  `note-local-X^{hab}`), `note-local-X^{hab}` slow-moving relative to
  `C`, `note-local-S` restricted to `(0, 1]` via the sensitivity
  function `λ(S)`. The exact Campbell–Cochrane `λ(S)` specification
  is not reproduced in Cochrane (2017) §2.1; a full statement is in
  Campbell & Cochrane (1999) *JPE* — ingest when available.
- Representative-agent rational-expectations pricing.
- Time-separable CRRA kernel over `C − note-local-X^{hab}`.

The linear habit accumulation `X_t ≈ φ X_{t-1} + λ C_t` is an
**approximation** (Cochrane's phrasing, p. 950). The actual
Campbell–Cochrane specification is log-nonlinear in the surplus
sensitivity function; this claim's statement matches the
survey-level characterization, not the full CC-1999 model. A
derivation that cites this claim should either adopt the linear
approximation explicitly or instantiate the full CC-1999 surplus
dynamics.

## Role in macro-finance

Instantiates [[claim-macrofin-canonical-sdf-form]] with its most
tractable, empirically grounded `note-local-Y`. Key empirical
advantage: `note-local-S_t` is measurable from consumption data alone
(given a calibrated `note-local-φ^{hab}, note-local-λ^{hab}`), so the
SDF is implementable without latent-state filtering of the kind
long-run-risk models require.

## Research hook

Candidate SDF closure for any fiscal-theory model that uses the full
macro-finance discount factor rather than the risk-free approximation.
Pair the FTPL valuation equation `B_t/P_t = E_t Σ_j M_{t,t+j} s_{t+j}`
with this SDF and derive the modified transversality condition under
`γ / note-local-S`-augmented marginal utility.
See [[note-cochrane-2017-macro-finance]] §Research hooks.

## Known open issues

- **Linear habit approximation vs. CC-1999 log-nonlinear
  specification.** The Campbell–Cochrane JPE 1999 paper is not yet
  ingested. When it lands, this claim should be refined to
  distinguish the survey-level linear approximation from the full
  log-nonlinear `λ(S)` dynamics.
- **Positivity of `note-local-S`.** `note-local-S ∈ (0, 1]` is
  required for utility to be well-defined. Campbell–Cochrane enforce
  this with a specific sensitivity function; the survey-level
  statement above does not. A Mathematician derivation must address
  this.
- **External habit assumption.** The representative agent does not
  internalize its effect on `note-local-X^{hab}`. Relaxing this to
  internal habit changes the FOC materially. The claim as stated is
  the external version.
- **Status trajectory.** `proposed` → `derived` requires a
  Mathematician step-by-step: marginal-utility derivative of
  `u(C − note-local-X^{hab})` in the external-habit case, substitute
  into the Euler equation, simplify to
  `M = β (C'/C)^{-γ} (S'/S)^{-γ}`. Straightforward; P2 priority.

## Dependencies

- Upstream: [[claim-macrofin-canonical-sdf-form]] (this claim is its
  first instantiation), [[claim-sdf-pricing-identity]] (via the
  pricing-identity chain any SDF claim rests on).

## Triggered follow-ups

- Mathematician: derive `M = β(C'/C)^{-γ}(S'/S)^{-γ}` from
  `u(C - X^{hab})` external-habit FOC. Audit the sign, the
  `(1-γ)` cancellation, and explicit state of the external-habit
  assumption (A1 in the audit list). P2.
- Mathematician: once the SDF is in place, derive the habit-model
  continuous-time interest-rate identity (Eq. 3 on p. 951) and
  identify the parameter region in which the quadratic precautionary
  term offsets the linear intertemporal-substitution term. (Candidate
  `claim-habit-precautionary-offset` in [[note-cochrane-2017-macro-finance]]
  Key idea #5.)
- Archivist: ingest Campbell & Cochrane (1999) JPE when PDF
  available. Re-link this claim after.
- Critic: standard review after Mathematician's derivation lands.
- Tutor: include in note-comprehension quiz.
