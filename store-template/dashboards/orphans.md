# Orphans

Layer-2 files with **no upstream links and no downstream links**. Library extracts are allowed to start orphaned; everything else should either link or be deprecated.

**When non-empty:** send each to the Theorist (link it in) or PM (mark `status: rejected` or `status: superseded`).

```dataview
TABLE WITHOUT ID
  file.link AS "File",
  type,
  status,
  file.mtime AS "Last modified"
FROM "claims" OR "derivations" OR "arguments" OR "models" OR "notes"
WHERE (!links.upstream OR length(links.upstream) = 0)
  AND (!links.downstream OR length(links.downstream) = 0)
SORT file.mtime DESC
```
