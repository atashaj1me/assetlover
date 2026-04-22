---
id: notation-canon
type: reference-note
tags: [canon, notation, typography, reference]
status: active
version: 1.0
last_updated: 2026-04-22
links:
  upstream: []
  downstream: []
---

# Notation Canon

**Purpose.** Single source of truth for mathematical notation across this vault. Every agent that produces math — Theorist, Mathematician, Critic, Writer — consults this file before emitting symbols, so claims, derivations, argument threads, and typeset papers agree letter-for-letter.

The canon is **descriptive, not enforced via LaTeX macros**. It documents the symbol, its semantic role, and its typographic treatment. Agents render using plain LaTeX primitives (`\mathcal{W}`, `\mathfrak{A}`, `\mathbb{E}`) rather than macro wrappers, so notation drift surfaces at review time via grep rather than being hidden inside a macro expansion.

---

## How agents use this file

| Agent | Obligation |
|---|---|
| **Theorist** | When synthesising a Layer-1 extract, translate the paper's foreign notation into the canon before co-creating any claim, note, or model. If the paper introduces a concept with no canonical symbol, raise a `notation-canon-extension-proposal` per §VI rather than coining silently. |
| **Mathematician** | Derivation bodies use only canonical symbols. Any non-canonical symbol must be declared in the `Given` block with an explicit `(G_k)` tag. |
| **Critic** | Unstated notation drift is a **source** or **math** category challenge (per `argument-protocol.md` §3). |
| **Writer** | Render LaTeX using the symbols and typographic rules below. Do not substitute synonyms mid-paper. If a paper section builds on a technical note, the paper must render the same symbols the note used. |
| **Archivist** | When ingesting a Layer-1 extract, note the paper's native notation in the extract file's "Notation & assumptions" section so the Theorist sees the translation target clearly. |

When in doubt, agents cite this file by wikilink: `[[notation-canon]]`.

---

## Core conventions

These rules apply globally. The per-category tables in §I–§V supply specific symbols; when symbols conflict with these rules, the rules win.

### Typographic families

| Family | When to use | Examples |
|---|---|---|
| Lowercase Roman | Real quantities (deflated by $P_t$) and primitive micro variables | $c_t$, $y_t$, $b_t$, $w_t$, $k_t$, $i_t$ |
| Uppercase Roman | Nominal quantities | $C_t$, $Y_t$, $B_t$, $W_t$, $G_t$, $T_t$ |
| Greek | Parameters (preferences, elasticities, shocks, policy coefficients) | $\beta$, $\sigma$, $\varphi$, $\alpha$, $\theta$, $\phi_\pi$ |
| Blackboard bold | Probability measures, expectation operator, number sets | $\mathbb{E}$, $\mathbb{P}$, $\mathbb{R}$, $\mathbb{N}$ |
| Calligraphic `\mathcal{}` | Aggregate stocks, state spaces, functionals, sigma-algebras, gross returns | $\mathcal{W}_t$, $\mathcal{B}_t$, $\mathcal{E}_t$, $\mathcal{F}_t$, $\mathcal{L}$, $\mathcal{V}$, $\mathcal{R}_t^k$, $\mathcal{S}_t$, $\mathcal{N}$ |
| Fraktur `\mathfrak{}` | Firm balance-sheet items only | $\mathfrak{A}^k_t$, $\mathfrak{L}^k_t$, $\mathfrak{E}^k_t$ |
| Math-italic multi-letter `\mathit{...}` | Compound real-economy quantities with an established two-or-three-letter abbreviation | $\mathit{NX}_t$, $\mathit{nx}_t$, $\mathit{ca}_t$, $\mathit{tax}_k$, $\mathit{Cash}_t$, $\mathit{mc}_t$ |
| Sans-serif text superscript `^{\text{...}}` | Economic sub-category tag (foreign, risk-free, household, etc.) | $P_t^{\text{fr}}$, $b_t^{\text{fr}}$, $\iota_t^f$, $r_t^f$ |

### Time indexing

- Every flow and stock carries a time subscript: $x_t$, $x_{t-1}$, $x_{t+1}$.
- Multi-character indices take braces: $x_{t+1}$, never $x_t+1$.
- **Steady state:** $x^*$. The asterisk **replaces** the time subscript; do not write $x^*_t$.
- **Log-deviation from steady state:** $\hat{x}_t \equiv \ln x_t - \ln x^*$.
- **Growth rate:** $\gamma_t^x \equiv x_t/x_{t-1} - 1$ when promoted to its own variable; otherwise $\Delta x_t$.

