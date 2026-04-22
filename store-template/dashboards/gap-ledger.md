# Gap Ledger

Archivist-raised gap tasks (codes G1–G10 per `gap-taxonomy.md`) that are still open.

> **Dashboard note.** Dataview queries the frontmatter of **files**, not individual blocks inside a single file. The task ledger at `pm/tasks.md` is a single file containing many task blocks — Dataview can list the ledger itself, but per-task filtering requires either (a) migrating each task to its own file under `pm/tasks/<task-id>.md`, or (b) maintaining inline Dataview fields in the ledger. Default: open `pm/tasks.md` directly and use the tag pane or search to filter by gap code.

The query below activates if tasks migrate to per-file layout:

```dataview
TABLE WITHOUT ID
  file.link AS "Task",
  gap_trigger AS "Gap",
  to AS "Agent",
  priority,
  status,
  created
FROM "pm/tasks"
WHERE type = "task" AND gap_trigger AND status != "done"
SORT priority ASC, created DESC
```
