---
title: "I spent 31 hours on the math behind TurboQuant — so you don't have to"
source: "https://x.com/AliesTaha/status/2037272772305707405"
author:
  - "[[Alies Taha]]"
published: 2026-03-27
created: 2026-03-27
categories:
  - "[[Machine Learning]]"
topics:
  - "[[KV cache quantization]]"
  - "[[TurboQuant]]"
type: clipping
source_type: web
status: parsed
tags:
  - clippings
  - turbo-quant
  - polar-quant
  - kv-cache
  - quantization
  - llm-optimization
  - math
---

> [!abstract] 摘要
> BaseTen 工程師 Alies Taha 花 31 小時推導並實作 TurboQuant 的數學核心，以程式碼和可視化驗證每個步驟。文章從 KV cache 的記憶體瓶頸出發，解釋 NVFP4 的限制（bucket problem + calibration overhead），再完整推導 PolarQuant 的兩個關鍵數學事實（random preconditioning → Gaussian output；Gaussian vector norm 在高維集中於 √d），最終說明為何遞迴極座標轉換能讓每層的量化角度分布愈來愈集中於 π/4，從而在不需要校準資料的情況下預先計算最優碼本。

> [!tip] 重點摘錄
> - **KV cache 記憶體規模**：Llama-3.1-8B，128K context → **16 GB KV cache**（每 token × 32 層 × 8 KV heads × 128 維 × 2（K+V）× 2 bytes）
> - **NVFP4 的根本限制**：每個 block 需要 scale factor + zero-point（pure overhead）；一個 outlier 就破壞整個 block 的精度；需要校準資料（PTQ）或 runtime max-scan（在線量化付出效能代價）
> - **PolarQuant 的核心突破**：random preconditioning 讓任何向量的分量都服從 Gaussian，因此角度分布完全可預測 → 碼本可以**離線、解析地**預先計算，無需校準資料
> - **壓縮率計算**：128 維 FP16 token → 496 bits（level 1: 64×4bits + level 2: 32×2bits + level 3: 16×2bits + level 4: 8×2bits + 8 剩餘 radii×16bits）= **4.13× 壓縮**
> - **Triton kernel 效能**：最優化版本在 65K 和 512K sequence length 達到 cuBLAS 的 **~75%**；8K 以下受 kernel launch latency 主導，無差異；其他條件 cuBLAS 穩定快 50%
> - **結論**：與 NVFP4 的三點差異——無 per-block scale 開銷；非均勻 bucket（符合已知分布）；無需校準資料（free lunch，但需要更優化的 kernel 才能實用）

> [!note] 兩個數學事實（PolarQuant 的基礎）
> **Fact 1**：任何向量 x 乘以 random matrix S（i.i.d. Gaussian entries），輸出 S·x ~ N(0, ||x||² · I)
>
> **Fact 2**：d 維 Gaussian vector 的 norm 服從 generalized gamma 分布，在高維時集中於 √d（variance → 0）
>
> 組合效果：random preconditioning 後，KV cache 中每個分量都「如同」從相同的 N(0, σ²) 取樣，因此 arctan(x₂/x₁) 的分布完全已知，可離線建碼本。

> [!example] 遞迴極座標轉換的收斂直覺
> - Level 1：原始座標可能為負，角度範圍 [0, 2π)，centered at π/4
> - Level 2：radii 恆正，角度範圍 [0, π/2)，更集中於 π/4
> - Level 3+：每個 radius 總結更多原始分量，norm 的集中程度按 Fact 2 遞增
> - Level 7（128 維向量）：角度幾乎恆為 45°，理論上只需 1 bit

## 相關連結

- [[TurboQuant]] — paper 全覽與 benchmark
- [[KV cache quantization]] — 問題背景與解法對比
- [[autoresearch - iteration methodology]] — turboquant-dgx repo 用 autoresearch 做參數搜尋

## 原始內容

### KV Cache: The Problem

Every transformer-based LLM computes attention the same way. For each token, the model produces three vectors: a query (what am I looking for?), a key (what do I contain?), and a value (what information do I carry). Attention scores are computed as softmax(Q·K^T/√d)·V.

