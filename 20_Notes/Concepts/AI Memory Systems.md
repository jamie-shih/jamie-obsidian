---
categories:
  - "[[AI Agents]]"
topics:
  - "[[Knowledge Management]]"
  - "[[Memory Systems]]"
  - "[[Context Management]]"
tags:
  - 0🌲
created: 2026-03-13
---
AI agents without persistent memory reset to zero every session. The fix isn't bigger context windows — it's structured memory that compounds across sessions.

## Three-Tier Memory Architecture

A practical pattern from [[Claude + Obsidian The Memory Stack That Compounds]]:

1. **Session Memory** — `.tmp` files in the working directory that capture current state, what worked, what failed, and what's left to do. Each session creates a new file to avoid polluting old context into new work.
2. **Knowledge Graph** — an [[Obsidian]] vault (or similar tool) where conventions, architecture decisions, and edge cases are stored as linked notes. The agent reads from this at session start instead of re-discovering.
3. **Ingestion Pipeline** — automated processing that turns raw session logs into durable knowledge graph entries, pruning noise and promoting reusable patterns.

## Key Insight

Cowan's research places active attention at 4±1 chunks. A 200k context window changes how much text the model can *scan*, not how much it can *know*. Structured external memory bridges this gap — the agent consults durable knowledge rather than relying on in-context recall.

## Related

- [[The Longform Guide to Everything Claude Code克勞德代碼全攻略長篇指南]] — token economics and session handoff patterns
- [[Perplexity Computer 深度解析：Sandbox Matrix 维护机制与快速任务执行的技术内幕]] — persistent memory with ~95% recall accuracy
