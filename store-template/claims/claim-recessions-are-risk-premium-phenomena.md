---
id: claim-recessions-are-risk-premium-phenomena
type: claim
created: 2026-04-22
updated: 2026-04-22
status: draft
sourced_from: [[note-cochrane-2017-macro-finance]]
tags: [macro-finance, risk-premium, business-cycle, nk-critique, load-bearing-candidate, [project]-hook]
links:
  upstream:
    - "[[note-cochrane-2017-macro-finance]]"
    - "[[ext-cochrane-2017-macro-finance]]"
  downstream: []
---

## Statement

Business-cycle fluctuations in aggregate consumption and investment
are primarily driven by time-varying risk premia and time-varying
risk-bearing capacity — equivalently, by time-varying precautionary
savings and by time-varying allocation of investment funds to riskier
versus less-risky projects — rather than by time-varying risk-free
(overnight, government) interest rates and associated intertemporal
substitution of present for future consumption.

Operational corollary: the New-Keynesian log-linearized Euler
equation

```
r_t = note-local-σ_{EIS} · E_t( c_{t+1} − c_t ) + ν^d_t
                                               (Cochrane 2017 Eq. 16)
```

misrepresents the dominant channel of consumption variation across
the business cycle. Its macroeconomic role in a neoclassical /
asset-market macro-finance framework should be superseded by the
precautionary-savings-augmented interest-rate equation

```
r dt = δ dt + γ · [ C / (C - note-local-X^{hab}) ] · E_t(dC/C)
             − ½ · γ(γ+1) · [ C / (C - note-local-X^{hab}) ]²
                           · σ²(dC/C)
                                               (Cochrane 2017 Eq. 17,
                                                = habit continuous-time
                                                  risk-free-rate identity)
```

or an analogous expression derived from an alternative instantiation
of [[claim-macrofin-canonical-sdf-form]].

## Restatement in canonical notation

`note-local-σ_{EIS}` is the canon-pending symbol for the inverse
elasticity of intertemporal substitution (proposal: canonical symbol
`ψ` for EIS itself; the coefficient in the NK Euler is `1/ψ`). See
[[note-cochrane-2017-macro-finance]] Next steps for the notation
canon extension proposal on this and three other symbols
(`note-local-X^{hab}`, `note-local-S`, `note-local-Y`).

## Source anchors

- [[ext-cochrane-2017-macro-finance]] p. 978 (direct quote): "The
  central lesson of macro-finance denies this approximation: Business
  cycle-related asset price fluctuations are all about variation in
  risk premiums. It follows, I think, that recessions are driven by
  varying risk premiums and risk aversion, by precautionary saving
  and by allocation of investment funds to riskier versus less risky
  projects, and not about varying risk-free (government overnight)
  interest rates and intertemporal substitution of present for future
  consumption."
- [[ext-cochrane-2017-macro-finance]] p. 979 (direct quote):
  "Macro-finance suggests that people consumed and invested less
  because they were scared to death — because of risk, risk aversion,
  high risk premiums, precautionary savings, not because of sudden
  thriftiness and a wrong level of the overnight federal funds rate."
- [[ext-cochrane-2017-macro-finance]] p. 979: Eq. 16 (NK Euler) vs.
  Eq. 17 (precautionary-augmented).
- [[ext-cochrane-2017-macro-finance]] p. 980 (direct quote): "The key
  to falling investment, then, is a mismatch between the riskiness of
  real corporate investment projects, and the higher risk aversion of
  savers."
- [[ext-cochrane-2017-macro-finance]] p. 981 (direct quote): "The
  integration of macroeconomics and finance does not have to
  introduce pervasive financial frictions or irrationality into
  macroeconomics. It is likely that the relatively frictionless
  approaches such as habits can be merged with standard
  representations of technology, pricing frictions and market
  structure to produce a relatively conventional macroeconomic model
  with time-varying risk aversion or risk-bearing capacity at its
  heart."

## Scope and precondition

Holds under:
- frictionless representative-agent / aggregable macro-finance
  framework — the survey's own scope,
- business-cycle frequency (the claim is about recession-to-expansion
  variation, not long-run growth),
- SDF pricing identity [[claim-sdf-pricing-identity]] and
  canonical-form generalization
  [[claim-macrofin-canonical-sdf-form]] as baselines.

