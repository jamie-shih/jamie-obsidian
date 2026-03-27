---
title: "KV cache quantization"
created: 2026-03-28
categories:
  - "[[Machine Learning]]"
topics:
  - kv-cache
  - quantization
  - llm-optimization
  - transformers
tags:
  - 0🌲
  - kv-cache
  - quantization
  - llm-optimization
---

**KV cache quantization** is the practice of compressing the key-value tensors stored during transformer autoregressive generation, trading representational precision for memory bandwidth in exchange for higher throughput and longer feasible context lengths.

## The problem: KV cache is the memory bottleneck

In transformer attention, every token produces a key vector and a value vector. These are cached and reused for all future tokens in the same sequence — this is what makes autoregressive generation tractable. But the cache grows **linearly with sequence length**, and at scale the numbers become severe:

> Llama-3.1-8B · 32 layers · 8 KV heads · head dim 128 · 128K context · FP16 = **16 GB** of KV cache per session.

For multi-user serving, this bottleneck dominates GPU memory allocation. Every additional concurrent session multiplies this cost, making KV cache the primary constraint on serving throughput.

## Existing solution: NVFP4 two-layer quantization

NVIDIA's FP4 approach applies two-granularity scaling: a per-block-of-16 local maximum and a global matrix maximum. Values are divided by the local scale, scales are divided by the global scale, then both are cast to 4-bit buckets. Specialized cores reconstruct the scales during matrix multiply.

**Fundamental limitations of any block-scale approach:**
1. **Scale factor overhead** — every block carries full-precision normalization constants. Pure overhead that cannot be amortized.
2. **Outlier sensitivity** — one outlier in a block corrupts the precision of all 15 other values in that block.
3. **Calibration requirement** — optimal bucket placement requires either PTQ calibration data (quality degradation) or a runtime max-scan (performance cost on every forward pass).

## PolarQuant's insight: exploit known distributions

The [[TurboQuant]] paper (Google Research, ICLR 2026) introduces PolarQuant, which sidesteps the calibration problem entirely by constructing an analytically known distribution for the quantization targets.

**Two mathematical facts:**
1. Multiplying any vector by a random matrix with i.i.d. Gaussian entries produces a multivariate Gaussian output — regardless of the original vector's distribution.
2. In high dimensions, the norm of a Gaussian vector concentrates tightly around √d (variance → 0 as d → ∞).

**Consequence:** Apply a fixed random rotation matrix to each KV embedding (random preconditioning). After this step, every coordinate behaves as if drawn from N(0, σ²) — the same distribution. When you pair coordinates and compute arctan(x₂/x₁), the angle is statistically centered at π/4.

**Recursive polar decomposition:** Convert pairs of coordinates to polar (r, θ), store angles, feed radii to the next level. Repeat log(d) times. At each level, the radii summarize longer sub-vectors; by Fact 2, their norms concentrate more tightly, so the angles at each deeper level are even more sharply peaked at π/4.

This means the entire angle distribution at every level is known analytically, offline, before inference. Optimal codebooks (via Lloyd's algorithm on the known PDF) can be precomputed and stored in SMEM lookup tables. **No calibration data needed.**

## Compression example (d = 128)

| Level | Entries | Bits/entry | Total bits |
|-------|---------|-----------|------------|
| 1 (raw coords, full circle) | 64 angles | 4 | 256 |
| 2 | 32 angles | 2 | 64 |
| 3 | 16 angles | 2 | 32 |
| 4 | 8 angles | 2 | 16 |
| Residual radii | 8 values | 16 (FP16) | 128 |
| **Total** | | | **496 bits** |

Original FP16: 128 × 16 = 2,048 bits → **4.13× compression**.

## PolarQuant vs NVFP4 — three differences

| Dimension | NVFP4 | PolarQuant |
|---|---|---|
| Scale overhead | Per-block scale + zero-point | None |
| Bucket placement | Uniform | Distribution-optimal (Lloyd-Max on known PDF) |
| Calibration | Required (PTQ) or online max-scan | Not needed — analytically derived |

## Production deployment findings

From [[turboquant-kv-quantization]] (~1,000 experiments across 4 Qwen3 model sizes, Mistral-7B, autonomous agents):

### The kernel problem

Running TurboQuant through HuggingFace transformers is **3.7× slower** than FP16 baseline and uses **more** memory (2,477 MB vs 1,727 MB). The root cause: `DynamicCache.update()` forces dequantize-requantize at every attention call, introducing double-buffering overhead. A custom kernel (Triton, Rust Dendrite, or CUDA) that operates directly on quantized uint8 indices is non-negotiable.

Triton kernel progression (V1 → V3 via 51 autonomous iterations): 0.94× baseline → 8.4× speedup at seq=4K.

### The model-size curve

Vector-level cosine similarity (0.995 at 4-bit) does not guarantee generation quality on small models. Error compounds across layers (0.995^28 ≈ 0.86 effective cosine for a 28-layer model). Recommended bit-widths by model size:

| Model Size | Safe Bits | Compression |
|------------|-----------|-------------|
| < 1B       | 6–7       | 2.7×        |
| 1–4B       | 5–6       | 3.2×        |
| 4–10B      | 4         | 3.9×        |
| 10–30B     | 3–4       | 3.9–5.1×    |
| 30B+       | 3         | 5.1×        |

### Practical parameters

- **Codebook iterations**: 10 = 1,000 (converges in <10 iterations); default 100 wastes 90% compute
- **QJL**: zero benefit at 4-bit; +9% error reduction at 2–3 bit only
- **Keys-only path**: 2× compression, safe on all model sizes; full K+V requires per-model validation
- **Context scaling**: rotation matrix overhead ~50% at 4K tokens, drops to 7% at 16K — compression improves with sequence length

## Related notes

- [[TurboQuant]] — full reference: paper, algorithm, benchmark results, deployment recipe, engineering pitfalls
- [[autoresearch - iteration methodology]] — autonomous parameter sweep for quantization config (113 experiments overnight)
- [[ChatGPT - TurboQuant autoresearch analysis]] — detailed anatomy of the turboquant-dgx autoresearch implementation

## Sources

- [[I spent 31 hours on the math behind TurboQuant]] — full mathematical derivation with code
- [[TurboQuant Redefining AI efficiency with extreme compression]] — official Google Research blog
- [[turboquant-kv-quantization]] — production report with model-size curve and HF/Dendrite benchmarks
- [[TurboQuant From Paper to Triton Kernel in One Session]] — PyTorch/Triton implementation and engineering mistakes
