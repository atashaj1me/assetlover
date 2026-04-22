# Open Arguments

Argument threads with `status: open`. Every open argument is a pending decision — either resolve it (convert to `converged`), park it (`parked` with re-open condition), or escalate it (`escalated` to PM).

**When non-empty before Writer starts drafting:** `paper-readiness.md` will flag any paper that cites a file targeted by an open argument. Close or park first.

```dataview
TABLE WITHOUT ID
  file.link AS "Argument",
  rigor_level AS "Rigor",
  target AS "Target",
  updated AS "Last updated"
FROM "arguments"
WHERE status = "open"
SORT updated ASC
```
