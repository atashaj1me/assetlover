# Draft Derivations

Derivations still at `status: draft` — the audit checklist has not been closed. These cannot anchor a paper claim until they move to `status: audited`.

**When non-empty:** send to Mathematician for audit pass, or to Critic (L1/L2) if the underlying claim is load-bearing.

```dataview
TABLE WITHOUT ID
  file.link AS "Derivation",
  derives AS "Claim",
  from_model AS "Model",
  techniques,
  file.mtime AS "Last modified"
FROM "derivations"
WHERE status = "draft"
SORT file.mtime DESC
```
