---
title: "Experiment evaluation harness"
created: 2026-03-28
categories:
  - "[[AI Agents]]"
  - "[[Machine Learning]]"
topics:
  - experiment-design
  - evaluation
  - autoresearch
  - agent-loop
tags:
  - 0🌲
  - evaluation
  - experiment-design
  - agent-loop
---

An **experiment evaluation harness** is the set of measurement infrastructure, constraints, and decision rules that determine whether an experimental change constitutes a real improvement — as opposed to a quality regression or a benchmark illusion.

The design of the harness matters more than the number of experiments run. A poorly designed harness accumulates noise regardless of experiment volume; a well-designed harness makes every experiment a genuine signal.

## The three-category taxonomy

Any experiment outcome falls into exactly one of three categories (from [[Thread by @lyc_zh - experiment evaluation harness]]):

1. **Real win** — the target metric improved AND all quality constraints held AND the problem was not simplified
2. **Quality regression** — a secondary quality metric degraded that was not being tracked; the primary metric may have gone up
3. **Benchmark illusion** — the task was made easier rather than the solution better; the metric improved by shrinking scope rather than improving performance

> "The hardest part of optimization is not generating ideas. It's building a harness that can tell the difference between a real win, a quality regression, and a benchmark illusion."
> — @lyc_zh

Most teams cannot distinguish these three categories. They ship on metric gains and discover degradations months later in production.

## The isolation pattern

The benchmark must be immutable. Any harness where the optimization agent can modify the evaluation criteria conflates two distinct problems: solving the task and defining what "solving" means.

Canonical implementation:

- `prepare.py` — read-only; defines the task, inputs, and scoring; the agent must not touch this file
- `inference.py` (or equivalent) — fully editable; this is the optimization target

This pattern appears in:
- Karpathy's autoresearch (the benchmark runner is separate from the modifiable experiment code)
- The "GPU-poor engineer" case study (two files, explicit constraint that task simplification is not a win)
- Any rigorous A/B test framework (holdout set isolated from model training)

## Multi-dimensional quality gates

A single target metric is exploitable. If the only metric is throughput (tokens/sec), the agent will reduce output length or simplify the task. If the only metric is perplexity, the agent will trade speed for quality. Real improvements must satisfy a Pareto condition: improve on at least one dimension without regressing on any.

Minimum harness for LLM inference optimization:
- Primary: throughput metric (tokens/sec)
- Secondary: quality metric (BLEU, logit cosine similarity, or exact match on test prompts)
- Constraint: output length must not decrease (prevent task simplification)

For agent system design:
- Primary: task success rate
- Secondary: cost/latency
- Constraint: no cherry-picking evaluation prompts

## Distinguishing noise from effect

Some experiments don't fail — they produce an inconclusive result that the harness cannot resolve given measurement variance. This is a third outcome distinct from "no effect":

- **No effect**: the optimization was neutral; running more trials would confirm
- **Insufficient signal**: the effect (positive or negative) exists but the current measurement cannot detect it

An honest harness labels these distinctly. Marking an insufficient-signal result as "no effect" may allow a harmful change to accumulate in the system.

Practical rule: if the confidence interval on the improvement overlaps zero, label the result `inconclusive`, not `neutral`.

## Application to autoresearch

In the context of [[autoresearch - iteration methodology]], the harness design is the prerequisite — not an afterthought:

1. Define the three-category taxonomy for your specific domain before running any experiments
2. Implement search/benchmark isolation (prepare.py pattern)
3. Establish multi-dimensional quality gates
4. Decide the noise vs. inconclusive threshold
5. Only then launch the experiment loop

100 experiments with a rigorous harness accumulates 100 genuine signals. 100 experiments without one accumulates 100 opportunities for benchmark illusion.

## Generalization beyond ML

The harness pattern applies to any domain with repeatable experiments:

| Domain | Target metric | Hidden quality | Benchmark illusion risk |
|--------|--------------|---------------|------------------------|
| LLM inference | tokens/sec | output quality | shorten responses |
| Content generation | engagement rate | content quality | use simpler/clickbait topics |
| Product growth | DAU | retention, new user quality | push notification spam |
| A/B testing | conversion | user trust | reduce registration friction to attract lower-quality users |

The evaluation framework must be designed for the specific failure modes of its domain.

## Related notes

- [[autoresearch - iteration methodology]] — the optimization loop that requires this harness
- [[Karpathy autoresearch]] — original framework where harness design is implicit
- [[Thread by @lyc_zh - experiment evaluation harness]] — source: three-category taxonomy, isolation pattern, GPU-poor engineer case study
- [[工具会过时框架不会 - autoresearch 迭代方法论]] — source: dual-layer yes/no scoring system; why objective criteria don't drift
