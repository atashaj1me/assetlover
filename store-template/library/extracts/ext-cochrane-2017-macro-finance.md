---
id: ext-cochrane-2017-macro-finance
type: library-extract
source_pdf: ../pdf/Cochrane_Survey_17.pdf
authors: [Cochrane, John H.]
year: 2017
venue: Review of Finance 21(3), 945–985
doi_or_url: 10.1093/rof/rfx010
bibtex_key: cochrane2017macrofinance
tags: [macro-finance, asset-pricing, sdf, equity-premium, risk-premium, habits, consumption-based, time-varying-risk-aversion, business-cycle]
status: ingested
enrichment_state: shallow
created: 2026-04-21
updated: 2026-04-21
links:
  upstream: []
  downstream:
    - "[[note-cochrane-2017-macro-finance]]"
    - "[[claim-sdf-pricing-identity]]"
    - "[[claim-macrofin-canonical-sdf-form]]"
    - "[[claim-habit-augmented-sdf]]"
    - "[[claim-recessions-are-risk-premium-phenomena]]"
---

## Abstract (verbatim)

> "Macro-finance addresses the link between asset prices and economic fluctuations. Many models reflect the same rough idea: the market's ability to bear risk is greater in good times, and less in bad times. Models achieve this similar result by quite different mechanisms. I contrast their strengths and weaknesses. I highlight directions for future research, including additional facts to be matched, and limitations of the models that should prod future theoretical work. I describe how macro-finance models can fundamentally alter macroeconomics, by putting time-varying risk premiums and risk-bearing capacity at the center of recessions rather than variation in the interest rate and intertemporal substitution." — p. 945.

## Keywords

Macro-finance, Equity premium, Volatility. (Author-supplied, p. 945. JEL: G1, E1.)

## Key ideas (technical)

- SDF pricing identity as the spine of macro-finance: `0 = E(M_{t+1} R^e_{t+1})`, or equivalently `E(R^e_{t+1}) = -cov(M_{t+1}, R^e_{t+1})`; expected excess return reflects covariance of payoff with marginal utility — p. 946.
- Power-utility consumption-based SDF as the baseline: `M_{t+1} = e^{-δ} (C_{t+1}/C_t)^{-γ}`; delivers `E(R^e_{t+1}) = γ·cov(Δc_{t+1}, R^e_{t+1})`. Fails the equity-premium / risk-free-rate puzzle (Mehra–Prescott, Hansen–Jagannathan): `E(R^e)/σ(R^e) ≤ γ·σ(Δc)` implies γ must be very high given σ(Δc) ≈ 0.01–0.02 — p. 946.
- Canonical form of nearly all macro-finance SDFs: `M_{t+1} = β (C_{t+1}/C_t)^{-γ} Y_{t+1}`, where `Y_{t+1}` is an extra recession-related state variable; changes in its conditional density drive time-varying risk premia — pp. 948, 982.
- Return forecasting regression captures time-varying risk premia: `R^e_{t+1} = α + β y_t + ε_{t+1}` with `y_t` = p/d ratio, yield spread, etc.; `σ[E_t(R^e_{t+1})]` is comparable in magnitude to `E(R^e)` itself — p. 947.
- Habit model (Campbell–Cochrane 1999): `u(C) = (C - X)^{1-γ}/(1-γ)` with external, slow-moving habit `X_t ≈ φ X_{t-1} + λ C_t`; endogenous local risk aversion `-C·u″(C)/u′(C) = γ·C/(C-X) = γ/S`, where `S ≡ (C-X)/C` is the surplus consumption ratio — pp. 949–952.
- Precautionary-savings mechanism in continuous time (habit, Eq. 3): `r dt = δ dt + γ·[C/(C-X)]·E(dC/C) − ½·γ(γ+1)·[C/(C-X)]²·σ²(dC/C)`; with `γ/S ≈ 40`, the quadratic precautionary term dominates and offsets intertemporal-substitution movements, producing a near-constant risk-free rate — pp. 951, 979.
- Central thesis: recessions are driven by time-varying risk premia / risk aversion / risk-bearing capacity, not by risk-free-rate variation and intertemporal substitution; the NK Euler equation `r_t = σ·E_t(c_{t+1} − c_t) + ν^d_t` (Eq. 16) should be superseded by a precautionary-savings-augmented form (Eq. 17 = continuous-time habit) at the heart of business-cycle theory — pp. 978–981.

