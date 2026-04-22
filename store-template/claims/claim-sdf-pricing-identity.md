---
id: claim-sdf-pricing-identity
type: claim
created: 2026-04-22
updated: 2026-04-22
status: draft
sourced_from: [[note-cochrane-2017-macro-finance]]
tags: [sdf, asset-pricing, macro-finance, pricing-identity]
links:
  upstream:
    - "[[note-cochrane-2017-macro-finance]]"
    - "[[ext-cochrane-2017-macro-finance]]"
  downstream: []
---

## Statement

In any frictionless economy with no-arbitrage and rational-expectations
equilibrium, there exists a strictly positive stochastic discount factor
`M_{t+1}` such that the Euler equation

```
E_t [ M_{t+1} · R^e_{t+1} ] = 0
```

holds for every excess return `R^e_{t+1}` (any traded payoff that costs
zero at `t` and pays `R^e_{t+1}` at `t+1`). Equivalently, for any gross
return `R_{t+1}`, `E_t[M_{t+1} R_{t+1}] = 1`; the risk-free rate
satisfies `R^f_t = 1 / E_t(M_{t+1})`.

## Restatement in canonical notation

Canonical symbols apply directly — no translation needed. `M_{t+1}` is
the SDF (= growth rate of marginal utility under CRRA preferences,
`M_{t+1} = e^{-δ}(C_{t+1}/C_t)^{-γ}` in the baseline), `R^e_{t+1}` is an
excess return, `E_t` is conditional expectation given information at
`t`.

## Source anchors

- [[ext-cochrane-2017-macro-finance]] p. 946: "Any expected excess
  return `E(R^e)` equals the covariance of the return with a
  'discount factor' or 'marginal utility growth' `M`: ... `0 = E(M
  R^e)`."
- Cochrane's own *Asset Pricing* (not yet in vault) derives this from
  no-arbitrage + complete-markets OR from the representative-agent
  Euler equation. This claim's upstream in the vault is
  [[ext-cochrane-2017-macro-finance]] only; the derivation is a
  textbook result and will be owned by the Mathematician when promoted
  to `derived`.

## Scope and precondition

Holds under:
- frictionless markets (no transactions costs, no short-sale
  constraints on `R^e`),
- no-arbitrage,
- `R^e_{t+1}` is an *excess* return (payoff of a zero-cost portfolio);
  the sign convention matters.

The claim does NOT assume:
- a specific utility function (any strictly increasing concave `u`
  delivers *some* `M`),
- market completeness (incomplete markets admit multiple `M`; the
  identity holds for *some* positive `M`),
- representative-agent economy (holds in heterogeneous-agent settings
  under aggregation conditions).

## Role in macro-finance

Load-bearing identity for the entire survey. Every model class Cochrane
(2017) reviews is an attempt to *specify* `M_{t+1}` in a way that
matches both the pricing identity and the observed moments of returns
(equity premium, risk-free rate, volatility). See
[[claim-macrofin-canonical-sdf-form]] for the common functional form
that every surveyed model fills in.

## Known open issues

- **Positivity.** No-arbitrage requires `M > 0` almost surely.
  Survey-level presentation elides this; a Mathematician derivation
  should state it explicitly.
- **Conditional information set.** `E_t` is the agent's information
  set; under rational expectations this is the econometrician's, under
  adaptive-expectations or ambiguity variants it is not. Cochrane
  (2017) stays in rational-expectations; claims downstream that loosen
  this (§2.7 ambiguity, §2.8 distortions) should cite a different
  parent claim.
- **Status trajectory.** `proposed` → `derived` requires a
  Mathematician derivation from no-arbitrage + representative-agent
  Euler. No current dependency blocks that derivation from starting.

## Triggered follow-ups

- Mathematician: derive from no-arbitrage + rep-agent Euler; audit
  sign convention on `R^e`; promote to `derived`. (Priority p2 — not
  on the [PROJECT] critical path until a paper cites this claim.)
- Tutor: include in note-comprehension quiz for
  [[note-cochrane-2017-macro-finance]].
