---
categories:
  - "[[Products]]"
type:
  - "[[Apps]]"
url: https://www.perplexity.ai/hub/blog/introducing-perplexity-computer
created: 2026-03-13
---
Perplexity Computer is [[Perplexity]]'s autonomous AI execution engine that can perform complex, multi-step tasks using a Sandbox Matrix architecture. It orchestrates 19 AI models through intelligent routing, runs tasks in parallel across isolated E2B Firecracker micro-VMs, and supports persistent memory across sessions.

## Key Architecture

- **Sandbox Matrix** — distributed grid of isolated micro-VMs for parallel task execution
- **Multi-model routing** — 19 models with specialization-based task delegation (Opus for reasoning, Grok for speed, Gemini for research, etc.)
- **E2B Firecracker** — ~150ms boot time micro-VMs with real file systems, browsers, and 100+ connectors
- **Persistent memory** — ~95% recall accuracy across sessions with cross-model context

## Clippings

- [[Perplexity Computer 深度解析：Sandbox Matrix 维护机制与快速任务执行的技术内幕]]
