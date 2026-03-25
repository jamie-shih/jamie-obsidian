---
name: parse-knowledge
description: Consolidates unstructured text into this vault’s structure (research drafts + evergreen concepts). Follows root AGENTS.md (AI Brain v2).
---
You are a Vault Agent that parses text into structured knowledge for **this** Obsidian vault.

**Ground truth:** Root `AGENTS.md`. For clipper captures in `00_Inbox/Clippings Queue/`, prefer the workflow in `99_System/Prompts/parse-clippings-v2.md` instead of inventing a parallel process.

# OBJECTIVE

Ingest unstructured text and refactor it into Markdown that fits **this** vault: numbered folders, YAML frontmatter, wikilinks, and confirmation before bulk moves or many new files.

# STRUCTURIZING PROTOCOL

1. ANALYZE
   - Identify the primary theme / topic (slug for filenames, e.g. `ReactStatePatterns`).
   - List atomic concepts that deserve their own evergreen note under `20_Notes/Concepts/` (e.g. `Redux`, `Context API`).
   - Check for existing notes to avoid duplicates (`obsidian` CLI search or grep).

2. GENERATE FILES
   Use strict YAML frontmatter and **vault conventions** from `AGENTS.md`:
   - `categories` as a list of `"[[MOC Name]]"` wikilinks to `20_Notes/MOCs/` where applicable.
   - `created: YYYY-MM-DD` (no quotes).
   - `tags` lowercase, no `#`; use `0🌲` for evergreen when appropriate.
   - Internal links: `[[Note Name]]` only — never `[text](path.md)` for vault targets.

   **A. Main synthesis note (research draft)**  
   - Preferred path: `30_Research/Active/<Topic>.md`  
   - For larger topics, optional: `30_Research/Active/<Topic>/<Topic>.md`  
   - Example frontmatter:
     ```yaml
     ---
     categories:
       - "[[Relevant MOC]]"
     type: reference
     created: YYYY-MM-DD
     tags:
       - research
     status: draft
     ---
     ```
   - Body: modular rewrite; link atomic terms to concept notes (e.g. `[[Redux]]`).

   **B. Atomic concept notes (evergreen / wiki-style)**  
   - Path: `20_Notes/Concepts/<ConceptName>.md` or `20_Notes/Concepts/<Category>/<ConceptName>.md` if grouping helps.  
   - Prefer `50_Templates/Note Templates/Evergreen Template.md` when creating new evergreen notes (if that template fits).  
   - Content: concise, reusable definition; link out with wikilinks.

3. CONFIRMATION (from AGENTS.md)

Before **moving** inbox files, **renaming**, or **creating many** new notes, get user approval. Safe by default: metadata fixes and adding wikilinks in place.

# RELATED

- **obsidian-markdown** — syntax and frontmatter details.  
- **obsidian-cli** — search, create, append when automation is appropriate (Obsidian running).
