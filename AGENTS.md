# AGENTS.md — Obsidian Vault Guide for AI Agents

## Purpose

This vault is a personal knowledge system for preserving, normalizing, and connecting knowledge. This is a knowledge base of Markdown notes, not a code project.

**AI Brain v2** aligns capture (Obsidian Web Clipper), AI processing (obsidian-skills, Defuddle), execution (official Obsidian CLI), and knowledge layers (numbered top-level folders).

Optimize for:

- Clarity and consistency
- Minimal disruption
- Reversible changes

## Information flow (v2)

1. **Capture** — Clipper writes to `00_Inbox/Clippings Queue/` (raw material, not finished knowledge).
2. **Parse** — Agents normalize frontmatter, link notes, optionally archive to `40_Resources/Clippings/`, draft in `30_Research/Active/`.
3. **Execute** — Use the official `obsidian` CLI for daily notes, search, append, and scripts in `99_System/Scripts/`.
4. **Use** — Evergreen and topic notes in `20_Notes/`, MOCs in `20_Notes/MOCs/`, Bases in `60_Bases/`.

## Core workflow

The default workflow for new content is:

1. Process new files in `00_Inbox/Clippings Queue/`.
2. Normalize frontmatter.
3. Generate tags and topics.
4. Add related internal wikilinks.
5. Produce reorganization suggestions.
6. Wait for user confirmation before moving, renaming, or creating derived notes.
7. Use safe, incremental edits over aggressive reorganization.

## Folder rules

### `00_Inbox/`

- **`Clippings Queue/`** — Web clipper output and raw captures. Preserve originals; normalize metadata and links here first.
- **`Fleeting Notes/`** — Short, unprocessed thoughts before routing elsewhere.

### `10_Daily/`

- One note per day. Naming: `YYYY-MM-DD.md`.
- Template: `50_Templates/Note Templates/Daily Note Template`.

### `20_Notes/`

- **`Concepts/`** — Evergreen ideas and synthesis (existing notes were migrated here as the default bucket; refile into Topics/Projects as needed).
- **`Topics/`** — Topic notes and thematic hubs (non-MOC).
- **`Projects/`** — Project-oriented notes.
- **`MOCs/`** — Category hubs and maps of content (formerly top-level `Categories/`). Keep pages lightweight; embed `60_Bases/*.base` where useful.

### `30_Research/`

- **`Active/`** — Working drafts and structured research before promotion to `20_Notes/`.
- **`Drafts/`** — Longer drafts.
- **`Canvases/`** — JSON Canvas files and visual maps.

### `40_Resources/`

- **`Clippings/`** — Optional archive of full originals after inbox processing.
- **`Sources/`** — Source materials that are not clippings queue.
- **`References/`** — External entities (books, tools, people, places, companies, sites).

### `50_Templates/`

- **`Note Templates/`** — Core Obsidian templates (daily, media, projects, etc.).
- **`Clipper Templates/`** — Web Clipper templates (article, repo, video, paper).
- Do not create ordinary notes here.

### `60_Bases/`

- Obsidian Bases (`.base` files). Do not rename or delete without checking `![[...]]` embeds and MOCs.

### `99_System/`

- **`Prompts/`** — Agent prompts (e.g. parse-clippings v2).
- **`Workflows/`** — Human-readable workflow maps.
- **`Scripts/`** — Shell helpers wrapping the Obsidian CLI.
- **`Dashboards/`** — Navigation dashboards (e.g. AI Brain Home).

### `Attachments/`

- Images, PDFs, and media. Do not rename aggressively; keep links valid.

## Decision rules for new clippings

### Case 1: Raw source material

- Keep in `00_Inbox/Clippings Queue/` until processed.
- Normalize metadata, tags, and wikilinks.
- Suggest derived notes; do not delete originals without instruction.

### Case 2: Reference-worthy entity

- Keep original in inbox or archive under `40_Resources/Clippings/` when appropriate.
- Suggest creating or updating a note in `40_Resources/References/`.

### Case 3: Idea worth synthesizing

- Keep original in inbox or archive.
- Suggest `20_Notes/Concepts/` or `20_Notes/Topics/`.

### Case 4: Category / MOC relevance

- Suggest updating the relevant page under `20_Notes/MOCs/`.

## Confirmation rule

Request user approval before:

- Moving notes out of `00_Inbox/Clippings Queue/` in bulk or when ambiguous.
- Renaming or deleting files.
- Creating multiple new notes.
- Restructuring MOC pages.
- Performing bulk edits.

Allowed by default: Safe metadata edits and non-destructive internal linking.

## Frontmatter conventions

Every note (except Daily notes) must use YAML frontmatter.

### Core structure

```yaml
---
categories:
  - "[[CategoryName]]"     # Wikilink to a MOC in 20_Notes/MOCs/
property1: value
property3: []
property4:
  - "[[Linked Item]]"
created: YYYY-MM-DD
tags:
  - tagname
---
```

### Optional clipping fields (compatible with Bases and filters)

Use alongside `categories` (do not replace it for indexed notes):

- `type` — e.g. `clipping`, `article` (scalar text).
- `source` — e.g. `web`, `github`, `paper`.
- `status` — e.g. `inbox`, `parsed`, `archive`.

### Critical rules

- **Categories:** Double-quoted wikilinks in a list: `"[[Books]]"`.
- **Related entities:** `"[[Name]]"` in lists.
- **Dates:** ISO `YYYY-MM-DD` without quotes.
- **Ratings:** Integer 1–10 where used.
- **Tags:** Lowercase, no `#`. Use `0🌲` for evergreen when applicable.
- **URLs:** Bare string unless special characters require quotes.
- **Empty values:** Blank scalars; use `[]` for empty lists.

### Property reference

- `categories`, `topics`, `author`, `url`, `published`, `status`, `created` — clippings and references.
- `rating`, `year`, `genre` — media.
- Other properties per existing note types in the vault.

## Linking conventions

- Internal links: `[[Note Name]]` (not Markdown links for internal targets).
- Frontmatter links: always `"[[Name]]"`.
- Embeds: `![[file.base]]` for Bases; images per vault rules.

## Obsidian Bases

Located in `60_Bases/`. Embed examples:

- `![[Clippings.base]]`
- `![[Reading List.base]]`
- `![[Topic Index.base]]`
- `![[Project Index.base]]`

## Content patterns

- **MOCs:** In `20_Notes/MOCs/`, tag with `categories` where applicable, embed relevant `.base` views.
- **Daily:** In `10_Daily/`, tag with `daily`, embed `Daily.base` from templates as needed.
- **Monthly:** Tag `monthly`, use `aliases` / `previous` / `next` per template.
- **Evergreen:** Title is the idea; tag `0🌲` when used.

## Prohibited actions

- Do not create notes inside `50_Templates/` or `60_Bases/`.
- Do not use Markdown-style links `[text](url)` for internal links.
- Do not add `#` to tags in frontmatter.
- Do not quote date values in frontmatter.
- Do not put attachments outside `Attachments/`.
- Do not modify `.obsidian/` unless the user asks (vault-wide migrations are an exception when requested).
- Do not delete or rename `.base` files without checking embeds.

## Git rules

- Track core config: `app.json`, `core-plugins.json`, `templates.json`, `daily-notes.json`, `types.json`, `graph.json`, `zk-prefixer.json`.
- Ignore: `.obsidian/plugins/`, `.obsidian/themes/`, `.obsidian/workspace.json`.
- Commits: Describe specific changes to notes or templates.