### Estimates, bounds, averages

| Form | Meaning | Notes |
|---|---|---|
| $\tilde{x}$ | Estimate / sample counterpart of $x$ | empirical work |
| $\overline{x}$ | Upper bound on $x$ | `\overline`, not `\bar` |
| $\underline{x}$ | Lower bound on $x$ | |
| $\bar{x}$ | Unconditional sample mean | reserved for empirical contexts; do NOT use for upper bound |

`\overline{x}` vs `\bar{x}` are visually similar but semantically distinct — preserve the distinction.

### Calculus and differentiation

| Form | Meaning |
|---|---|
| $\dot{x}$ | First-order time derivative (continuous-time) |
| $\ddot{x}$ | Second-order time derivative |
| $f'(x)$ | First-order derivative wrt the argument |
| $f''(x)$ | Second-order derivative |
| $f_x(x,y) = \partial f/\partial x$ | First-order partial |
| $f_{xx}(x,y) = \partial^2 f/\partial x^2$ | Second-order partial |

### Expectation, variance, covariance

| Form | Meaning |
|---|---|
| $\mathbb{E}[\cdot]$, $\mathbb{E}_t[\cdot]$ | Unconditional / conditional-on-$\mathcal{F}_t$ expectation |
| $\mathrm{Var}[\cdot]$, $\mathrm{Var}_t[\cdot]$ | Variance, conditional variance |
| $\mathrm{Cov}[\cdot]$, $\mathrm{Cov}_t[\cdot]$ | Covariance, conditional covariance |

Operators always take square brackets in canonical rendering. Parentheses acceptable only when context is unambiguous and the expression is short.

---

## I. Variables

### I.1 Prices, inflation, growth

| Notation | Meaning | Note |
|---|---|---|
| $P_t$ | price level at $t$ | |
| $\pi_t$ | ex-post inflation at $t$ | $\pi_t \equiv (P_t - P_{t-1})/P_{t-1}$ |
| $\pi^*$ | inflation target | |
| $P_t^{\text{fr}}$ | foreign price level at $t$ | |
| $\gamma_t$ | GDP/GNP growth at $t$ | $\gamma_t \equiv y_t/y_{t-1} - 1$ |

### I.2 Household

| Notation | Meaning | Note |
|---|---|---|
| $c_t$ | real consumption at $t$ | |
| $C_t$ | nominal consumption at $t$ | $C_t \equiv c_t P_t$ |
| $l_t$ | labor supply at $t$ | |
| $W_t$ | nominal wage at $t$ | |
| $w_t$ | real wage at $t$ | $W_t \equiv w_t P_t$ |
| $\mathcal{W}_t$ | household wealth | $\overline{\mathcal{W}}$ is wealth target |
| $U(\cdot)$ | indirect utility function | |
| $\lambda_t$ | intertemporal real pricing kernel | |
| $\Lambda_t$ | intertemporal nominal pricing kernel | |
| $\Lambda_{t,t+1}$ | stochastic discount factor | |

### I.3 Firm and production

| Notation | Meaning | Note |
|---|---|---|
| $y_t$ | real output at $t$ | |
| $Y_t$ | nominal output at $t$ | $Y_t \equiv y_t P_t$ |
| $z_t$ | total factor productivity (TFP) at $t$ | |
| $\alpha$ | capital share in production | Cobb-Douglas: $y_t = z_t k_t^\alpha l_t^{1-\alpha}$ |
| $k_t$ | real capital stock at $t$ | |
| $i_t$ | real investment at $t$ | |
| $\delta_t$ | capital depreciation rate at $t$ | |
| $\mathit{mc}_t$ | real marginal cost at $t$ | |
| $\Pi^k_t$ | nominal profit/dividend of firm type $k$ at $t$ | |
| $\rho^k_t$ | economic rent of asset $k$ at $t$ | $k$ could be real estate |

### I.4 Firm balance sheet

| Notation | Meaning | Note |
|---|---|---|
| $\mathfrak{A}^k_t$ | firm type $k$'s total assets at $t$ | |
| $\mathfrak{L}^k_t$ | firm type $k$'s total liabilities at $t$ | |
| $\mathfrak{E}^k_t$ | firm type $k$'s equity at $t$ | balance sheet: $\mathfrak{A}^k_t = \mathfrak{L}^k_t + \mathfrak{E}^k_t$ |
| $\zeta_t^k$ | financial ratio type $k$ at $t$ | asset-to-liability, liability-to-asset, etc. |
| $L_t^k$ | liability / loan position type $k$ at $t$ | short-term, long-term, mortgage, etc. |
| $\mathit{Cash}_t$ | cash and cash-equivalent position at $t$ | |

