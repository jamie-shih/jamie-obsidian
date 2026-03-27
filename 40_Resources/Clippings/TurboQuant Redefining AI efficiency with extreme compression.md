---
title: "TurboQuant: Redefining AI efficiency with extreme compression"
source: "https://research.google/blog/turboquant-redefining-ai-efficiency-with-extreme-compression/"
author:
  - "[[Amir Zandieh]]"
  - "[[Vahab Mirrokni]]"
published: 2026-03-24
created: 2026-03-27
type: clipping
source_type: web
status: archive
categories:
  - "[[Machine Learning]]"
topics:
  - "[[TurboQuant]]"
  - "[[KV cache quantization]]"
tags:
  - clippings
  - turboquant
  - kv-cache
  - quantization
  - google-research
---

> [!abstract] Summary
> Official Google Research blog post introducing TurboQuant (ICLR 2026), PolarQuant (AISTATS 2026), and QJL. The post explains the memory-overhead problem with traditional vector quantization (calibration constants add 1–2 bits), then details how PolarQuant and QJL each achieve zero overhead. Covers LLM KV cache compression and vector search applications, with benchmark results on LongBench, Needle-in-a-Haystack, RULER, ZeroSCROLLS, and L-Eval.

> [!tip] Key Points
> - Traditional quantization overhead: calibration constants stored per block add 1–2 bits, partially defeating compression
> - **PolarQuant**: random rotation → polar coordinate transform; angle distributions are predictable so no normalization parameters needed; achieves zero overhead
> - **QJL** (Quantized Johnson-Lindenstrauss): reduces residual vector to sign bit (+1/−1); zero overhead; uses special estimator to maintain attention score accuracy
> - TurboQuant = PolarQuant (main bits) + QJL (1-bit residual correction)
> - Results: KV cache 3-bit, 6× memory reduction, 8× speedup on H100 (4-bit vs 32-bit), zero accuracy loss
> - Benchmarks: LongBench, Needle-in-a-Haystack, ZeroSCROLLS, RULER, L-Eval — tested on Gemma and Mistral
> - Vector search: superior 1@k recall vs PQ and RabbiQ baselines, without codebooks or dataset-specific tuning
> - Theoretically grounded: provably near information-theoretic lower bounds
> - Authors: Amir Zandieh (Research Scientist), Vahab Mirrokni (VP/Google Fellow), and collaborators at Google, Google DeepMind, KAIST, NYU

---

March 24, 2026

Amir Zandieh, Research Scientist, and Vahab Mirrokni, VP and Google Fellow, Google Research

We introduce a set of advanced theoretically grounded quantization algorithms that enable massive compression for large language models and vector search engines.

## How TurboQuant works

TurboQuant is a compression method that achieves a high reduction in model size with zero accuracy loss, making it ideal for supporting both key-value (KV) cache compression and vector search. It accomplishes this via two key steps:

1. **High-quality compression (the PolarQuant method)**: TurboQuant starts by randomly rotating the data vectors. This clever step simplifies the data's geometry, making it easy to apply a standard, high-quality quantizer to each part of the vector individually. This first stage uses most of the compression power (the majority of the bits) to capture the main concept and strength of the original vector.
2. **Eliminating hidden errors**: TurboQuant uses a small, residual amount of compression power (just 1 bit) to apply the QJL algorithm to the tiny amount of error left over from the first stage. The QJL stage acts as a mathematical error-checker that eliminates bias, leading to a more accurate attention score.

### QJL: The zero-overhead, 1-bit trick

QJL uses a mathematical technique called the Johnson-Lindenstrauss Transform to shrink complex, high-dimensional data while preserving the essential distances and relationships between data points. It reduces each resulting vector number to a single sign bit (+1 or -1). This algorithm essentially creates a high-speed shorthand that requires zero memory overhead. To maintain accuracy, QJL uses a special estimator that strategically balances a high-precision query with the low-precision, simplified data.

### PolarQuant: A new "angle" on compression

PolarQuant addresses the memory overhead problem using a completely different approach. Instead of looking at a memory vector using standard coordinates (X, Y, Z), PolarQuant converts the vector into polar coordinates. This results in two pieces of information: the radius (how strong the core data is) and the angle (the data's direction or meaning). Because the pattern of the angles is known and highly concentrated, the model no longer needs to perform the expensive data normalization step — it maps data onto a fixed, predictable "circular" grid rather than a "square" grid where boundaries change constantly.

## Experiments and results

Evaluated across LongBench, Needle In A Haystack, ZeroSCROLLS, RULER, and L-Eval using Gemma and Mistral. TurboQuant achieves optimal scoring performance in terms of both dot product distortion and recall while simultaneously minimizing KV memory footprint.

- 4-bit TurboQuant: up to 8× performance increase over 32-bit unquantized keys on H100 GPUs
- KV cache quantized to 3 bits with no training or fine-tuning required and zero accuracy loss
- Vector search: superior 1@k recall vs PQ and RabbiQ baselines on GloVe dataset (d=200)

## Looking ahead

TurboQuant, QJL, and PolarQuant are not just practical engineering solutions — they're fundamental algorithmic contributions backed by strong theoretical proofs, operating near theoretical lower bounds. Applications extend beyond KV cache compression to semantic vector search at scale (e.g. Google's search infrastructure).

---

*See also: [[TurboQuant]], [[KV cache quantization]], [[Machine Learning]]*
