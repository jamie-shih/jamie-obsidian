---
title: "TurboQuant: From Paper to Triton Kernel in One Session"
source: "https://dejan.ai/blog/turboquant/"
author:
  - "[[Dejan Simic]]"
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
tags:
  - clippings
  - turboquant
  - kv-cache
  - quantization
  - triton
  - implementation
---

> [!abstract] Summary
> A hands-on implementation report by Dejan Simic: building TurboQuant from scratch in PyTorch + Triton on Gemma 3 4B IT (RTX 4090) in one session. Three-layer architecture: core algorithm, Python KV cache integration, Triton fused kernel. Confirms the claims hold up in practice. Documents 5 concrete engineering mistakes encountered along the way.

> [!tip] Key Points
> - **Architecture**: Core (codebook + rotation) → Python KV cache wrapper (simulates accuracy impact, no memory savings) → Triton fused kernel (real memory + speed gains)
> - **Lloyd-Max codebook**: built once for (dim, bits) pair from Beta((d-1)/2, (d-1)/2) distribution; d=256 on Gemma 3; centroids cluster near zero
> - **Random rotation**: QR decomposition (not Hadamard) — mathematically equivalent, single matmul instead of 1,024 tiny CUDA ops; O(d²) but negligible for d=256
> - **Triton kernel trick**: pre-rotate query once, load uint8 indices (not fp16), centroid table fits in L1/L2, ~2× less HBM bandwidth → ~1.2× speedup on Q@K^T
> - **GQA handling**: `kv_head = q_head // gqa_ratio` — each KV head's uint8 data read twice (cheap), handles Gemma 3's 8Q/4KV heads
> - **Keys only compressed**: values stay fp16 — softmax@V is compute-bound not memory-bound at typical lengths
> - **Benchmark (Gemma 3 4B)**: fp16 baseline 17.7 tok/s; 4-bit fused 16.5 tok/s; 2-bit fused 17.7 tok/s identical output; 4MB VRAM delta (fused) vs 26MB (fp16)
> - **Cross-validation**: Prince Canuma's MLX implementation on Qwen 3.5 35B → same results (6/6 needle-in-haystack, 4.9x smaller KV at 2.5-bit)
> - **Mistake 1**: TurboQuant_prod (QJL correction added back to vector) destroys cosine sim (0.69) — use TurboQuant_mse only; reserve TurboQuant_prod for custom attention kernel
> - **Mistake 2**: Gemma 3 4B+ is multimodal — needs `Gemma3ForConditionalGeneration` + `AutoProcessor`, not `AutoModelForCausalLM`
> - **Mistake 3**: Python-loop Hadamard: 1,024 CUDA ops per vector → GPU stall; replace with single `x @ Q_T`
> - **Mistake 4**: Subclassing `DynamicCache` breaks; patch `cache.update()` on stock instance instead
> - **Mistake 5**: `processor.tokenizer.encode()` not `processor.encode()` for Gemma 3 multimodal processor

---

*See also: [[TurboQuant]], [[KV cache quantization]], [[Machine Learning]]*

---

*Implementing Google's KV cache compression algorithm on Gemma 3 4B and everything that went wrong along the way.*

---

## What Google Built

Every time a transformer generates a token, it computes attention over all previous tokens. The key-value (KV) cache stores those previously computed states to avoid redundant work. As sequences get longer, this cache becomes a serious memory bottleneck, it grows linearly with sequence length and consumes precious GPU memory that could otherwise be used for larger batches or longer contexts.

TurboQuant eliminates calibration overhead through a two-stage approach:

**Stage 1 — Random rotation + Lloyd-Max quantization.** After rotation, each coordinate's distribution becomes a known Beta distribution. Because the distribution is known analytically, you can precompute the optimal scalar quantizer (Lloyd-Max) once and reuse it for every vector. No per-block normalization constants, no data-dependent calibration, no training.

**Stage 2 — QJL residual correction.** 1-bit Quantized Johnson-Lindenstrauss transform on the quantization residual gives an unbiased inner product estimator. Requires a custom attention kernel — you cannot add the QJL correction back to the reconstructed vector (it injects noise, cosine drops to 0.69).

Theoretical backing: MSE distortion is provably within ~2.7× of the information-theoretic lower bound.

## Results Summary

### Core Algorithm (d=256 synthetic vectors)

| Bits | Cosine Similarity | Compression |
|------|-------------------|-------------|
| 2    | 0.940             | 15.5x       |
| 3    | 0.983             | 10.4x       |
| 4    | 0.995             | 7.9x        |

### End-to-End Generation (Gemma 3 4B IT, RTX 4090, 200 tokens)

| Config            | Avg tok/s | VRAM Delta |
|-------------------|-----------|------------|
| fp16 baseline     | 17.7      | 26 MB      |
| 4-bit Python path | 13.8      | 19 MB      |
| 4-bit FUSED       | 16.5      | 4 MB       |
| 2-bit Python path | 14.0      | 15 MB      |
| 2-bit FUSED       | 17.7      | 7 MB       |

The 2-bit fused path produces character-for-character identical output to fp16 on all three test prompts, at the same speed, with 3–6× less VRAM for the KV cache.

## Triton Kernel (Q@K^T speedup, RTX 4090)

| KV Length | Standard | Fused | Speedup |
|-----------|----------|-------|---------|
| 128       | 0.076ms  | 0.066ms | 1.15x |
| 512       | 0.061ms  | 0.050ms | 1.22x |
| 1024      | 0.061ms  | 0.052ms | 1.18x |
| 4096      | 0.062ms  | 0.051ms | 1.22x |

Cosine similarity vs PyTorch reference: 1.000000 (numerically exact).

## What's Next

- Value cache compression (requires second Triton kernel for softmax@V)
- Structured Hadamard rotation (O(d) memory instead of O(d²))
- Sub-byte packing (4 indices per byte for 2-bit → 4× reduction)
- Flash Attention integration (never materialize full attention matrix)