## Setup (technical)

- **Pricing relation.** `0 = E_t(M_{t+1} R^e_{t+1})` for any excess return `R^e`; equivalent continuous-time form exact — p. 946.
- **Representative-agent preferences (baseline).** `E_0 Σ β^t u(C_t)` with `u(C) = C^{1-γ}/(1-γ)`; extensions substitute `u(C-X)` (habits, §2.1), Epstein–Zin recursive utility (§2.3), or probability distortions (§2.8) — pp. 946, 949, 493 (§2.3 heading).
- **Market structure / frictions.** Survey framework treats markets as frictionless at the baseline; institutional-finance and heterogeneous-agent variants (§2.5, §2.6) relax this — (not stated as a single baseline).
- **Information structure.** Not declared uniformly; each model class in §2 specifies its own endowment / shock process.
- **Equilibrium concept.** (not stated at the survey level) — individual model sections invoke representative-agent rational-expectations equilibrium unless noted.
- **Calibration targets.** Equity premium 4–8%, annual market volatility ≈ 16%, annual aggregate consumption growth σ(Δc) ≈ 1–2%, Sharpe ratio 0.25–0.5 — p. 946.

## Notation cheat-sheet

| Symbol | Meaning (as in this paper) | First appears |
| ------ | -------------------------- | ------------- |
| `M_{t+1}` | Stochastic discount factor / growth of marginal utility | p. 946 |
| `R^e_{t+1}` | Excess return (difference between two asset returns) | p. 946 |
| `R^f_t` | Risk-free gross return; `R^f_t = 1/E_t(M_{t+1})` | p. 946 |
| `C_t` | Aggregate consumption | p. 946 |
| `Δc_{t+1}` | Log consumption growth | p. 946 |
| `γ` | Relative risk aversion (power-utility coefficient) | p. 946 |
| `δ` | Subjective time discount rate | p. 946 |
| `β` | Subjective discount factor (discrete time) | p. 948 |
| `Y_{t+1}` | Extra recession-related state variable modifying the SDF | p. 948 |
| `X_t` | Habit / subsistence level in habit model | p. 949 |
| `S_t` | Surplus consumption ratio `S ≡ (C-X)/C` | p. 951 |
| `φ, λ` | Habit-accumulation persistence and loading | p. 950 |
| `y_t` | Return-forecasting variable (p/d ratio, yield spread) | p. 947 |
| `σ(·)` | Standard deviation | p. 946 |
| `ν^d_t, d_t` | Preference / time-discount shocks in the NK Euler eq. | p. 979 |
| `σ` | Inverse EIS (context of Eq. 16) | p. 979 |

## Model fragments

```
[p. 946]  0 = E_t( M_{t+1} R^e_{t+1} )
```

```
[p. 946]  E( R^e_{t+1} ) = -cov( M_{t+1}, R^e_{t+1} )
```

```
[p. 946]  M_{t+1} = e^{-δ} ( C_{t+1} / C_t )^{-γ}          (baseline power-utility SDF)
          E( R^e_{t+1} ) = γ · cov( Δc_{t+1}, R^e_{t+1} )     (Eq. 1)
```

```
[p. 946]  Continuous-time risk-free-rate identity (power utility):
          r^f_t dt = δ dt + γ · E_t(dC/C) − ½·γ(γ+1)·σ²(dC/C)
```

```
[p. 946]  Hansen–Jagannathan bound (implied, power utility):
          |E(R^e)| / σ(R^e)  ≤  γ · σ(Δc_{t+1})
```

```
[p. 947]  Return-forecasting regression:
          R^e_{t+1} = α + β · y_t + ε_{t+1}              (Eq. 2)
```

```
[p. 948]  Common form of macro-finance SDFs:
          M_{t+1} = β · ( C_{t+1} / C_t )^{-γ} · Y_{t+1}
```

