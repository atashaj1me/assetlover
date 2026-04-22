# Argument Protocol — Thread Structure Inside `arguments/*.md`

**Owners:** Critic (challenge authoring), Theorist (rebuttals), PM
(lifecycle).
**Loaded by:** `skills/critic/SKILL.md` (when drafted),
`skills/theorist/SKILL.md`, `skills/pm/SKILL.md` (when drafted),
`skills/writer/SKILL.md` (when drafted) for G8 gate reads.
**Status:** Provisional.

**Purpose.** Define the internal format of argument threads: how
messages are appended, how the Critic's challenges and the Theorist's
rebuttals interleave, and how threads reach convergence, parking, or
escalation. This protocol covers the content **inside**
`arguments/*.md` files.

---

## 1. Scope

- **Critic** writes challenge messages into threads.
- **Theorist** writes rebuttal messages; also opens stub threads from
  sparring sessions.
- **PM** creates threads (via task packets), sets `rigor_level`,
  monitors convergence, updates `status`.
- **Writer** reads thread status to check the G8 gate (cannot compile
  a paper citing a claim whose argument thread is `status: open`).
- **[RESEARCHER]** may post messages directly during sparring-originated
  threads.

Transport (task packets, response packets) lives in
`handoff-format.md`. Rigor-level trigger logic lives in
`critique-rigor.md`. The G8 blocking rule lives in `phase-gates.md`.

---

## 2. Thread file structure

Each argument thread is a single file: `arguments/<slug>.md`.

### Frontmatter

```yaml
---
id: arg-<slug>
type: argument
created: YYYY-MM-DD
updated: YYYY-MM-DD
status: open | converged | parked | escalated
rigor_level: L1 | L2
target: "[[claim-...]]"   # or "[[deriv-...]]" — scalar, single wikilink
tags: [...]
links:
  upstream:
    - "[[<target-id>]]"
  downstream: []
---
```

Required fields beyond `store-schema.md` universals:

| Field | Set by | When |
|---|---|---|
| `rigor_level` | PM | At thread creation, per `critique-rigor.md` triggers. |
| `target` | PM | At thread creation; the claim or derivation being challenged. |

The `target` wikilink must resolve. If the target artifact is renamed,
the Archivist updates this field (and raises G7 if it cannot resolve).

### ID convention

Thread IDs mirror their target: `arg-<same-slug-as-target>`.

- Target `claim-<project>-example` → thread `arg-<project>-example`.
- Target `deriv-<project>-example` → thread `arg-<project>-example`.

If a second thread opens against the same target (rare), append `-b`,
`-c`.

---

## 3. Message format

Each message is a markdown section appended to the thread body.
Messages are **never edited or deleted** after posting (append-only
invariant).

```markdown
### <Role> — YYYY-MM-DD

[category: <tag>]

<body>
```

### Roles

Three valid roles: `Critic`, `Theorist`, `[RESEARCHER]`.

- **Critic** posts challenges. Every Critic message must carry a
  `[category:]` line.
- **Theorist** posts rebuttals. Category line is optional (used when
  the Theorist concedes or parks a specific category).
- **[RESEARCHER]** posts direct input in sparring-originated threads or when
  escalation triggers author review. Category line is optional.

### Category vocabulary

Every Critic message must tag its challenge with exactly one category
per challenge point:

| Category | Scope |
|---|---|
| `assumption` | An assumption is unstated, unjustified, or contradicted by the environment. |
| `math` | Algebraic error, sign flip, boundary condition, regularity gap, approximation-order inconsistency. |
| `model` | Missing mechanism, inconsistency with the stated equilibrium concept, welfare implication unstated. |
| `robustness` | Result depends on a knife-edge parameter value or functional form; not robust to perturbation. |
| `source` | Claim contradicts a cited reference or misrepresents a source. |
| `identification` | Claim is untestable as stated, identification strategy unstated, calibration assumed without source. |
| `empirical` | Result contradicts an established empirical regularity or ignores relevant evidence. |

A single Critic message in an L2 thread contains three challenge
points, each tagged with a different category (see §5).