### I.5 Financial markets and asset pricing

| Notation | Meaning | Note |
|---|---|---|
| $\iota_t^k$ | ex-post nominal return of asset class $k$ at $t$ | $\iota^f_t$ reserved for nominal risk-free |
| $r_t^k$ | ex-post real return of asset class $k$ at $t$ | Fisher: $1+\iota_t^k \approx (1+r_t^k)(1+\pi_{t+1})$; $r^f_t$ reserved for real risk-free |
| $\mathcal{R}_t^k$ | ex-post gross nominal return | $\mathcal{R}_t^k \equiv 1 + \iota_t^k$ |
| $R_t^k$ | ex-post gross real return | $R_t^k \equiv 1 + r_t^k$ |
| $b_t$ | real domestic bond holding at $t$ | |
| $B_t$ | nominal domestic bond holdings at $t$ | $B_t \equiv b_t P_t$ |
| $h_t^k$ | real asset-$k$ portfolio holding at $t$ | real estate, stocks, derivatives, etc. |
| $\omega_t^k$ | portfolio share of asset $k$ at $t$ | any agent's portfolio |
| $\tau^k$ | duration of asset $k$ | bond, loan, etc. |
| $\xi_t$ | risk factor vector at $t$ | Value-at-Risk contexts |

### I.6 Government and fiscal

| Notation | Meaning | Note |
|---|---|---|
| $\mathcal{B}_t$ | nominal government debt outstanding at $t$ | |
| $G_t$ | nominal government spending at $t$ | |
| $S_t$ | nominal government primary surplus at $t$ | |
| $s_t$ | real government primary surplus at $t$ | $s_t \equiv S_t/P_t$ |
| $T_t$ | lump-sum net tax revenue at $t$ | tax revenue minus government transfer |
| $\mathit{tax}_k$ | ad-valorem tax of type $k$ | |

### I.7 Monetary policy

| Notation | Meaning | Note |
|---|---|---|
| $\phi_\pi$ | Taylor rule coefficient on inflation | |
| $\phi_y$ | Taylor rule coefficient on output gap | |
| $M_t$ | nominal money holding at $t$ | earns no interest |
| $m_t$ | real money holding at $t$ | |
| $D_t$ | nominal bank deposit at $t$ | interest rate $\iota_t^D$ |

### I.8 Open economy

| Notation | Meaning | Note |
|---|---|---|
| $\mathcal{E}_t$ | nominal exchange rate at $t$ | |
| $q_t$ | real exchange rate at $t$ | $q_t = \mathcal{E}_t P_t^{\text{fr}}/P_t$ |
| $B_t^{\text{fr}}$ | nominal foreign bond holdings at $t$, foreign currency | |
| $b_t^{\text{fr}}$ | real foreign bond holdings at $t$, domestic-good units | $b_t^{\text{fr}} \equiv \mathcal{E}_t B_t^{\text{fr}} / P_t$ |
| $\mathit{NX}_t$ | nominal net exports at $t$ | |
| $\mathit{nx}_t$ | real net exports at $t$ | |
| $\mathit{ca}_t$ | current account at $t$ | |

### I.9 Shocks and elasticities

| Notation | Meaning | Note |
|---|---|---|
| $\varepsilon^k_t$ | shock of type $k$ at $t$ | |
| $\epsilon^k_t$ | price elasticity of type $k$ at $t$ | |

`\varepsilon` vs `\epsilon` carry semantic weight; preserve the distinction.

---

## II. Environment

### II.1 Probability and information

| Notation | Meaning | Note |
|---|---|---|
| $t$ | time | discrete or continuous as context dictates |
| $\Omega$ | sample space | all states of the world |
| $\mathcal{F}$ | sigma-algebra on $\Omega$ | |
| $\mathbb{P}$ | probability measure on $\mathcal{F}$ | |
| $\{\Omega, \mathcal{F}, \mathbb{P}\}$ | probability tuple | |
| $\{\mathcal{F}_t\}$ | filtration: information available at $t$ | |
| $\varsigma_t$ | state at $t$ | |
| $\mathcal{S}_t$ | all possible states at $t$ | $\varsigma_t \in \mathcal{S}_t \subset \Omega$ |
| $\mathbf{P}$ | Markov transition matrix | |

