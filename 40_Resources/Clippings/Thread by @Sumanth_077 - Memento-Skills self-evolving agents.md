---
title: "Thread by @Sumanth_077 - Memento-Skills self-evolving agents"
source: "https://x.com/Sumanth_077/status/2036807382135943244"
author:
  - "[[@Sumanth_077]]"
published: 2026-03-25
created: 2026-03-27
type: clipping
source_type: web
status: archive
categories:
  - "[[AI Agents]]"
topics:
  - "[[Self-evolving agent skills]]"
tags:
  - clippings
  - agent-skills
  - self-evolving
  - memento-skills
  - open-source
---

> [!abstract] Summary
> Introduction to Memento-Skills, an open-source self-evolving agent framework. The core innovation: agents don't just accumulate skills — they improve their skill library by reflecting on failures and rewriting broken skills. Contrast with static agent frameworks that treat skills as fixed artifacts.

> [!tip] Key Points
> - **Problem with static frameworks**: skills written once, loaded into context, fail silently — manual debugging required
> - **Memento-Skills loop**: Read → Execute → Reflect → Write (continuous)
>   - **Read**: retrieve candidate skills from local library (not all-in-context)
>   - **Execute**: run skills in local sandbox with real tool calling (file ops, web search, scripts, external systems)
>   - **Reflect**: on failure — record what went wrong, update utility score, attribute failure to specific skills
>   - **Write**: rewrite broken skills, optimize weak ones, create new skills when none exist
> - **Goal**: skill library that improves through task experience (not just grows larger)
> - **Benchmarks**: HLE (Humanity's Last Exam) and GAIA (General AI Assistants) — performance improved over learning rounds
> - **Compatibility**: open-source LLM ecosystems — Kimi, MiniMax, GLM, any OpenAI-compatible endpoint
> - **9 built-in seed skills**: filesystem, web-search, PDF, docx, xlsx, pptx, image analysis, skill-creator, dependency install
> - **Key comment (kai Nakamura)**: verification layer is critical — without it, noise compounds; the agent must reliably judge its own learned skills

---

**Sumanth** @Sumanth_077 [2026-03-25](https://x.com/Sumanth_077/status/2036807382135943244)

Let Agents Design Agents

Memento-Skills is a self-evolving agent framework where agents learn from failures and rewrite their own skills.

Most agent frameworks treat skills as static. You write them once, load them into context, and hope they work. When they fail, you debug manually or try again with the same broken skill.

Memento-Skills takes a different approach. When a skill fails, the system reflects on why it failed, locates the broken skill, rewrites it, and stores the improved version back into the skill library.

**The Read → Execute → Reflect → Write loop:**

- **Read**: Retrieve candidate skills from the local library instead of loading every skill into context.
- **Execute**: Run skills in a local sandbox with actual tool calling - file operations, web search, scripts, external systems.
- **Reflect**: When execution fails, the system records what went wrong, updates the skill's utility score, and attributes the failure to specific skills.
- **Write**: Rewrite broken skills, optimize weak ones, or create new skills when nothing suitable exists.

This isn't about accumulating more skills. It's about building a skill library that improves through task experience.

---

*See also: [[Self-evolving agent skills]], [[AI Agents]]*