### Message body rules

- Cite specific steps, assumptions, or claims by their IDs (`[S-k]`,
  `[A-k]`, `[[claim-...]]`).
- Attach source references where applicable: `[[ext-...]]` with
  page/section pointers.
- Be sharp, specific, and never softened. A challenge that cannot be
  acted on is not a challenge.
- No bare acknowledgments in rebuttals. "Noted" is not a valid
  Theorist response. A rebuttal must do exactly one of:
  - **Concede** — state what changes to the target artifact.
  - **Rebut** — provide evidence or argument against the challenge.
  - **Park** — state why the challenge is deferred, with a reason.

---

## 4. L1 thread shape

L1 threads follow a **challenge-response** pattern.

```
### Critic — 2026-04-20
[category: assumption]

<one substantive challenge with source attached>

---

### Theorist — 2026-04-21

<rebuttal: concede | rebut | park>
```

**Minimum:** two messages (one Critic, one Theorist). PM may close the
thread after the Theorist's response if the task packet's acceptance
criteria are met.

**"No objections" outcome:** if the Critic finds no substantive issue
after review, the Critic must state this explicitly and explain why
the absence is non-trivial. Example: "Checked assumptions A1–A4
against Cochrane Ch. 3; all hold under the stated environment. No
challenge raised." PM closes with `status: converged`.

---

## 5. L2 thread shape

L2 threads require **three orthogonal challenges** in the Critic's
opening message, drawn from three mandatory angle categories:

1. **math/logic** — tagged `math` (or `assumption` if the issue is a
   missing regularity condition).
2. **modeling/economics** — tagged `model` (or `robustness`).
3. **empirical/identification** — tagged `identification` (or
   `empirical`).

### Opening message format

```markdown
### Critic — YYYY-MM-DD

**Line 1 — math/logic**
[category: math]
<challenge>

**Line 2 — modeling/economics**
[category: model]
<challenge>

**Line 3 — empirical/identification**
[category: identification]
<challenge>

**Mutual cancellation.** <paragraph confirming that fixing any one line does
not fix the others; each challenge is independently substantive>
```

The mutual-cancellation paragraph is mandatory. If the Critic cannot
produce three independently substantive challenges, the thread should
be downgraded to L1. The Critic notes this in the response packet's
"Suggested handoff" section and PM decides.

### Rebuttal requirements

The Theorist must address **all three lines** before the thread can
converge. Each line is addressed in a separate section of the
Theorist's response, mirroring the Critic's structure:

```markdown
### Theorist — YYYY-MM-DD

**Re: Line 1 — math/logic**
<concede | rebut | park>

**Re: Line 2 — modeling/economics**
<concede | rebut | park>

**Re: Line 3 — empirical/identification**
<concede | rebut | park>
```

Partial responses (addressing fewer than three lines) are valid
progress notes but do not close the thread.

---

## 6. Sparring-session integration

When a [RESEARCHER]-Theorist sparring session produces a claim or derivation
worth challenging:

1. The **Theorist** opens a stub argument thread during or immediately
   after the session:
   - Frontmatter: `status: open`, `rigor_level:` left blank (PM will
     set it).
   - Body: one `### Theorist` message noting the provenance — which
     sparring session, which claim or derivation, why it warrants
     challenge.

2. The Theorist's **sparring audit block** (in the response packet,
   per `handoff-format.md`) lists all stub threads opened. This is
   the PM's intake list.

3. **PM** reviews each stub, sets `rigor_level` per
   `critique-rigor.md` triggers, and dispatches a Critic task packet
   targeting the thread.

4. The Critic picks up the thread and posts the opening challenge
   message per the L1 or L2 shape above.

5. **[RESEARCHER]** may post messages in sparring-originated threads at any
   time. [RESEARCHER]'s messages do not substitute for Theorist rebuttals —
   the Theorist must still formally respond to close the thread.

---

## 7. Convergence, parking, escalation

### Converged (`status: converged`)

A thread converges when **all** of the following hold:

