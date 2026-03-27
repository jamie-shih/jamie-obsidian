---
title: "Reusable prompt workflow patterns"
created: 2026-03-28
categories:
  - "[[AI Agents]]"
topics:
  - prompting
  - productivity
  - llm-workflows
tags:
  - 0🌲
  - prompting
  - llm-workflows
  - productivity
---

A **reusable prompt workflow** is a prompt with a fixed input format and a fixed output format, designed to be run repeatedly for the same class of task. The value is not in any single output — it is in the system: predictability, automation, and the elimination of context-switching overhead.

## Core principle

> Same input format + same output format = automatable, predictable task.

Most knowledge work is not actually irreducible. A large fraction of "work" is the scaffolding around decisions: opening tabs, re-reading context, reformatting, writing first drafts. [[Context amnesia in LLM sessions]] means LLMs forget across sessions, but the *structure* of a task does not — and that structure is what a reusable workflow captures.

## Meta-patterns

Five structural patterns cover the majority of high-ROI use cases:

### 1. Research ingestion
Feed raw source material → extract ranked signal, contradictions, specific numbers, gaps. The critical constraint: *"If data is insufficient for any claim, say so."* Without it, models confabulate confidently.

### 2. Batch triage / filtering
Feed a large list (repos, candidates, items) in batches → evaluate each on fixed criteria → sort by value signal. Reduces a 1,000-item review to the top ~8% worth manual inspection. The most useful filter: recency ("no commits in 30+ days = skip").

### 3. Structured analysis (data / competitor / code review)
Upload or paste data → request specific output format (table + plain-English summary; severity-ranked issues; specific strengths + gaps). Key technique: add adversarial instructions ("Be harsh", "Don't say 'they have a strong brand'") to counteract the model's default politeness bias.

### 4. Content repurposing
Long-form → multiple short-form formats, or multiple short-form → long-form outline. Each output must work independently. This also works in reverse: a batch of short posts → find the connecting thread → draft a long-form article outline.

### 5. Reflection / synthesis loop
Periodic review: dump unstructured material (notes, bookmarks, half-baked ideas) → find patterns, identify strongest threads, produce a prioritized plan. At weekly cadence, this turns scattered captures into a directed content strategy. This is where an LLM moves from *tool* to *thinking partner*.

## Design heuristics

- **Give context about yourself, not just the subject.** A competitor analysis prompt that includes your own positioning produces actionable differentiation; without it, you get a generic SWOT.
- **Explicit anti-patterns beat positive instructions.** "Does not sound like a cold pitch template" outperforms "sound natural."
- **Scope-limit the output.** "3 real updates > 10 filler items" forces signal over volume. "Max 5 sentences" eliminates padding before it starts.
- **The 80% rule.** These workflows capture most of what matters. The remaining 20% surfaces through normal channels (notifications, conversations) anyway.

## Time economics

The ROI of reusable workflows is not just speed — it is attention budget. A 45-minute morning scroll replaced by a 5-minute briefing does not save 40 minutes of work; it saves 40 minutes of low-quality, high-distraction attention that degrades the rest of the day.

AI can handle roughly 60% of the work *surrounding* a job — first drafts, research, formatting, initial analysis. The remaining 40% (decisions about what to write, what to ship, what to trade) still requires a human, and freeing up attention for that 40% is the real return.

## Related notes

- [[Claude Code hooks and subagents]] — hooks and subagents as a structural form of reusable workflow at the agent-execution level
- [[Strategic compaction Claude Code]] — managing context budget across long Claude sessions; complements workflow design
- [[Multi-model meta-router]] — routing tasks to specialized models based on task type; the infrastructure layer beneath workflow patterns
- [[AI Memory Systems]] — why cross-session memory matters for workflows that span multiple sessions
- [[Claude Code longform practices]] — extended Claude Code session patterns that embed workflow thinking

## Source

- [[10 Claude Workflows That Save Me 10+ Hours a Week]] — original clipping with all 10 prompt templates