The trick that makes autoregressive generation fast is KV caching. Once a token's key and value vectors are computed, they never change for a given sequence. The problem: this cache grows linearly with sequence length. For Llama-3.1-8B with 32 layers, 8 KV heads, head dimension 128, and 128K context: that's 128,000 × 32 × 8 × 128 × 2 × 2 bytes = **16 GB of KV cache alone**. For a single user session.

### Quantization: Existing Solutions (NVFP4)

NVFP4 two-layer quantization: scan matrix → find global max → find per-block-of-16 max → divide by local max, divide scales by global max → cast to 4-bit bucket. Uses specialized cores to reconstruct scaling factors internally.

### The Bucketing Problem

Every quantization method is a mapping: continuous number → nearest bucket. The problem isn't the mapping — it's knowing where to place the buckets, which requires measuring data first. One outlier corrupts the entire block's precision.

What if we knew the distribution of our data ahead of time? What if we could guarantee all values cluster in a predictable, tight range?

### PolarQuant

Google Research argues they *can* manipulate data into a tightly clustered distribution.

**Fact 1:** Multiply any fixed vector by a random matrix with Gaussian entries. The output is a multivariate Gaussian centered at zero.

$$S \cdot x \sim \mathcal{N}(0, \|x\|_2 \cdot I_m)$$

**Fact 2:** If every coordinate of a vector is drawn from a standard bell curve, the length of that vector concentrates tightly around √d in high dimensions.

**Combined:** Pre-conditioning generates a random matrix S and multiplies it by our vector. Every coordinate of the result acts as though sampled from the same N(0, σ²). And the length of any such Gaussian vector concentrates tightly around √d.

### The Recursive Polar Decomposition

Group pairs of coordinates and convert each (x₁, x₂) to polar (r, θ). Store the angles. Take all radii to the next level. Repeat log(d) times.

Key insight: after preconditioning, both x₁ and x₂ are drawn from N(0, σ²), so arctan(x₂/x₁) is statistically centered at π/4. At level 2, we're taking arctan(r₂/r₁) where each r is a norm of a 2D sub-vector — guaranteed positive, so angles in [0, π/2]. As we recurse, each radius summarizes more coordinates, and Fact 2 guarantees its value concentrates more tightly. By level 7, angles are essentially constant at 45°.

The angle distribution at each level follows a known closed-form formula (Lemma 2 in the PolarQuant paper), which means codebooks can be computed analytically, offline, with no calibration data needed.

### Codebook Construction

Since we know the exact distribution angles will follow at each level, we can precompute optimal quantization bucket centroids using Lloyd's algorithm against the known PDF (not empirical data). Store cos and sin of each centroid in SMEM lookup tables. At inference time, quantization is just a lookup.

```python
codebooks = [
    build_codebook(n_bits=4, lo=0, hi=2*np.pi, level=0),  # level 1: 16 entries
    build_codebook(n_bits=2, lo=0, hi=np.pi/2, level=1),  # level 2: 4 entries
    build_codebook(n_bits=2, lo=0, hi=np.pi/2, level=2),  # level 3: 4 entries
    build_codebook(n_bits=2, lo=0, hi=np.pi/2, level=3),  # level 4: 4 entries
]
```

### Compression Math

Each 128-dimensional FP16 token (2,048 bits) → 496 bits after PolarQuant:
- Level 1: 64 angle indices × 4 bits = 256 bits
- Level 2: 32 indices × 2 bits = 64 bits
- Level 3: 16 indices × 2 bits = 32 bits
- Level 4: 8 indices × 2 bits = 16 bits
- Leftover radii: 8 × 16 bits = 128 bits
- **Total: 4.13× compression**

### TLDR: Differences from NVFP4

1. NVFP4 stores per-block scale factors. PolarQuant does not. No overhead.
2. NVFP4 uses uniformly spaced buckets. PolarQuant uses distribution-optimal buckets.
3. NVFP4 needs calibration data or runtime max-scan. PolarQuant precomputes everything analytically.

Caveat: the most optimized Triton kernel achieves ~75% cuBLAS speed, which is not yet production-ready. "A more optimized kernel is needed to make this competitive."
