---
title: "TurboQuant"
url: https://arxiv.org/abs/2504.19874
author:
  - "[[Amir Zandieh]]"
  - "[[Vahab Mirrokni]]"
  - "[[Google Research]]"
published: 2026-03-24
created: 2026-03-28
categories:
  - "[[Machine Learning]]"
topics:
  - "[[KV cache quantization]]"
tags:
  - turboquant
  - kv-cache
  - quantization
  - google-research
  - iclr-2026
type: paper
source: arxiv
status: complete
---

**TurboQuant** is a KV cache quantization algorithm from Google Research presented at ICLR 2026. It combines **PolarQuant** and **QJL** to compress transformer key-value cache tensors to 3-bit with zero accuracy loss, achieving up to 8× inference speedup on H100 GPUs and 6× memory reduction.

PolarQuant is also published separately at AISTATS 2026. QJL (Quantized Johnson-Lindenstrauss) is published at AAAI 2025.

## Core Algorithm

TurboQuant = PolarQuant (main bits) + QJL (1-bit residual correction)

### PolarQuant

1. Apply a random orthogonal rotation (Hadamard × random signs, or QR decomposition) to each KV vector
2. After rotation, each coordinate follows Beta((d-1)/2, (d-1)/2) — a known, concentrated, symmetric distribution
3. Build a Lloyd-Max codebook offline from this known distribution — no calibration data, no per-block normalization constants
4. Quantize each coordinate independently using the precomputed codebook

**Key property**: Traditional quantization stores calibration constants (zero-point, scale) per block, adding 1–2 bits overhead. PolarQuant's angle distributions are analytically known → zero overhead.

### QJL (Quantized Johnson-Lindenstrauss)

- Projects quantization residual to 1-bit sign via Johnson-Lindenstrauss transform
- Creates an unbiased inner-product estimator for the attention score
- Zero memory overhead; requires a custom attention kernel to realize benefit
- Only materially useful at 2–3 bit quantization (adds ~9% error reduction); negligible at 4-bit

## Benchmarks

| Metric | Value |
|--------|-------|
| KV cache compression | 6× |
| Attention speedup (4-bit vs 32-bit, H100) | 8× |
| Min bit width (zero accuracy loss) | 3-bit |
| Training required | None |
| Benchmarks passed | LongBench, Needle-in-a-Haystack, ZeroSCROLLS, RULER, L-Eval |

## Production Deployment Findings

From [[turboquant-kv-quantization]] (~1,000 experiments, 4 model sizes):

### Model-size curve (bit-width recommendations)

| Model Size | Safe Bits | Compression |
|------------|-----------|-------------|
| < 1B       | 6–7       | 2.7×        |
| 1–4B       | 5–6       | 3.2×        |
| 4–10B      | 4         | 3.9×        |
| 10–30B     | 3–4       | 3.9–5.1×    |
| 30B+       | 3         | 5.1×        |

### Critical: Custom kernel is mandatory

HuggingFace transformers forces `dequantize-requantize` at every attention call via `DynamicCache.update()`. This makes TurboQuant **3.7× slower** than FP16 baseline and uses **more** memory (double-buffering during dequantization). Custom kernels (Triton/Rust Dendrite/CUDA) that operate directly on quantized indices are non-negotiable.

### Deployment recipe

1. Keys-only quantization first (2× compression, safe on all model sizes)
2. Full K+V after per-model validation (3.88× compression)
3. Custom kernel — Triton, Dendrite, or CUDA
4. 10 Lloyd-Max iterations (converges identically to 1,000)
5. Skip QJL at 4-bit; activate only at 2–3 bit

### Engineering pitfalls (from [[TurboQuant From Paper to Triton Kernel in One Session]])

- **TurboQuant_prod misuse**: adding QJL correction back to the reconstructed vector injects noise (cosine drops to 0.69); use TurboQuant_mse for cache, TurboQuant_prod only in custom attention kernel
- **Python-loop Hadamard**: 1,024 CUDA kernel launches per vector → GPU stall; replace with single `x @ Q_T` matmul
- **DynamicCache subclassing**: brittle; patch `cache.update()` on stock instance instead

## Vector Search Application

Beyond KV cache: TurboQuant achieves superior 1@k recall vs PQ and RabbiQ baselines on vector search benchmarks (GloVe d=200), without codebooks or dataset-specific tuning. Relevant for semantic search at Google scale.

## Theoretical Foundation

MSE distortion is provably within a factor of ~2.7× of the information-theoretic lower bound. For a data-oblivious algorithm, this is essentially optimal. Both QJL (AAAI 2025) and PolarQuant (AISTATS 2026) have standalone theoretical proofs.

## Related Notes

- [[KV cache quantization]] — concept note: full PolarQuant derivation, NVFP4 comparison
- [[autoresearch - iteration methodology]] — turboquant-dgx used autoresearch for production config sweep (~1,000 experiments)
- [[TurboQuant Redefining AI efficiency with extreme compression]] — official Google Research blog
- [[turboquant-kv-quantization]] — production implementation report with model-size curve
- [[TurboQuant From Paper to Triton Kernel in One Session]] — PyTorch/Triton implementation, 5 engineering mistakes
- [[I spent 31 hours on the math behind TurboQuant]] — detailed mathematical derivation
- [[ChatGPT - TurboQuant autoresearch analysis]] — autoresearch implementation anatomy
