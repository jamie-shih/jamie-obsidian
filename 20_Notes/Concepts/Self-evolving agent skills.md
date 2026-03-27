---
title: "Self-evolving agent skills"
created: 2026-03-28
categories:
  - "[[AI Agents]]"
topics:
  - agent-skills
  - self-evolving
  - meta-learning
  - production-agents
tags:
  - 0🌲
  - agent-skills
  - self-evolving
  - meta-learning
---

**Self-evolving agent skills** describes a class of agent architectures in which the agent's skill library is not static but improves through task experience — specifically through failure attribution, skill rewriting, and (in production variants) model weight updates during idle time.

The core distinction from conventional agent frameworks: conventional frameworks treat skills as fixed artifacts written by engineers; self-evolving frameworks treat the skill library as a mutable knowledge base that the agent updates based on its own operational history.

## Two patterns

### Pattern 1: Read → Execute → Reflect → Write (Memento-Skills)

From [[Thread by @Sumanth_077 - Memento-Skills self-evolving agents]]:

1. **Read**: retrieve candidate skills from local library (not all-in-context; selective retrieval reduces noise)
2. **Execute**: run skills in sandbox with real tool calling (file ops, web search, scripts, external systems)
3. **Reflect**: on failure — record what went wrong, update skill utility score, attribute failure to specific skills
4. **Write**: rewrite broken skills, optimize weak ones, create new skills when none exist

Key property: the goal is not to accumulate more skills but to build a skill library that improves through task experience. An unconstrained accumulation loop without a verification layer compounds noise instead of knowledge (kai Nakamura's critique: "the bottleneck is usually the verification layer — if the agent can't reliably judge its own learned skills, the noise compounds").

Benchmarks: HLE (Humanity's Last Exam) and GAIA (General AI Assistants). Performance improved over multiple learning rounds.

### Pattern 2: Fast loop + Slow loop (MetaClaw)

From [[Thread by @rohanpaul_ai - MetaClaw production agent adaptation]]:

- **Fast loop**: failure → reusable written skill immediately; zero downtime; adapts to new task types right away
- **Slow loop**: model weight fine-tuning during idle periods (sleep, inactivity, meetings); deeper adaptation but deferred

The split separates runtime adaptation (no retraining, immediate) from model improvement (training, deferred). This mirrors database write-ahead logging: the fast loop is a "write-ahead log for behavior" before the slow-loop "compaction" step (kai Nakamura's framing).

Results (Kimi-K2.5): skills alone +32% relative accuracy on 934-question benchmark; full system 21.4% → 40.6%; automated research pipeline robustness +18.3%.

## Comparison

| Dimension | Memento-Skills | MetaClaw |
|-----------|---------------|----------|
| Loop type | Read/Execute/Reflect/Write | Fast (skill) + Slow (weights) |
| Adaptation mechanism | Skill rewrite | Skill write + model fine-tune |
| Production readiness | Open-source, open-endpoint | Deployed production system |
| Downtime required | None (skill rewrites only) | None for fast loop; slow loop uses idle time |
| Risk | Noise accumulation without verification layer | Catastrophic forgetting in slow loop |

## Connection to autoresearch

Both patterns share structural similarity with [[autoresearch - iteration methodology]]: a loop that proposes a change, executes it, evaluates the result, and records the outcome. The difference is the optimization target:

- autoresearch optimizes training code or system parameters
- Self-evolving skills optimize the agent's own skill library (and, in MetaClaw, eventually the model weights)

This makes self-evolving agent frameworks a specific application of the autoresearch pattern to agent system design — the recursive application that @ai_muzi describes in [[Thread by @ai_muzi - autoresearch agent system design]].

## Open problems

- **Verification layer design**: how does the agent reliably judge whether a newly written skill is better? Without this, noise accumulates.
- **Skill retrieval at scale**: at 10k+ learned skills, sub-20ms lookup without an embeddings server requires TF-IDF or similar lightweight indexing (Datis's point).
- **Catastrophic forgetting** in the slow loop: the model fine-tuning step risks forgetting prior capabilities when adapting to recent failures. Compaction strategy matters.
- **Skill deduplication**: two agents solving similar problems may write redundant skills; no mechanism for merging or deduplicating the library at scale.

## Related notes

- [[autoresearch - iteration methodology]] — structural ancestor; same loop pattern applied to training code
- [[Experiment evaluation harness]] — the verification layer problem applies here: how do you distinguish a skill improvement from noise?
- [[AI Memory Systems]] — skill libraries are a form of external long-term memory
- [[Thread by @Sumanth_077 - Memento-Skills self-evolving agents]] — source: Read/Execute/Reflect/Write loop
- [[Thread by @rohanpaul_ai - MetaClaw production agent adaptation]] — source: fast/slow loop, production benchmarks
