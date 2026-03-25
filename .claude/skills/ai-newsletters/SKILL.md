---
name: ai-newsletters
description: Curate AI newsletters into daily digests under 40_Resources/Sources/Newsletters. Use for /ai-newsletters or /start-my-day.
---
# AI newsletter curation

Fetch, deduplicate, and rank AI newsletter content into a daily digest.

**Vault paths:** Save under `40_Resources/Sources/Newsletters/YYYY-MM/` (see `AGENTS.md` — curated material belongs under `40_Resources/Sources/`).

## RSS sources

- **TLDR AI:** `https://bullrich.dev/tldr-rss/ai.rss`
- **The Rundown AI:** `https://rss.beehiiv.com/feeds/2R3C6Bt5wj.xml`

## Workflow

1. **Cache:** If `40_Resources/Sources/Newsletters/YYYY-MM/YYYY-MM-DD-Digest.md` exists for today, reuse or refresh only if the user asks.

2. **Fetch:** WebFetch both feeds; collect title, link, pubDate, description.

3. **Deduplicate:** Merge near-duplicate titles (~80%+ token overlap); keep richer description; note both sources.

4. **Rank** by AI/productivity relevance, recency, and novelty vs recent digests.

5. **Write digest:** See [TEMPLATE.md](TEMPLATE.md).

6. **Save files**

   - `40_Resources/Sources/Newsletters/YYYY-MM/YYYY-MM-DD-Digest.md`  
   - `40_Resources/Sources/Newsletters/YYYY-MM/Raw/YYYY-MM-DD_TLDR-AI-Raw.md`  
   - `40_Resources/Sources/Newsletters/YYYY-MM/Raw/YYYY-MM-DD_Rundown-AI-Raw.md`

## Output format

**Manual:** Full digest.

**From /start-my-day:** Condensed list + wikilink to full digest, e.g. `[[40_Resources/Sources/Newsletters/YYYY-MM-DD-Digest]]` or full path if filenames collide.

## Error handling

- One feed down: continue; note in digest.  
- Both down: offer yesterday’s file with a warning.  
- Empty feeds: minimal digest stating no new items.

## Frontmatter note

Use `AGENTS.md`: `created: YYYY-MM-DD` without quotes; optional `categories` wikilinks if you add these notes to a MOC.
