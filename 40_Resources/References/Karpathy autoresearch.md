---
title: "Karpathy autoresearch"
url: https://github.com/karpathy/autoresearch
author:
  - "[[Andrej Karpathy]]"
created: 2026-03-28
categories:
  - "[[Machine Learning]]"
  - "[[AI Agents]]"
topics:
  - autoresearch
  - agent-loop
  - experiment-automation
type: tool
source: github
status: reference
tags:
  - autoresearch
  - agent-loop
  - karpathy
  - open-source
---

**Karpathy autoresearch** is an open-source framework (~630 lines, MIT license) for autonomous scientific experimentation. An LLM agent proposes experiments, modifies code, evaluates results, and decides next steps — replacing the human researcher's iterative experimental cycle.

## Core design

The fundamental loop:

```
while budget > 0:
    hypothesis = LLM.propose(history, codebase)
    LLM.modify_code(hypothesis)       # arbitrary modifications
    result = run_benchmark()
    history.append((hypothesis, result))
    LLM.decide_next(result, history)
    budget -= 1
```

Key distinction from parameter-sweep tools: the LLM can modify *any part of the code*, not just a predefined configuration space. This enables genuine discovery — new algorithms, not just optimal hyperparameters.

## Positioning

- **AutoML analogy:** AutoML finds the best hyperparameters within a fixed model family. Karpathy autoresearch can change the model family itself.
- **AI scientist:** The framework is described as "coding agent + scientist" — it reasons about *why* results look a certain way, not just *that* they're better or worse.
- **Open-ended vs bounded:** This is the primary axis separating it from derivatives like [[ChatGPT - TurboQuant autoresearch analysis|turboquant autoresearch]], which uses the architecture's spirit but not its LLM execution layer.

## Usage in turboquant-dgx

The `turboquant-dgx` repo explicitly positions its `autoresearch/` directory as Phase 4 of its roadmap: after core library and kernel are stable, use autoresearch to find optimal production configuration. However, the turboquant implementation **does not integrate an LLM** — it is a parameter sweep that borrows the `program.md` agent-instruction pattern from Karpathy's design without the LLM execution layer.

## Related notes

- [[autoresearch - iteration methodology]] — synthesis of the methodology and comparison
- [[KV cache quantization]] — domain where turboquant applies this pattern
