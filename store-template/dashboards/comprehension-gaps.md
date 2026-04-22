# Comprehension Gaps

Concepts the Tutor has tagged `GAP` or `NEW` — areas where the author's understanding lags what the pipeline has produced under his name. Tier vocabulary is defined in `protocol/tutor-questionnaire.md` (SOLID / WORKING / FAMILIAR / GAP / NEW).

> **Dashboard note.** Dataview queries file frontmatter. The Tutor's tier map at `tutor/comprehension.md` is one file with many inline entries; Dataview cannot filter inside it. Default: open `tutor/comprehension.md` directly and use `Ctrl-F` for `tier: GAP` / `tier: NEW`.
>
> The query below activates if the tier map is decomposed into per-concept files under `tutor/concepts/` (the canonical layout — see `tutor-questionnaire.md` §Comprehension map):

```dataview
TABLE WITHOUT ID
  file.link AS "Concept",
  tier,
  last_assessed AS "Last assessed",
  related AS "Related material"
FROM "tutor/concepts"
WHERE tier = "GAP" OR tier = "NEW"
SORT last_assessed ASC
```
