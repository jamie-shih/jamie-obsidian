---
title: "autoresearch — iteration methodology"
created: 2026-03-28
categories:
  - "[[Machine Learning]]"
  - "[[AI Agents]]"
topics:
  - autoresearch
  - agent-loop
  - experiment-automation
  - karpathy
status: active
tags:
  - research-draft
  - autoresearch
  - agent-loop
  - llm-optimization
---

## Core concept

**autoresearch** names both a specific framework and a general methodology: the automated loop of `score → change → re-score → record`, applied to any iterative optimization problem. The loop replaces a human researcher's experimental cycle with a script or agent that can run hundreds of iterations overnight.

The key question is *who controls the "change" step* — a fixed script, a random search, or an LLM agent with open-ended capabilities. This distinction separates the two main implementations below.

## Two implementations: a spectrum

### Karpathy autoresearch (original)

- **Repo:** `github.com/karpathy/autoresearch` (~630 lines, MIT)
- **Nature:** True LLM agent loop. An LLM (Claude or GPT) proposes experiments, modifies code arbitrarily (not constrained to a CONFIG block), reads results, reasons about them, and decides the next experiment.
- **Capability:** Open-ended. Can discover new methods, not just optimize existing parameters.
- **Loop structure:** LLM proposes → code is modified → benchmark runs → LLM reads output → LLM decides next step
- **Cost:** Requires LLM API calls per iteration; slower; non-deterministic

### turboquant-dgx autoresearch (simplified)

- **Repo:** `github.com/BioInfo/turboquant-dgx`
- **Nature:** Parameter sweep + logging system. A script (`batch_run.py`) uses regex to rewrite a `CONFIG` dict in `infer.py`, runs benchmarks, and records results to `results.tsv`.
- **Capability:** Bounded. Can only optimize within a fixed search space (`num_bits`, `quantize_values`, `codebook_iterations`, `use_qjl`, `qjl_projection_dim`, `eval_context`).
- **Loop structure:** Script modifies CONFIG → `subprocess.run(infer.py)` → parse JSON from stdout → append to TSV
- **Cost:** No LLM needed per iteration; fast; deterministic; reproducible

The turboquant `program.md` (agent instruction file) is explicitly modeled after Karpathy's architecture — it defines rules, tasks, observation format, and recording format — but it does not actually integrate an LLM into the execution loop. It is an *agent-instruction interface without an agent*.

## Structural comparison

| Dimension | Karpathy autoresearch | turboquant autoresearch |
|---|---|---|
| Experiment generation | LLM proposes | Fixed search space |
| Code modification | Arbitrary | CONFIG dict only |
| Result evaluation | LLM reasons | JSON parse |
| Decision-making | LLM decides next step | None (or very weak) |
| Exploration ability | High (open-ended) | Low (grid/random search) |
| Core identity | AI research agent | Automated benchmark runner |
| Cost per iteration | LLM API call | Subprocess only |

## Why the simplified version is a rational engineering choice

The turboquant approach is an appropriate trade-off for a specific phase of a project:

- **Known search space:** When the frontier is well-defined (which quantization parameters to tune), bounded search is more efficient than open-ended exploration.
- **Reproducibility:** Deterministic parameter sweeps produce auditable, reproducible results.
- **Phase gate:** turboquant's `CLAUDE.md` and `PROGRESS.md` place autoresearch in **Phase 4** — after core library and kernel are stable. It is *optimization*, not *discovery*.

The limitation is symmetric: it cannot discover genuinely new methods. It finds the best configuration within what the engineers already built.

## The general pattern: research loop automation

Both implementations share an abstract structure that generalizes beyond ML:

```
while budget > 0:
    hypothesis = generate_next_experiment(history)
    result = run_experiment(hypothesis)
    history.append((hypothesis, result))
    if result is better: keep
    budget -= 1
```

This loop is applicable to any domain where:
1. Experiments are cheap enough to automate
2. An objective metric exists
3. The search space is enumerable (bounded) or an LLM can propose plausible directions (open-ended)

The general loop requires a **rigorous evaluation harness**. Without one, the loop produces benchmark theater. See [[Experiment evaluation harness]] for the full taxonomy and design principles.

## Beyond ML: the framework applies everywhere

From [[工具会过时框架不会 - autoresearch 迭代方法论]], the core loop is domain-agnostic:

- Ad copy → change a headline, test click rate, keep if better
- Cold emails → change opening line, test reply rate, keep if better
- Pricing → change a price anchor, test conversion, keep if better
- AI content generation → change a prompt rule, score, keep if better

The invariant: tools become obsolete; the loop framework doesn't. Karpathy's real contribution is a methodology, not 630 lines of code.

Concrete result from content generation A/B: 6-criteria checklist → 33% quality gap (Skill vs no-Skill); expanded to 8 criteria → 62% quality gap. Adding criteria to the evaluation harness improved outcomes more than changing the generation itself.

## Extension to agent system design

From [[Thread by @ai_muzi - autoresearch agent system design]], the same loop can be applied to agent system design itself. The optimization target shifts from "model training" to "agent system parameters":

- Prompt templates
- Tool combinations
- Memory rules
- Routing configuration
- Task decomposition
- Handoff structure
- Evaluation methods

This makes the autoresearch loop recursive: an agent loop optimizing the parameters of another agent loop. The outer loop (autoresearch) optimizes the inner loop (the agent system).

## The evaluation harness problem

From [[Thread by @lyc_zh - experiment evaluation harness]], the critical failure mode of autoresearch-style frameworks is confusing three distinct experiment outcomes:

1. **Real win** — the optimization actually works
2. **Quality regression** — a hidden quality metric degraded and wasn't measured
3. **Benchmark illusion** — the problem was made easier, not the solution better

100 experiments/night without a rigorous harness accumulates 100 opportunities for these failures. The harness design is more important than the experiment count.

See [[Experiment evaluation harness]] for the full design framework and the "prepare.py / inference.py" isolation pattern.

## Open questions

- How does the Karpathy framework handle divergent experiments that make the codebase inconsistent?
- Can the turboquant approach be upgraded to use an LLM for the "evaluate + decide" step while keeping the deterministic execution layer?
- What is the minimum harness complexity needed to avoid benchmark illusion in agent system optimization?

## Related notes

- [[Karpathy autoresearch]] — reference entry for the original framework
- [[KV cache quantization]] — the domain turboquant autoresearch is applied to
- [[Experiment evaluation harness]] — rigorous design for evaluation: three-category taxonomy, isolation pattern, multi-dimensional quality gates
- [[ChatGPT - TurboQuant autoresearch analysis]] — detailed code anatomy of turboquant autoresearch

## Sources

- [[ChatGPT - TurboQuant autoresearch analysis]] — turboquant implementation anatomy + Karpathy comparison
- [[工具会过时框架不会 - autoresearch 迭代方法论]] — framework-as-universal-loop; dual-layer scoring; content generation A/B data
- [[Thread by @ai_muzi - autoresearch agent system design]] — recursive application: agent system design as the optimization target
- [[Thread by @lyc_zh - experiment evaluation harness]] — three-category evaluation taxonomy; harness design lessons; "GPU-poor engineer" case study