The claim is **normative as well as descriptive**: it is an argument
about the right macroeconomic model, not just an empirical regularity.
Downstream load-bearing use (in an [PROJECT] paper, say) inherits this
dual character, which is why the claim is flagged
`load-bearing-candidate` and will trigger Critic L2 per
`critique-rigor.md` T1 whenever it is cited in a Layer-3 paper.

## Role in macro-finance

This is the **normative thesis of the survey**. §4 (pp. 977–982) is
the explicit statement; §2 (pp. 948–977) is the positive foundation
that makes it credible. If this claim is wrong, the entire case for
macro-finance as a replacement framing for the NK Euler collapses to
"macro-finance explains asset prices but not real activity," which is
the weaker, pre-1999 position Cochrane is arguing against.

## Research hook

**Primary motivation claim** for any project that uses the macro-finance
SDF over a constant / risk-free-rate-only discount factor. If recessions
are risk-premium events, then fiscal-theory valuation must also be a
risk-premium event:

- A government revenue component that co-moves with the business cycle
  is a risky cash flow.
- Discounting it with a canonical macro-finance SDF
  (see [[claim-macrofin-canonical-sdf-form]], [[claim-habit-augmented-sdf]])
  rather than a risk-free rate produces materially different price-level
  dynamics during recessions.

Load-bearing for any paper whose abstract / §1 argues the macro-finance
framing matters for fiscal-theory valuation. When such a paper enters
Writer's pipeline, Gate A of `phase-gates.md` triggers a Critic L2 review
on this claim (per `critique-rigor.md` T1).

## Known open issues

- **Normative vs. descriptive.** As stated, the claim mixes two
  moves: (a) describing the dominant variance driver of business
  cycles, and (b) prescribing model replacement. A Critic L2 review
  should insist these be separable — a defender could concede (a)
  while rejecting (b) on tractability grounds (NK Euler may be a
  useful approximation even if it misses the dominant channel).
- **"Primarily" is quantitative.** The claim's force depends on the
  *share* of business-cycle variance explained by risk premia. The
  survey cites no single decomposition; a Mathematician or empirical
  Critic is entitled to demand a specific decomposition target (e.g.
  "risk-premium variation explains ≥ X% of the cyclical variance in
  `c_t` and `i_t`"). The current claim is qualitative.
- **Notation-canon dependencies.** The Eq. 17 form embeds three
  `note-local-*` symbols (`note-local-X^{hab}`, implicitly
  `note-local-S`, and the `note-local-σ_{EIS}` appears in the
  superseded Eq. 16). Canon ratification affects readability but not
  the substance of the claim.
- **Status trajectory.** `proposed` → `derived` is not the right
  pathway; this is not a theorem but a narrative thesis. The right
  promotion path is `proposed` → `criticized` (via an L2 Critic
  review) → `accepted`. No Mathematician step required upstream; a
  Critic can open review immediately.

## Dependencies

- Upstream: [[claim-sdf-pricing-identity]] (pricing identity);
  [[claim-macrofin-canonical-sdf-form]] (the unifying SDF form that
  makes the "risk-premium" channel operationalizable);
  [[claim-habit-augmented-sdf]] (the specific model that generates
  Eq. 17).
- The claim cannot be accepted without all three upstream claims
  being at least `proposed`; it can be refined iteratively as those
  upstream claims move through their own status ladders.

## Triggered follow-ups

- Critic L2: scheduled when this claim is first cited in a Layer-3
  paper draft (per `critique-rigor.md` T1). Pre-emptive L1 review
  welcome — Theorist suggests one L1 critique thread opens now to
  park initial objections before Writer cites.
- Mathematician: no direct task. Indirect support via
  [[claim-habit-augmented-sdf]] derivation → Eq. 17 habit
  precautionary offset derivation.
- Theorist (self): when Cochrane (2023) *FTPL* book synthesizes into
  the vault, check whether Cochrane's FTPL argument takes this claim
  as input; if yes, this claim's provenance strengthens.
- Tutor: this is the highest-stakes comprehension target from the
  synthesis. Quiz question should test [RESEARCHER]'s ability to state the
  claim operationally AND to separate its descriptive from its
  normative content.
