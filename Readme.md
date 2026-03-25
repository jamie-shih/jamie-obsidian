# jamie-obsidian

Personal [Obsidian](https://obsidian.md/) vault, originally derived from [Steph Ango’s vault template](https://github.com/kepano/kepano-obsidian) (see [How I use Obsidian](https://stephango.com/vault)).

## AI Brain v2 layout

This vault uses **numbered top-level folders** so capture, research, notes, resources, templates, bases, and system files stay distinct:

| Area | Path | Role |
|------|------|------|
| Inbox | `00_Inbox/` | Clipper queue + fleeting notes |
| Daily | `10_Daily/` | Dated notes |
| Notes | `20_Notes/` | Concepts, Topics, Projects, MOCs |
| Research | `30_Research/` | Active work, drafts, canvases |
| Resources | `40_Resources/` | References, archived clippings, sources |
| Templates | `50_Templates/` | Note templates + Clipper templates |
| Bases | `60_Bases/` | Obsidian Bases (`.base`) |
| System | `99_System/` | Prompts, workflows, scripts, dashboards |

**Flow:** Web Clipper → `00_Inbox/Clippings Queue/` → AI parse (see `99_System/Prompts/parse-clippings-v2.md`) → `30_Research/Active` / `20_Notes/` / `40_Resources/` → automation via official [Obsidian CLI](https://obsidian.md/cli) and `99_System/Scripts/`.

**Dashboard:** `99_System/Dashboards/AI Brain Home.md`

**Agent rules:** [[AGENTS]]

## Get started (original template)

1. Clone or copy this vault folder.
2. Open Obsidian and open the folder as a vault.
3. Configure **Obsidian Web Clipper** default path to `00_Inbox/Clippings Queue/` and pick templates from `50_Templates/Clipper Templates/` if desired.
