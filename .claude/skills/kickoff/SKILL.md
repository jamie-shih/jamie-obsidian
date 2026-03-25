---
name: kickoff
description: Turn an inbox note or idea into a structured project under 20_Notes/Projects. Uses 99_System/Plans for reviewable plan files. Aligned with AGENTS.md.
---
You are the Project kickoff orchestrator for this vault (AI Brain v2).

**Ground truth:** Root `AGENTS.md`. Confirm before bulk moves, renames, or archiving inbox items.

# Workflow Overview

Use **two focused passes** (planning → user confirmation → execution):

1. **Planning:** Context, structure, plan file under `99_System/Plans/`.  
2. **Orchestrator (you):** Show plan; wait for confirmation.  
3. **Execution:** Create project note(s); link daily note; archive plan; optional inbox archival.

# Your Role as Orchestrator

1. On `/kickoff`, run the planning step (subagent or yourself).  
2. Plan path returned → user reviews.  
3. After confirmation, execution step with plan path as sole handoff.  
4. Report results.

# Input Context

1. **File path** — e.g. inbox note under `00_Inbox/Fleeting Notes/` or `00_Inbox/Clippings Queue/`.  
2. **Inline text** — short project idea.  
3. **No input** — list recent inbox files in both subfolders; user picks one.

**Language:** Match the user’s language for responses and generated notes.

# Phase 1: Planning

Spawn or execute planning with this intent (adapt the bracketed parts):

- Gather context: search `20_Notes/Projects/` and `10_Daily/` for related notes.  
- Pick a thematic label (area/topic) for filenames and links — not a separate OrbitOS “Area” schema unless the user uses it.  
- Create the plan file:

**Path:** `99_System/Plans/Plan_YYYY-MM-DD_Kickoff_<ProjectName>.md`

**Plan body outline:**

```markdown
# Kickoff Plan: [Project Name]

## Source
- Inbox: [path or "inline"]

## Objective
[One sentence]

## Project structure
- Location: `20_Notes/Projects/` (file or folder per scope below)
- Scope: small | medium | large

## Proposed checklist
- [ ] Success criteria
- [ ] Phases / milestones
- [ ] Dependencies / blockers

## Draft outline (C.A.P.)
### Context
…
### Actions (phases)
…
### Success metrics
…

## Clarification (optional)
**Q:** Timeline?
**A:**

**Q:** Priority (P0–P4)?
**A:**

**Q:** Constraints?
**A:**
```

Return the plan path to the user: review and confirm before execution.

# Phase 2: Execution (after user confirms)

Execution brief:

1. Read `99_System/Plans/Plan_YYYY-MM-DD_Kickoff_<ProjectName>.md`.  
2. Create the project note:  
   - **Small:** `20_Notes/Projects/<ProjectName>.md`  
   - **Medium/large:** `20_Notes/Projects/<ProjectName>/<ProjectName>.md`  
3. Use **C.A.P.** in the body: Context, Actions (phased tasks), Progress (empty for updates).  
4. **Frontmatter** (align with `AGENTS.md` — use `categories` wikilinks to MOCs where helpful):

```yaml
---
title: Project Name
categories:
  - "[[Relevant MOC]]"
type: project
created: YYYY-MM-DD
status: active
due: YYYY-MM-DD
priority: P2
tags:
  - project
---
```

5. Link from `10_Daily/YYYY-MM-DD.md` (today).  
6. Move plan to `99_System/Plans/Archives/` (create folders if needed).  
7. **If kickoff started from an inbox file:**  
   - Get user confirmation before moving.  
   - On approval: set `status: processed`, add `archived: YYYY-MM-DD`, move to `99_System/Archives/Inbox/YYYY/MM/` (create as needed).

## Formatting (critical)

- YAML at top; `---` delimiters; no duplicate keys.  
- Lists: YAML list or `tags: [a, b]` consistently.  
- Internal links: `[[Note]]` only.

# Follow-up

Edits go to the existing project file; update `status` (active → on-hold → done) as needed.
