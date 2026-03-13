# AGENTS.md — Obsidian Vault Guide for AI Agents

## Purpose
This vault is a personal knowledge system for preserving, normalizing, and connecting knowledge. This is a knowledge base of Markdown notes, not a code project.

Optimize for:
- Clarity and consistency
- Minimal disruption
- Reversible changes

## Core Workflow
The default workflow for new content is:
1. Process new files in `Clippings/`.
2. Normalize frontmatter.
3. Generate tags and topics.
4. Add related internal wikilinks.
5. Produce reorganization suggestions.
6. Wait for user confirmation before moving, renaming, or creating derived notes.
7. Use safe, incremental edits over aggressive reorganization.

## Folder Rules

### Clippings/
Purpose: Raw captured material, articles, excerpts, highlights, and temporary inbox notes.
- Preserve original content.
- Normalize metadata, add links, and add tags.
- Do not delete original clippings.
- Do not move clippings automatically without explicit instructions.
- Suggest derived notes rather than aggressively creating them.

### Notes/
Purpose: Evergreen notes, personal understanding, synthesis, and project/research thinking.
- Notes represent interpretation and synthesis.
- Connect to other notes via wikilinks.
- Use concise, durable titles.
- Do not store raw source dumps here.

### References/
Purpose: External entities (books, papers, tools, people, places, companies, websites).
- Describe what an entity is.
- Create from clippings when they describe a reusable entity.
- Update existing reference notes rather than creating duplicates.

### Categories/
Purpose: Topic hubs, MOCs, overview pages, and navigation.
- Keep pages lightweight.
- Use short descriptions, links, embeds, and `.base` views.
- Do not overwrite hand-written summaries.
- Update existing category pages rather than creating new ones.

### Daily/
Purpose: One note per day.
- Naming: `YYYY-MM-DD.md`.
- Uses `Templates/Daily Note Template`.

### Attachments/
Purpose: Images, PDFs, and media assets.
- Do not rename aggressively.
- Preserve links from notes to attachments.
- Store all media files here.

### Templates/
Purpose: Reusable note templates and drafting structures.
- Do not overwrite templates unless asked.
- Keep templates minimal and reusable.
- Subfolder `Templates/Bases/` contains `.base` files (Obsidian Bases).
- Never create notes directly in this folder.

## Decision Rules for New Clippings

### Case 1: Raw source material
(Article text, excerpts, highlights, saved reading material)
- Keep in `Clippings/`.
- Normalize metadata and add tags/topics/wikilinks.
- Suggest derived notes.

### Case 2: Reference-worthy entity
(Person, company, tool, website, book, movie, paper, place, product)
- Keep original in `Clippings/`.
- Suggest creating or updating a note in `References/`.

### Case 3: Idea worth synthesizing
(Concept, framework, argument, method, explanation, recurring idea)
- Keep original in `Clippings/`.
- Suggest creating or updating a note in `Notes/`.

### Case 4: Category relevance
- If matching a topic hub, suggest updating the relevant note in `Categories/`.

## Confirmation Rule
Request user approval before:
- Moving notes out of `Clippings/`.
- Renaming or deleting files.
- Creating multiple new notes.
- Restructuring category pages.
- Performing bulk edits.

Allowed by default: Safe metadata edits and non-destructive internal linking.

## Frontmatter Conventions
Every note (except Daily notes) must use YAML frontmatter.

### Core Structure
```yaml
---
categories:
  - "[[CategoryName]]"     # Wikilink to Categories/ index page
property1: value           # Scalar values unquoted
property3: []              # Empty list
property4:
  - "[[Linked Item]]"      # List of wikilinks for related entities
created: YYYY-MM-DD        # Date as ISO string, no quotes
tags:
  - tagname                # Lowercase, no # prefix
---
```

### Critical Rules
- Categories: Always use double-quoted wikilinks in a list: `"[[Books]]"`.
- Related Entities: Use `"[[Name]]"` format (authors, directors, people, etc.).
- Dates: Use ISO `YYYY-MM-DD` without quotes.
- Ratings: Use integer 1-10 scale.
- Tags: Lowercase, no `#` prefix. Use `0🌲` for evergreen notes.
- URLs: Bare string, no quotes unless containing special characters.
- Images: URL string or wikilink `"[[image.jpg]]"`.
- Empty values: Leave blank for scalars; use `[]` for lists.

### Property Reference
- `categories`: multitext (wikilinks) - All notes
- `created`: date - Most notes
- `author`, `topics`, `url`, `published`: multitext/text/date - Clippings, books, posts
- `rating`, `year`, `genre`: number/multitext - Media (books, movies, games, etc.)
- `director`, `cast`: multitext - Movies, shows
- `loc`, `people`, `org`: multitext - Meetings, places, projects
- `status`: multitext - Projects, posts
- `last`: date - Last watched/visited (media, places)

## Linking Conventions
- Internal Links: Use wikilinks `[[Note Name]]`, not Markdown links.
- Frontmatter Links: Always double-quote `"[[Name]]"`.
- Body Links: Use bare `[[Note Name]]`.
- Embeds: Use `![[filename]]` for images; `![[file.base]]` for Bases.
- Display Text: Use `[[Note Name|display text]]`.
- Composability: Link liberally in body text to build the knowledge graph.

## Obsidian Bases (.base files)
Located in `Templates/Bases/`. These YAML files define database-like views.

### Structure Example
```yaml
filters:
  and:
    - categories.contains(link("Books"))
    - '!file.name.contains("Template")'
properties:
  note.author:
    displayName: Author
views:
  - type: table
    name: View Name
    order: [file.name, rating]
    sort: [{property: file.name, direction: ASC}]
```

### Usage
- Embed default view: `![[Books.base]]`
- Embed specific view: `![[Movies.base#Favorites]]`

## Content Patterns
- Category Index Pages: Located in `Categories/`. Tag with `categories`. Embed relevant `.base`.
- Daily Notes: Located in `Daily/`. Tag with `daily`. Embed `Daily.base`.
- Monthly Notes: Tag with `monthly`. Use `aliases` for month name; `previous`/`next` for navigation.
- Evergreen Notes: Title is the idea. Tag with `0🌲`.
- Body Style: Use `## Heading` (H2) for sections. Use `- ` for bullets and `- [ ]` for tasks.

## Prohibited Actions
- Do not create notes inside `Templates/`.
- Do not use Markdown-style links `[text](url)` for internal links.
- Do not add `#` prefix to tags in frontmatter.
- Do not quote date values in frontmatter.
- Do not put attachments outside the `Attachments/` folder.
- Do not modify `.obsidian/` config files unless asked.
- Do not delete or rename `.base` files without understanding downstream embeds.

## Git Rules
- Track core config files: `app.json`, `core-plugins.json`, `templates.json`, `daily-notes.json`, `types.json`, `graph.json`, `zk-prefixer.json`.
- Ignore: `.obsidian/plugins/`, `.obsidian/themes/`, `.obsidian/workspace.json`.
- Commits: Describe specific changes to notes or templates.
