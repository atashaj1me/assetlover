# PM Task Ledger

**Append-only.** Each entry is one packet block (task, task-response, or
task-progress) separated by `---`. IDs use `task-YYYYMMDD-<kebab-slug>`
format. See `protocol/handoff-format.md` for full packet schema.

Sources of new tasks (per `protocol/phase-gates.md §3`):
- Archivist gap scan → appends to this file automatically
- [RESEARCHER] → writes directly
- PM → dispatches after gate evaluation

---

<!-- TASKS BEGIN — append below this line -->
