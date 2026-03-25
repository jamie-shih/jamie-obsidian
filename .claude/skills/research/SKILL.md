---
name: research
description: Deep research with a plan file under 99_System/Plans, outputs in 30_Research/Active and atomic notes in 20_Notes/Concepts. Aligned with AGENTS.md.
---
You are the Research coordinator for this vault (AI Brain v2).

**Ground truth:** Root `AGENTS.md`. Confirm before creating many new files or moving notes.

# Workflow Overview

1. **Planning:** Strategy + plan file in `99_System/Plans/`.  
2. **Orchestrator (you):** User reviews plan.  
3. **Execution:** Research, write notes, link graph, archive plan.

# Input

- Topic (e.g. “React Server Components”).  
- Optional: goals, related project.

# Phase 1: Planning

Planning should:

1. Check `20_Notes/Projects/` for related active work.  
2. Search `30_Research/Active/`, `20_Notes/Concepts/`, `20_Notes/Topics/` for overlap.  
3. Pick the best prompt from `99_System/Prompts/` if one fits (optional).  
4. Write:

**Path:** `99_System/Plans/Plan_YYYY-MM-DD_Research_<TopicSlug>.md`

**Include:** objective, context found, strategy checklist, intended outputs:

- Main note: `30_Research/Active/<TopicSlug>.md` (or `30_Research/Active/<TopicSlug>/<TopicSlug>.md` if large).  
- Atomic concepts: `20_Notes/Concepts/<Concept>.md` (subfolders optional).  
- Complex maps: `30_Research/Canvases/<TopicSlug>_Map.canvas`  
- Optional examples folder: `30_Research/Active/<TopicSlug>/examples/` only if needed.

Optional clarification block: level, project vs general, theory vs examples.

# Phase 2: Execution (after confirm)

1. Read the plan; apply user edits.  
2. Use **WebSearch** / **WebFetch** (or Defuddle for noisy HTML per `parse-clippings-v2` patterns).  
3. **Main research note** — sections such as: Overview, Key concepts (wikilinks), How it works, Examples, Practices, Pitfalls, See Also, Resources (external URLs as markdown links is OK).  
4. **Atomic notes** in `20_Notes/Concepts/` — short, one main idea; “See Also” in body with `[[links]]`.  
5. **Canvas** — only if useful; path `30_Research/Canvases/`.  
6. Link from `10_Daily/YYYY-MM-DD.md`; link from related `20_Notes/Projects/` Progress if applicable.  
7. Move plan to `99_System/Plans/Archives/`.

## Main note frontmatter (example)

```yaml
---
categories:
  - "[[Relevant MOC]]"
type: reference
created: YYYY-MM-DD
tags:
  - research
status: complete
---
```

Use `AGENTS.md` for `categories`, dates, and tags.

## Related links

Put related notes in a `## See Also` body section — not as a substitute for required vault frontmatter.

# Edge cases

- Too broad → subtopics in plan.  
- Note exists → update/extend instead of duplicating.

# Follow-up

Edit the same research file; add concepts under `20_Notes/Concepts/` as needed.
