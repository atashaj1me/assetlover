# Paper Readiness

Per-paper blocking issues. A paper is ready for `status: drafting` once every cited load-bearing claim reaches `status: accepted` and every argument thread targeting cited material is closed.

## Papers in play

```dataview
TABLE WITHOUT ID
  file.link AS "Paper",
  status,
  load_bearing_claims AS "Load-bearing claims",
  file.mtime AS "Last modified"
FROM "papers"
WHERE status != "submitted"
SORT status ASC
```

## Claims blocking a paper

Claims cited by at least one paper but still at `status: proposed` or `status: derived` (not yet `accepted`).

```dataview
TABLE WITHOUT ID
  file.link AS "Claim",
  status,
  links.downstream AS "Cited by"
FROM "claims"
WHERE status = "proposed" OR status = "derived"
SORT status ASC
```

## Open arguments targeting cited claims or derivations

```dataview
TABLE WITHOUT ID
  file.link AS "Argument",
  target AS "Target",
  rigor_level AS "Rigor",
  updated AS "Last updated"
FROM "arguments"
WHERE status = "open"
SORT updated ASC
```