### II.2 Distributions

| Notation | Meaning |
|---|---|
| i.i.d.$(\cdot)$ | identical and independent distribution |
| $\mathcal{N}(\cdot)$ | normal distribution |

### II.3 Preferences and structural parameters

| Notation | Meaning | Note |
|---|---|---|
| $\beta$ | time-discount factor | household problem |
| $\sigma$ | coefficient of relative risk aversion (inverse EIS) | EIS $= 1/\sigma$ |
| $\varphi$ | labor's elasticity of substitution | household problem |

### II.4 New Keynesian parameters

| Notation | Meaning | Note |
|---|---|---|
| $\theta$ | Calvo probability of price stickiness | fraction of firms that cannot re-optimise |
| $\Delta_t$ | price dispersion index at $t$ | |

### II.5 Optimization and dynamic programming

| Notation | Meaning | Note |
|---|---|---|
| $\mathcal{L}$ | Lagrangian function | $\lambda$ for shadow price of consumption; $\mu$ for other wedges/constraints |
| $\varrho(\varsigma_t^\top)$ | date-0 Arrow-Debreu price | $\varsigma_t^\top$ is the transposed state vector |
| $\phi(\cdot)$ | policy function | dynamic programming |
| $\mathcal{V}(\cdot)$ | valuation function | |
| $\Phi(\cdot)$ | adjustment cost function | investment, portfolio, etc. |
| $\Xi^k$ | elasticity parameter type $k$ around steady state | Value-at-Risk models |

---

## III. Project-specific extensions

This section is **active research territory** — symbols below are project-specific and may evolve. When a symbol stabilises across two or more claims, promote it into §I or §II via a canon-extension proposal (§VI) and bump the canon version.

*(No project-specific symbols defined yet — add here as your research vocabulary stabilises.)*

---

## IV. What is NOT canonical

The canon covers notation the researcher uses routinely in macro-finance research. Symbols absent from §I–§III are free variables: an agent may introduce a project-local symbol provided it

1. does not collide with any canonical symbol,
2. is declared at first use in the artifact body (with units and semantic role),
3. appears in the artifact's frontmatter `extensions:` slot if the schema has one (derivations do; claims do not).

A symbol that is used in more than one artifact should be promoted to canonical via §VI.

---

## V. Writer-specific rendering rules

- **In-text math** uses dollar delimiters: `$c_t$`, not `\(c_t\)`. (Compatible with the apacite / hyperref chain in `workingpaper.cls`.)
- **Display math** uses `\[...\]` or the `equation` / `align` environments. Never `$$...$$`.
- **Multi-character math-italic** always uses `\mathit{...}` — do not rely on implicit multi-letter italicisation, which renders as a product of single letters.
- **Economic-category superscripts** use `\text{...}` inside the exponent position, not `\mathrm{...}` — latter renders with wrong metrics: `P_t^{\text{fr}}` correct, `P_t^{\mathrm{fr}}` wrong.
- **No macro wrappers** for canonical symbols. Type `\mathcal{W}_t` literally, not `\HHwealth`. This keeps the rendered LaTeX greppable and portable across classes.
- **Equation numbering** — number equations that are referenced later; suppress the number for one-off displays. Use `\label{eq:<slug>}` consistently.

---

## VI. Extending the canon

Do NOT coin silently. When an agent needs a symbol absent from §I–§III, it raises a proposal under `store/notes/notation-canon-proposals/<slug>.md`:

```yaml
---
id: canon-proposal-<slug>
type: canon-extension-proposal
proposed_symbol: "\\mathcal{X}_t"
proposed_meaning: "..."
category: "I.5 financial-markets"  # or similar, pointing at the target section
source:
  - "[[note-<slug>]]"
collides_with: []   # explicit check against existing canon
status: proposed
created: YYYY-MM-DD
---
```

The researcher (or PM under explicit authorisation) reviews. On acceptance, the symbol is merged into this file and the version history updated; the proposal file transitions to `status: accepted` and stays as a historical record.

---

## Version history

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-04-22 | Initial canon, ported from `reference-skills/latex-econ/template/mathematic-notation.md`. Added: agent-contract preamble, typographic-families table, time-indexing conventions, Writer-specific rendering rules, canon-extension protocol. |
