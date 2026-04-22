---
id: note-cochrane-2017-macro-finance
type: technical-note
created: 2026-04-21
updated: 2026-04-21
status: draft
covers: [[ext-cochrane-2017-macro-finance]]
lens_position: asset-market
lens_translated: false
tags: [macro-finance, sdf, asset-pricing, habits, risk-premium, research-hook]
links:
  upstream:
    - "[[ext-cochrane-2017-macro-finance]]"
  downstream: []
---

## One-paragraph summary

Cochrane (2017) surveys macro-finance and argues a single unifying point:
every successful macro-asset-pricing model generalizes the consumption-based
SDF `M_{t+1} = β (C_{t+1}/C_t)^{-γ}` by multiplying in an extra
recession-related state variable `Y_{t+1}`, i.e.
`M_{t+1} = β (C_{t+1}/C_t)^{-γ} · Y_{t+1}`. The state variable `Y` differs
across model classes (habit surplus ratio, long-run consumption growth,
rare-disaster intensity, distorted probabilities, intermediary wealth) but
delivers the same mechanism: time-varying risk-bearing capacity that moves
with the business cycle. The survey's central normative claim — and the
most important hook for [PROJECT] — is that **business-cycle fluctuations are
risk-premium phenomena, not risk-free-rate / intertemporal-substitution
phenomena**, and macroeconomics should be rebuilt around time-varying
risk-bearing capacity rather than the NK Euler equation.

## Lens position

- **Source paper's operative lens:** `asset-market` / SDF-centric, in Cochrane's own words "macro-finance." The paper is an explicit rejection of the NK Euler-equation-driven macro framing; it operates natively in the representative-agent stochastic-discount-factor tradition that this vault uses as its default.
- **Synthesis lens:** `asset-market` (same).
- **Preserve or translate?** Preserve. Source lens equals synthesis lens. No `lens-foreign` flag on claims derived from this note.
- **Trade-offs of the choice:** No tension on core SDF material — the paper is closer to this vault's canon than most external sources will be. The one genuine drift is that the paper briefly engages with the NK Euler equation (§4, p. 979 Eq. 16) as the object it is arguing *against*; when citing p. 979, care is needed to distinguish Cochrane's characterization of NK from an endorsement of it.

## Notation translation table

| Source symbol | Page | Canonical symbol | Semantic flag | Notes |
|---|---|---|---|---|
| `M_{t+1}` | p. 946 | `M_{t+1}` | `same` | stochastic discount factor. Cochrane's notation is the canonical macro-asset-pricing usage. |
| `R^e_{t+1}` | p. 946 | `R^e_{t+1}` | `same` | excess return between two securities. |
| `R^f_t` | p. 946 | `R^f_t` | `same` | gross risk-free return; `R^f_t = 1 / E_t(M_{t+1})`. |
| `C_t` | p. 946 | `C_t` | `same` | aggregate consumption. |
| `Δc_{t+1}` | p. 946 | `Δc_{t+1}` | `same` | log consumption growth `log(C_{t+1}/C_t)`. |
| `γ` | p. 946 | `γ` | `same` | relative risk aversion (power utility coefficient). |
| `δ` | p. 946 | `δ` | `same` | subjective time discount rate (continuous time); `β = e^{-δ}`. |
| `β` | p. 948 | `β` | `same` | subjective discount factor (discrete time). |
| `σ(·)` | p. 946 | `σ(·)` | `same` | standard-deviation operator. |
| `Y_{t+1}` | p. 948 | `note-local-Y_{t+1}` | `incompatible` | generic "extra recession-related state variable" that generalizes the SDF across model classes (habit `S`, long-run growth, rare disasters, probability distortions). There is no single canonical instantiation; each model class fills `Y` differently. Canon extension proposal: reserve capital-script `𝒴_t` for the abstract placeholder, with model-specific subscripts (`𝒴^{hab}_t = S_t`, etc.). See Next steps. |
| `X_t` | p. 949 | `note-local-X^{hab}_t` | `drift` | Cochrane's `X` is the external habit / subsistence level. The canonical macro convention reserves `X` for aggregate capital stock. Use `X^{hab}` in this note's body; propose `h_t` or `X^{hab}_t` for canon extension. |
| `S_t` | p. 951 | `note-local-S_t` | `drift` | surplus consumption ratio `S_t ≡ (C_t - X_t)/C_t`. Canonical macro frequently uses `S_t` for aggregate savings. Disambiguation needed; `S^{hab}_t` proposed. |
| `φ, λ` | p. 950 | `φ^{hab}, λ^{hab}` | `drift` | habit-accumulation persistence and loading in `X_t ≈ φ X_{t-1} + λ C_t`. Model-local; both letters heavily overloaded (`φ` = NK Phillips slope, `λ` = Lagrange multiplier, …). Local subscript disambiguates. |
| `y_t` | p. 947 | `note-local-y^{fcst}_t` | `drift` | Cochrane's `y_t` is a generic return-forecasting variable (p/d ratio, yield spread). Canonical macro uses `y_t` for log output. Rename to `y^{fcst}_t` or leave as `p/d` / `yield-spread` when the specific instance matters. |
| `σ` *(as inverse EIS, Eq. 16, p. 979)* | p. 979 | `note-local-σ_{EIS}` | `incompatible` | **In-paper overload.** Cochrane writes the NK Euler as `r_t = σ E_t(c_{t+1} − c_t) + ν^d_t` with `σ` denoting inverse EIS — a different object from the `σ(·)` std-dev operator used earlier. Both uses appear in this paper. Canon extension: reserve `ψ` or `1/ψ` for EIS; `σ` stays for std-dev only. See Deviations. |
| `ν^d_t, d_t` | p. 979 | `ν^d_t, d_t` | `same` | preference / time-discount shocks; matches NK-macro convention. |
| `Ct+1 / Ct` | throughout | `C_{t+1}/C_t` | `same` | trivial gross growth rate; Cochrane's inline typesetting uses a stacked form in the PDF OCR but the semantics are canonical. |

