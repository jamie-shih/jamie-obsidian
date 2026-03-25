---
name: ai-products
description: Curate AI product launches into digests under 40_Resources/Sources/ProductLaunches. Use for /ai-products or /start-my-day.
---
# AI product discovery

Fetch, deduplicate, and rank AI-related launches from multiple sources.

**Vault paths:** `40_Resources/Sources/ProductLaunches/YYYY-MM/` per `AGENTS.md`.

## Sources

| Source        | URL                                                                 | Notes              |
|---------------|---------------------------------------------------------------------|--------------------|
| Product Hunt  | `https://www.producthunt.com/feed`                                  | Filter AI-related  |
| Hacker News   | `https://hn.algolia.com/api/v1/search?tags=show_hn&numericFilters=created_at_i>TIMESTAMP` | Show HN, ~24h |
| GitHub Trending | `https://mshibanami.github.io/GitHubTrendingRSS/daily/python.xml` | Example feed       |
| Techmeme      | `https://techmeme.com/river`                                        | Announcements      |

## Workflow

1. **Cache:** If `40_Resources/Sources/ProductLaunches/YYYY-MM/YYYY-MM-DD-Digest.md` exists for today, reuse unless user wants refresh.

2. **Fetch** each source; extract name, URL, description, engagement signals.

3. **Filter** to AI-related (LLM, agent, ML, automation, etc.).

4. **Deduplicate** across sources; merge metrics.

5. **Rank** by relevance, engagement (normalize PH/HN/GH), content potential, recency.

6. **Digest:** See [TEMPLATE.md](TEMPLATE.md).

7. **Save**

   - `40_Resources/Sources/ProductLaunches/YYYY-MM/YYYY-MM-DD-Digest.md`  
   - `40_Resources/Sources/ProductLaunches/YYYY-MM/Raw/YYYY-MM-DD_ProductHunt-Raw.md`  
   - `40_Resources/Sources/ProductLaunches/YYYY-MM/Raw/YYYY-MM-DD_HackerNews-Raw.md`  
   - `40_Resources/Sources/ProductLaunches/YYYY-MM/Raw/YYYY-MM-DD_GitHub-Raw.md`

## Output format

**Manual:** Full digest.

**From /start-my-day:** Condensed bullets + wikilink to `[[40_Resources/Sources/ProductLaunches/…]]` digest.

## Error handling

- Partial source failure: continue; annotate.  
- Fewer than two sources: consider prior day with warning.  
- Empty: minimal “no new AI products” digest.

## Content angles

Same heuristics as before (tutorial, first-mover, deep dive, comparison, etc.).
