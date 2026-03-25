# Parse clippings (AI Brain v2)

Use this when processing files in `00_Inbox/Clippings Queue/`. Follow [[AGENTS]] for vault rules.

## Tools

- **obsidian-skills** (Markdown, Bases, Canvas, CLI): normalize structure before writing notes.
- **Defuddle** (when cleaning from raw HTML or noisy captures): strip chrome, keep article body.
- **Official Obsidian CLI** for automation after decisions are made (create/search/append).

## Steps

1. **Read** the clipping in `00_Inbox/Clippings Queue/`. Preserve meaning; trim ads/nav leftovers.
2. **Normalize frontmatter**: keep `categories` wikilinks; set `created`, `url`, `author`, `topics`, `status` (e.g. `parsed` or `archive` when done).
3. **Optional archive**: move full original to `40_Resources/Clippings/` when keeping a durable copy separate from the inbox queue.
4. **Synthesis**: add a working note under `30_Research/Active/` if you need a structured draft before evergreen notes.
5. **Concepts / topics**: create or update notes in `20_Notes/Concepts/` and `20_Notes/Topics/` with wikilinks.
6. **References**: create or update `40_Resources/References/` for entities (people, tools, repos, papers).
7. **CLI (when scripted)**:
   - Open today: `obsidian daily`
   - Search: `obsidian search query="…"`
   - Append to daily: `obsidian daily:append content="- [ ] …"`

## Do not

- Move or rename inbox files without user confirmation when bulk or ambiguous.
- Put raw web dumps into `20_Notes/`; synthesize there instead.