Four rows carry `note-local-…` placeholders pending researcher's canon ratification (see Next steps, task `notation-canon-extension-proposal`).

## Setup (in canonical notation)

The paper is a survey — it carries no single formal setup but a scaffold that the 10 model classes it reviews all specialize. The canonical synthesis of that scaffold:

- **Preferences (baseline, power utility).**
  ```
  U_0 = E_0 Σ_{t=0}^∞  β^t · u(C_t),      u(C) = C^{1-γ} / (1-γ),   β = e^{-δ}.
  ```
- **Pricing identity (always holds, given rational-expectations equilibrium and no-arbitrage).**
  ```
  E_t [ M_{t+1} · R^e_{t+1} ] = 0        for any excess return R^e_{t+1}.
  ```
- **Baseline consumption-based SDF.**
  ```
  M_{t+1} = β · (C_{t+1} / C_t)^{-γ}.
  ```
- **Generalized macro-finance SDF (Cochrane's common form).**
  ```
  M_{t+1} = β · (C_{t+1} / C_t)^{-γ} · note-local-Y_{t+1}.
  ```
  where `note-local-Y_{t+1}` is a model-class-specific recession-related state variable. Instances:
  - **Habit (Campbell–Cochrane 1999):** `note-local-Y = (note-local-S_{t+1}/note-local-S_t)^{-γ}`, with `note-local-S = (C - note-local-X^{hab})/C`, `note-local-X^{hab}` external and slow-moving: `note-local-X^{hab}_t ≈ note-local-φ^{hab} · note-local-X^{hab}_{t-1} + note-local-λ^{hab} · C_t`.
  - **Long-run risks (Bansal–Yaron 2004), rare disasters (Barro 2006), recursive utility (Epstein–Zin 1989), idiosyncratic risk (Constantinides–Duffie 1996), heterogeneous preferences (Gârleanu–Panageas 2015), intermediary pricing (He–Krishnamurthy 2013):** each fills `note-local-Y` differently, not reproduced here.
- **Information structure and equilibrium concept.** Representative-agent rational-expectations equilibrium. Endowment specification is model-class-dependent (the survey points out — p. 981 — that every macro-finance model reviewed takes consumption as exogenous and that closing the loop with production is the frontier).
- **Calibration targets the survey treats as stylized facts.** Equity premium 4–8%, market volatility ≈ 16% annual, `σ(Δc_t) ≈ 0.01–0.02`, Sharpe ratio 0.25–0.5 — p. 946.

## Key ideas

Each key idea below either links to a co-created atomic `claim-*.md` or is flagged `OPEN` for a later synthesis.

1. **SDF pricing identity as the spine of macro-finance** (p. 946).
   `E_t(M_{t+1} R^e_{t+1}) = 0` is the object every model in the survey is trying to match. → [[claim-sdf-pricing-identity]].
2. **Macro-finance canonical SDF form** — a common `M = β(C'/C)^{-γ}·note-local-Y` structure across all 10 surveyed model classes (pp. 948, 982). → [[claim-macrofin-canonical-sdf-form]].
3. **Habit-augmented SDF** — the specific instantiation with `note-local-Y = (note-local-S'/note-local-S)^{-γ}` (p. 952). Cochrane's "favorite" (p. 982). Offers an endogenous, measurable state variable (consumption relative to recent past) rather than an exogenous driving process. → [[claim-habit-augmented-sdf]].
4. **Hansen–Jagannathan bound as the power-utility failure mode** (p. 946). The power-utility baseline forces `|E(R^e)|/σ(R^e) ≤ γ σ(Δc)`; given observed Sharpe ratios 0.25–0.5 and `σ(Δc) ≈ 0.01–0.02`, this requires `γ ≫ 1`, which in turn makes the risk-free rate identity `r^f dt = δ dt + γ E(dC/C) − ½γ(γ+1)σ²(dC/C)` deliver implausibly high and variable `r^f`. This is the motivation for the `note-local-Y` generalization — the extra state variable relaxes the bound without pushing `γ` to 25+. → OPEN (candidate claim `claim-power-utility-hj-bound`; deferred to Mathematician derivation of the bound + risk-free-rate identity as a single derivation pass. Not co-created here because the bound is derivative and the Mathematician should own the step-by-step).
5. **Precautionary-savings offset in habit models** (pp. 951, 979, Eq. 3 = Eq. 17). In the habit continuous-time interest-rate identity `r dt = δ dt + γ·C/(C-note-local-X^{hab}) · E(dC/C) − ½ γ(γ+1) · [C/(C-note-local-X^{hab})]² · σ²(dC/C)`, the quadratic precautionary term grows as consumption approaches habit — at the same rate as the linear intertemporal-substitution term blows up but with opposite sign. Calibrated to offset exactly, the model produces a near-constant `r^f` and i.i.d. consumption growth. → OPEN (candidate claim `claim-habit-precautionary-offset`; requires a Mathematician audit of the offset condition before it is citable. Depends on [[claim-habit-augmented-sdf]].)
6. **Recessions-are-risk-premium thesis** — business-cycle fluctuations in consumption and investment are driven by time-varying risk premia / risk-bearing capacity, not by risk-free-rate / intertemporal-substitution channels (pp. 978–981). Cochrane explicitly argues the NK Euler equation (Eq. 16) should be replaced by the precautionary-augmented form (Eq. 17) at the core of macro. → [[claim-recessions-are-risk-premium-phenomena]].

## Methodology / mechanism

The survey's method is taxonomic: it catalogues 10 model classes (habit, long-run risk, rare disasters, recursive utility, idiosyncratic risk, heterogeneous preferences, intermediaries, ambiguity aversion, probability distortions, behavioral misperception) and argues they all implement the same mechanism — a recession-state variable that modulates marginal utility's curvature — via different formal devices.

Why the mechanism works: the HJ bound tells us the SDF must be highly volatile and negatively correlated with excess returns to match observed Sharpe ratios. Power utility cannot deliver this without implausibly large `γ`. Any generalization that allows the SDF's conditional second moment to co-move with the business cycle — whether through a habit ratio, a long-run growth component, a time-varying disaster intensity, or a probability distortion — can match the quantity in the bound without requiring pathological preferences.

Cochrane's preferred interpretation (p. 982 — "No model stands decisively above the others") is pragmatic: differences between the 10 classes matter for tractability, elegance, and the number of free parameters, but empirically they are observationally near-equivalent because their `note-local-Y` processes are all highly correlated with each other and with business-cycle measures.

The macro-agenda extension (§4) carries the argument further: if recessions are risk-premium events, then standard NK macro — built on intertemporal substitution via Eq. 16 — is mis-specified. The paper's normative move is to replace the second-moment-free NK Euler with the full continuous-time habit Euler (Eq. 17) and rebuild business-cycle theory around the precautionary-savings channel.

## Research hooks

- **FTPL valuation under macro-finance SDF.** The canonical fiscal-theory valuation `B_t / P_t = E_t Σ_{j≥0} M_{t,t+j} · s_{t+j}` uses the SDF `M` as the discount factor. The standard FTPL exposition is often written with a constant or near-constant `M` — i.e. the risk-free-rate approximation. Cochrane (2017) shows this approximation discards the mechanism that drives business-cycle variation. Any project that augments fiscal backing with a correlated revenue stream should use the full macro-finance SDF.
- **Risky cash flows and the SDF discount.** When a government revenue component co-moves with the business cycle, its present value is discounted by an SDF that is simultaneously high in bad states. This amplifies the price-level response to revenue shocks relative to the rf-rate-only case — a channel absent from standard FTPL.
- **Habit as the preferred SDF closure.** Cochrane's favored habit specification is the most tractable and empirically grounded instance of `note-local-Y` (its state variable is measurable from consumption data alone). A natural first model pairs the FTPL valuation equation with a habit-augmented SDF. (Mathematician task, not this note.)
- **Against the NK Euler.** Cochrane's §4 is an explicit argument against building fiscal-theory extensions on an NK Euler-equation backbone. For a neoclassical / asset-market default lens this is confirmatory: any reviewer pushing back on a project for "not being an NK model" can be redirected to Cochrane (2017) §4.

## Deviations / issues

- **In-paper σ overload** (p. 946 vs. p. 979). Cochrane uses `σ` for both standard deviation and inverse EIS within the same paper. A later Critic reviewing the NK Euler characterization on p. 979 must disambiguate. Flagged in notation table; recommend the canon reserve `σ(·)` for std-dev and adopt `ψ` for EIS.
- **`X, S, y` collide with canonical-macro symbols.** All three carry `drift` flags with specific disambiguating notes. Until canon ratification, the body of this note uses `note-local-X^{hab}`, `note-local-S` (surplus), `note-local-y^{fcst}` explicitly.
- **Survey, not a single model.** There is no single formal setup to reproduce. The "Setup (in canonical notation)" section above is the synthesis author's scaffold, not the paper's; a critic could reasonably argue any of the 10 model classes is the "real" setup and the scaffold is a Theorist-imposed abstraction. Guard: the scaffold appears in Cochrane's own prose on p. 948 and again on p. 982, so this is not a pure imposition.
- **`note-local-Y` is an abstraction, not a measurable object.** Any claim that cites `claim-macrofin-canonical-sdf-form` inherits this abstractness. Concrete work should ground out in a specific instance (habit, LRR, etc.) rather than `note-local-Y` as a primitive.
- **Endowment-economy limitation.** The whole survey takes consumption as exogenous (Cochrane explicitly concedes this, p. 981). Projects that augment fiscal theory with a production-side revenue stream need a separate synthesis for the cash-flow side; this note covers only the SDF-side of the valuation equation.
- **No canonical notation file present.** This note treats standard macro-asset-pricing conventions as de-facto canon (matching Cochrane's own usage where the symbol is already conventional). Formal canon seeding: bootstrap from this note's translation table into `store/notes/notation-canon.md`.

## Source pointers

Every formal expression in this note is page-anchored to [[ext-cochrane-2017-macro-finance]]. Specific anchors:

- SDF pricing identity: p. 946.
- Power-utility SDF and HJ bound: p. 946.
- Canonical `M = β(C'/C)^{-γ}Y` form: pp. 948, 982.
- Return forecasting regression: p. 947.
- Habit utility, risk-aversion `γ/S`, accumulation equation: pp. 949–950.
- Habit interest-rate identity (Eq. 3): p. 951.
- Habit-augmented SDF: p. 952.
- NK Euler (Eq. 16) vs. precautionary-augmented Euler (Eq. 17) thesis: pp. 978–979.
- "Not the risk-free rate" thesis quote: p. 978.
- "Common-form" unifying quote: p. 982.

## Next steps (for PM)

- **Mathematician: derive** the Hansen–Jagannathan bound from the SDF pricing identity and the power-utility consumption SDF, including the risk-free-rate identity in continuous time (p. 946). Target: promote candidate `claim-power-utility-hj-bound` from OPEN to a citable claim. Priority p2.
- **Mathematician: derive** the habit-model precautionary-savings offset from Eq. 3 (p. 951): show under what parameter region `γ·[C/(C-X^{hab})]·E(dC/C)` and `½γ(γ+1)[C/(C-X^{hab})]² σ²(dC/C)` exactly cancel to yield constant `r^f`. Target: promote candidate `claim-habit-precautionary-offset` from OPEN. Depends on [[claim-habit-augmented-sdf]]. Priority p2.
- **[RESEARCHER] ratification: notation-canon-extension-proposal.** Four `note-local-*` symbols need canon decisions: `note-local-Y_{t+1}` (abstract recession state variable), `note-local-X^{hab}_t` (habit level), `note-local-S_t` (surplus ratio), `note-local-σ_{EIS}` (inverse EIS disambiguating from std-dev). Full proposal packet attached below. Priority p1.
- **[RESEARCHER] / PM decision: seed canon file.** Bootstrap `store/notes/notation-canon.md` §III from this note's translation table + Cochrane's conventions. Priority p0 (blocks any paper compile).
- **Tutor: generate note-comprehension quiz** (p2 trigger per `tutor-questionnaire.md`) targeting the four key ideas linked to co-created claims, plus at least one question on the `note-local-Y` abstraction and one on the σ overload (Deviations section).
- **Theorist (self): next synthesize.** When a fiscal-theory paper PDF lands, synthesize it jointly with this note; the project's valuation mechanism needs the full FTPL derivation as joint upstream.
- **Critic L2 (later, not now).** [[claim-recessions-are-risk-premium-phenomena]] is `load-bearing` for any paper that uses the macro-finance-SDF framing in its motivation. When Writer drafts a paper that cites this claim, Gate A requires an L2 critique thread per `critique-rigor.md` T1. Flag, do not open yet.

### Notation-canon-extension-proposal packet

```yaml
task: notation-canon-extension-proposal
priority: p1
route: researcher-ratification
from: theorist
source_note: [[note-cochrane-2017-macro-finance]]

proposals:

  - proposed_symbol: 𝒴_t  (capital-script Y)
    proposed_semantics: Abstract recession-related state variable that generalizes the
      macro-finance SDF as M_{t+1} = β (C_{t+1}/C_t)^{-γ} · 𝒴_{t+1}. Model-class
      instances carry superscripts (𝒴^{hab}_t = (S^{hab}_t)^{-γ}, 𝒴^{LRR}_t, etc.).
    source: [[ext-cochrane-2017-macro-finance]] p. 948, 982.
    replaces_placeholder: note-local-Y_{t+1}
    action_until_ratified: keep as note-local-Y_{t+1} in note body.

  - proposed_symbol: X^{hab}_t
    proposed_semantics: External habit / subsistence level in Campbell–Cochrane habit
      preferences u(C-X^{hab}). Slow-moving: X^{hab}_t ≈ φ^{hab} X^{hab}_{t-1} + λ^{hab} C_t.
      Distinguished from canonical X_t = aggregate capital stock.
    source: [[ext-cochrane-2017-macro-finance]] p. 949–950.
    replaces_placeholder: note-local-X^{hab}_t
    action_until_ratified: keep as note-local-X^{hab}_t.

  - proposed_symbol: S^{hab}_t
    proposed_semantics: Surplus consumption ratio S^{hab}_t ≡ (C_t - X^{hab}_t)/C_t
      in the Campbell–Cochrane habit model. Superscript disambiguates from aggregate
      savings rate.
    source: [[ext-cochrane-2017-macro-finance]] p. 951.
    replaces_placeholder: note-local-S_t
    action_until_ratified: keep as note-local-S_t.

  - proposed_symbol: ψ
    proposed_semantics: Elasticity of intertemporal substitution (EIS). Inverse
      appears in NK Euler as 1/ψ · E_t(c_{t+1} - c_t); reserve σ exclusively for
      standard-deviation operator.
    source: [[ext-cochrane-2017-macro-finance]] p. 979 Eq. 16 — resolves in-paper
      σ overload.
    replaces_placeholder: note-local-σ_{EIS}
    action_until_ratified: keep as note-local-σ_{EIS}.
```