```
[p. 948]  Probability-distortion / marginal-utility equivalence (Euler):
          p_t · u'(C_t) = β · Σ_s  π_s(Y) · u'(C_{t+1,s}) · x_{t+1,s}
```

```
[p. 949]  Habit utility (Campbell–Cochrane):
          u(C) = ( C − X )^{1-γ} / ( 1 − γ )
          risk aversion: -C·u''(C)/u'(C) = γ · C/(C − X) = γ / S
```

```
[p. 950]  Habit accumulation (approximate, external):
          X_t  ≈  φ · X_{t-1} + λ · C_t
```

```
[p. 951]  Habit-model risk-free rate (Eq. 3):
          r dt = δ dt + γ·[C/(C−X)]·E_t(dC/C)
                       − ½·γ(γ+1)·[C/(C−X)]²·σ²(dC/C)
```

```
[p. 952]  Habit-augmented SDF:
          M_{t+1} = e^{-δ} · ( C_{t+1} / C_t )^{-γ} · ( S_{t+1} / S_t )^{-γ}
```

```
[p. 979]  NK Euler equation (log-linearized FOC, Eq. 16):
          r_t = σ · E_t( c_{t+1} − c_t ) + ν^d_t
```

```
[p. 979]  Precautionary-savings-augmented interest-rate equation (Eq. 17
           = continuous-time habit, restated as the proposed macro Euler):
          r dt = δ dt + γ·[C/(C−X)]·E_t(dC/C)
                       − ½·γ(γ+1)·[C/(C−X)]²·σ²(dC/C)
```

## Page-anchored quotes

> "The central lesson of macro-finance denies this approximation: Business cycle-related asset price fluctuations are all about variation in risk premiums. It follows, I think, that recessions are driven by varying risk premiums and risk aversion, by precautionary saving and by allocation of investment funds to riskier versus less risky projects, and not about varying risk-free (government overnight) interest rates and intertemporal substitution of present for future consumption." — p. 978.

> "Many of the apparently diverse ideas of macro-finance that account for these facts have about the same form. There is an extra, recession-related state variable, Y, so the discount factor is modified to `M_{t+1} = β (C_{t+1}/C_t)^{-γ} Y_{t+1}`." — p. 982.

> "The 'excess' volatility of prices is exactly the same phenomenon as the predictability of returns and time-variation of the risk premium." — p. 947.

> "Macro-finance suggests that people consumed and invested less because they were scared to death—because of risk, risk aversion, high risk premiums, precautionary savings, not because of sudden thriftiness and a wrong level of the overnight federal funds rate." — p. 979.

> "The integration of macroeconomics and finance does not have to introduce pervasive financial frictions or irrationality into macroeconomics. It is likely that the relatively frictionless approaches such as habits can be merged with standard representations of technology, pricing frictions and market structure to produce a relatively conventional macroeconomic model with time-varying risk aversion or risk-bearing capacity at its heart." — p. 981.

> "The key to falling investment, then, is a mismatch between the riskiness of real corporate investment projects, and the higher risk aversion of savers." — p. 980.

## Related work in this vault

Mechanically synchronized from `links.downstream` by the Archivist
link-pass. Do not edit by hand.

- [[note-cochrane-2017-macro-finance]] — Theorist technical note
  covering this extract.
- [[claim-sdf-pricing-identity]] — atomic claim, SDF pricing
  identity `E_t(M R^e) = 0`.
- [[claim-macrofin-canonical-sdf-form]] — atomic claim, the unifying
  `M = β(C'/C)^{-γ}·note-local-Y` form.
- [[claim-habit-augmented-sdf]] — atomic claim, habit-model
  instantiation of the canonical form.
- [[claim-recessions-are-risk-premium-phenomena]] — atomic claim,
  the survey's §4 normative thesis.

## Suggested links (Archivist)

_(none — all 2026-04-22 downstream artifacts were created by the
Theorist synthesize dispatch and link-passed cleanly; no sibling
overlaps to propose against since this remains the only ingested
source.)_

## Enrichment log

_(none yet — file is `enrichment_state: shallow`. Written only by `archivist-apply-enrichment`.)_
