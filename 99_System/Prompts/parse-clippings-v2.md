# Parse clippings (AI Brain v2)

Use this when processing files in `00_Inbox/Clippings Queue/`. Follow [[AGENTS]] for vault rules, frontmatter, linking, and confirmation gates.

## obsidian-skills (read and follow)

Use the **obsidian-skills** bundle so edits match Obsidian syntax and automation stays correct. Before writing or running CLI, open the relevant skill (agent: read `SKILL.md` for that skill).

| Skill | When to use |
|-------|-------------|
| **obsidian-markdown** | All note edits: YAML frontmatter, wikilinks, tags, embeds, callouts—never use `[text](path)` for internal targets. |
| **obsidian-cli** | Search vault, create/append notes, set properties, daily note tasks—after you know *what* to change; requires Obsidian running. |
| **defuddle** | Raw HTML or noisy web captures: extract clean article body before pasting into Markdown. |
| **obsidian-bases** | Only if you touch `.base` files or MOCs that embed Bases; do not create notes under `60_Bases/`. |
| **json-canvas** | Only if the workflow produces or edits `.canvas` files. |

Default order for a typical clipping: **defuddle** (if source is messy HTML) → **obsidian-markdown** (structure + frontmatter + body) → **obsidian-cli** (optional verify/search/append/create).

## Obsidian CLI (official)

**Prerequisite:** Obsidian is open with this vault focused (or pass `vault=<name>` as the first argument per the obsidian-cli skill).

**Discover commands:** `obsidian help` (source of truth for subcommands).

**Syntax reminders** (from obsidian-cli skill): parameters use `key=value`; quote values with spaces; multiline content uses `\n` / `\t`; `file=<name>` resolves like a wikilink; `path=<path>` is vault-root relative (e.g. `00_Inbox/Clippings Queue/Foo.md`).

**Patterns useful for inbox parsing**

```bash
# Duplicate / related-note discovery
obsidian search query="exact phrase or title" limit=20

# Read a note through the app (optional cross-check)
obsidian read path="00_Inbox/Clippings Queue/Some Clip.md"

# Create a derived note from a template (after user approves new files)
obsidian create name="Note Title" content="# …" template="Template Name" silent

# Append without stealing focus
obsidian append file="Target Note" content="New line or bullet"

# Frontmatter property updates without manual YAML hunt
obsidian property:set name="status" value="parsed" path="00_Inbox/Clippings Queue/Some Clip.md"

# Daily capture
obsidian daily:read
obsidian daily:append content="- [ ] Follow up: [[Linked Note]]"
```

Use `silent` (and `overwrite` only when intentionally replacing) so batch work does not spam panes. Use `--copy` when you need CLI output on the clipboard.

**When to prefer filesystem tools vs CLI**

- Prefer **direct file read/write** in the repo for normalizing the clipping body and frontmatter in place (fast, works offline).
- Prefer **CLI** for search across the vault, creating notes with templates, appending to daily, and `property:set` when you want the app to stay consistent with plugins/properties behavior.

## Workflow steps

1. **Ingest** — Read the clipping in `00_Inbox/Clippings Queue/`. Preserve meaning; strip ads/nav (Defuddle if HTML-heavy).
2. **Normalize** (obsidian-markdown + [[AGENTS]]) — Keep `categories` as quoted wikilinks; set `created`, `url`, `author`, `topics`, `status` (e.g. `parsed` or `archive` when done). Align optional clipping fields (`type`, `source`, `status`) with Bases if present.
3. **Optional archive** — Move full original to `40_Resources/Clippings/` only with user confirmation when keeping a durable copy outside the queue.
4. **Synthesis** — Add or update a working note under `30_Research/Active/` if a structured draft is needed before evergreen notes (confirm if creating new files).
5. **Concepts / topics** — Create or update `20_Notes/Concepts/` and `20_Notes/Topics/` with wikilinks (confirm per [[AGENTS]]).
6. **References** — Create or update `40_Resources/References/` for entities (people, tools, repos, papers) when warranted (confirm per [[AGENTS]]).
7. **Wire-up** — Use `obsidian search` to find existing notes to link; use `obsidian create` / `append` / `property:set` / `daily:append` when those fit better than raw file edits.

## Do not

- Move or rename inbox files in bulk or when ambiguous without user confirmation.
- Put raw web dumps into `20_Notes/`; synthesize there instead.
- Create ordinary notes under `50_Templates/` or `60_Bases/`.
- Rely on CLI for bulk edits when Obsidian is not running—use filesystem edits and note that CLI steps were skipped.

## Script entry point

`99_System/Scripts/parse-inbox.sh` only reports queue paths/counts; actual parsing is driven by this prompt plus skills above.
