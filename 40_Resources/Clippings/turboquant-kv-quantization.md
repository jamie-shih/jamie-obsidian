---
title: "TurboQuant from Paper to Production: 1,000 Experiments, Four Model Sizes, One Uncomfortable Finding"
source: "https://ai.rundatarun.io/AI-Development-Agents/turboquant-kv-quantization"
author:
  - "[[Justin Johnson]]"
  - "[[AIXplore - Tech Articles]]"
published: 2026-03-25
created: 2026-03-27
type: clipping
source_type: web
status: archive
categories:
  - "[[Machine Learning]]"
topics:
  - "[[TurboQuant]]"
  - "[[KV cache quantization]]"
  - "[[autoresearch - iteration methodology]]"
tags:
  - clippings
  - turboquant
  - kv-cache
  - quantization
  - autoresearch
  - production
  - triton
---

> [!abstract] Summary
> Production implementation report: ~1,000 autonomous experiments across 4 Qwen3 model sizes (0.6B–32B) and Mistral-7B, plus a custom Rust inference engine (Dendrite). Validates TurboQuant's algorithm correctness but surfaces three uncomfortable production findings: vector-level cosine similarity (0.995) does not guarantee generation quality on small models; HuggingFace transformers makes TurboQuant 3.7× **slower** and uses **more** memory; and model size — not architecture — is the primary determinant of quantization robustness.

> [!tip] Key Points
> - **Algorithm confirmed**: 3.88x compression (FP16 → 4-bit), 0.995 cosine at 4-bit, 0.941 at 2-bit — matches paper exactly
> - **Model-size curve**: fragile at low bit-widths for small models; larger models absorb error gracefully
>   - 0.6B: 6–7 bits needed; 4–10B: 4 bits safe; 10–30B: 3–4 bits; 30B+: 3 bits
> - **Uncomfortable finding #1**: 0.995 cosine ≠ generation quality. Qwen3-0.6B breaks at 4-bit K+V. Cause: error compounds across 28 layers (0.995^28 ≈ 0.86 effective cosine); value quantization uses wrong loss function; small models can't average out error across heads
> - **Uncomfortable finding #2**: HF transformers + TurboQuant is 3.7× **slower** than HF FP16 and uses **more** memory (2,477 MB vs 1,727 MB). Root cause: `DynamicCache.update()` forces dequantize-requantize at every attention call, doubling buffer usage
> - **Uncomfortable finding #3**: Custom kernel (Dendrite/Triton) is non-negotiable; without it TurboQuant is a net negative
> - **Codebook iterations**: 10 = 1,000 (converges in <10); current default 100 wastes 90% compute
> - **QJL**: zero effect at 4-bit; only useful at 2–3 bit (+9% error reduction)
> - **Triton kernel journey**: V1 0.94× baseline (gather loop) → V2 1.21× (direct indexing) → V3 8.4× (grid-parallel + FP16 dot + adaptive blocks + cache hints + stride unrolling)
> - **Context scaling**: rotation matrix overhead is 50% at 4K tokens, drops to 7% at 16K — compression improves with sequence length
> - **Keys-only safe path**: 2× compression, preserves quality on all model sizes; full K+V needs per-model validation
> - **Cross-model validation**: Mistral-7B results identical to Qwen3 at 3–4 bit → algorithm is model-agnostic
> - **Qwen3-32B projection** (math, not measured): 1M tokens fits in 108 GB with TQ4; FP16 would need 236 GB (impossible on 128 GB)
> - **Autonomous agents**: 1,000 experiments overnight unattended; 8.4× kernel speedup found in 2 hours (vs 2–3 days manual)
> - **Deployment recipe**: custom kernel (Dendrite/Triton/CUDA) + model-size curve + keys-only first + 10 codebook iterations + skip QJL at 4-bit

---

## Model-Size Curve (Top-1 Accuracy, 15 eval prompts)

| Bits | 0.6B | 4B   | 14B  | 32B  |
|------|------|------|------|------|
| 2    | 13%  | 73%  | 80%  | 73%  |
| 3    | 13%  | 87%  | 93%  | 87%  |
| 4    | 53%  | 100% | 87%  | 93%  |
| 5    | 80%  | 100% | 93%  | 100% |
| 6    | 80%  | 100% | 100% | 100% |
| 7    | 100% | 100% | 100% | 100% |

## HF vs Dendrite Throughput (Qwen3-0.6B, context scaling)

| Context | HF FP16    | HF TQ6     | Dendrite TQ | Memory (HF FP16) | Memory (HF TQ6) |
|---------|-----------|-----------|-------------|-----------------|----------------|
| 16      | 15.3 tok/s | N/A        | 51.1 tok/s  | 1,727 MB         | 2,477 MB        |
| 256     | 64.5 tok/s | 30.8 tok/s | 46.7 tok/s  | 1,727 MB         | 2,477 MB        |
| 1024    | 54.7 tok/s | 18.3 tok/s | 36.4 tok/s  | 1,727 MB         | 2,477 MB        |
| 2048    | 46.4 tok/s | 15.3 tok/s | 26.7 tok/s  | 1,727 MB         | 2,477 MB        |

## Triton Kernel Progression

| Iteration | Modification      | seq=256 | seq=1024 | seq=4096 |
|-----------|------------------|---------|----------|----------|
| 0         | V1 gather loop   | 0.425ms | 0.758ms  | 4.022ms  |
| 8         | Grid-parallel    | 0.098ms | 0.122ms  | 0.314ms  |
| 22        | FP16 dot         | 0.062ms | 0.081ms  | 0.287ms  |
| 39        | Adaptive SK      | 0.048ms | 0.073ms  | 0.254ms  |
| 51 (final)| Cache hints      | 0.044ms | 0.069ms  | 0.254ms  |

## Qwen3-32B Context Scaling Projection

| Context | FP16 Fits? | FP16 Total | TQ4 Total | TQ4 Fits? |
|---------|-----------|------------|-----------|-----------|
| 128K    | Yes        | 85.5 GB    | 69.5 GB   | Yes       |
| 262K    | Yes        | 106.9 GB   | 75.1 GB   | Yes       |
| 524K    | No         | 149.9 GB   | 86.1 GB   | Yes       |
| 1M      | No         | 235.8 GB   | 108.3 GB  | Yes       |

---

*See also: [[TurboQuant]], [[KV cache quantization]], [[autoresearch - iteration methodology]], [[Machine Learning]]*