- Every Critic challenge is either rebutted with accepted evidence
  **or** the target artifact has been revised in response (revision
  noted in a Theorist message with a `[[diff]]` or explicit "revised
  [A-k] in [[target-id]]").
- The Theorist's final message explicitly states convergence: "This
  thread is converged."
- PM verifies and sets `status: converged`.

### Parked (`status: parked`)

Either party may park a thread or individual challenge with a stated
reason:

- "Parked: resolution depends on empirical calibration not yet
  available."
- "Parked: this objection applies to the general class, not the
  specific model; revisit if generalized."

Parking removes the G8 block on the Writer. A parked thread is not a
resolved controversy — it is a documented deferral. Parked threads
are visible in the `open-arguments` dashboard and carry a visual flag.

PM sets `status: parked` after verifying the parking reason is
substantive (not an evasion).

### Escalated (`status: escalated`)

If **three rounds** pass without convergence, the thread escalates:

- A round = one Critic message + one Theorist response.
- For L2 threads, rounds count from the opening (which contains three
  challenges); the three-round threshold means three full
  challenge-response cycles after the opening, not three individual
  challenge points.
- PM sets `status: escalated` and notifies [RESEARCHER] with a summary of the
  deadlock.
- [RESEARCHER] must post a `### [RESEARCHER]` message with a resolution direction
  (side with Critic, side with Theorist, park, or request external
  input).
- After [RESEARCHER]'s direction, PM routes accordingly and the thread moves
  to `converged` or `parked`.

---

## 8. Interactions with other protocols

### `protocol/critique-rigor.md`

Defines the triggers (T1–T5) PM uses to set `rigor_level` on thread
creation.

### `protocol/phase-gates.md`

G8 blocking rule (Writer blocked on open thread) and Gate A / Gate E
read `status` values defined here.

### `protocol/handoff-format.md`

Carries the task packet that opens a thread and the response packet
whose audit block (Critic L1 / L2) summarises challenges posted
here.

### `protocol/tutor-questionnaire.md`

Tutor triggers on thread transitions — e.g., a converged thread on a
load-bearing claim triggers a comprehension check.

### `protocol/store-schema.md`

Universal frontmatter this file extends.

---

## 9. Invariants

1. **Append-only.** No message in a thread is edited or deleted after
   posting. Corrections are posted as new messages referencing the
   original.
2. **Thread-target binding.** `id` mirrors `target` slug. One thread
   per target by default; second threads get `-b`, `-c` suffixes.
3. **Link integrity.** Every `[[wikilink]]` in a message must resolve.
   An unresolved link raises G7 immediately, not on the next scan.
4. **Category discipline.** Every Critic message carries at least one
   `[category:]` tag. A Critic message without a category is rejected
   by PM on review.
5. **No silent convergence.** PM never sets `status: converged`
   without an explicit Theorist convergence statement.
   Auto-convergence by timeout is not permitted.
6. **Rigor-level immutability.** Once PM sets `rigor_level` on a
   thread, it does not change mid-thread. If the Critic believes an
   upgrade is warranted, the Critic recommends it in the response
   packet; PM opens a **new** L2 thread against the same target if
   agreed.

---

## 10. Non-goals

- **When L2 is required vs. L1** — `critique-rigor.md`.
- **PM's decision to route a Critic task and set rigor level** —
  `phase-gates.md`.
- **The G8 blocking rule** (Writer blocked on open threads) —
  `phase-gates.md`.
- **Tutor questionnaire triggers after thread transitions** —
  `tutor-questionnaire.md`.

---

## 11. Cross-references

- `protocol/critique-rigor.md` — rigor-level trigger logic.
- `protocol/phase-gates.md` — G8 gate and thread-state transitions.
- `protocol/handoff-format.md` — task and response packets that open
  and close threads.
- `protocol/tutor-questionnaire.md` — downstream Tutor triggers.
- `protocol/store-schema.md` — universal frontmatter this protocol
  extends.
- `skills/theorist/SKILL.md` — rebuttal authoring and stub-thread
  opening.
- `skills/critic/SKILL.md` — when drafted, implements challenge
  authoring per this spec.
