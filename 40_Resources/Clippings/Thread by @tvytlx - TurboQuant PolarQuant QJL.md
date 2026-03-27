---
title: "Thread by @tvytlx - TurboQuant PolarQuant QJL"
source: "https://x.com/tvytlx/status/2036681987583332362"
author:
  - "[[@tvytlx]]"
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
  - chinese
---

> [!abstract] Summary
> Chinese-language technical breakdown of TurboQuant by Xiao Tan (@tvytlx). Focuses on the irony of traditional quantization — calibration constants eat back the savings — and how PolarQuant eliminates this overhead via polar coordinate transformation. Emphasises that TurboQuant is provably optimal (near information-theoretic lower bounds).

> [!tip] Key Points
> - Traditional quantization stores calibration constants per block, adding 1–2 extra bits and partially defeating the savings
> - PolarQuant: Cartesian → polar coordinates; because angle distributions are known and concentrated, zero normalization parameters needed
> - QJL (Johnson-Lindenstrauss transform): compresses residual to 1-bit sign — also zero overhead
> - Combined result: 4-bit quantization 8× faster than 32-bit on H100; KV cache 6× smaller
> - Zero accuracy loss on LongBench and Needle-in-a-Haystack long-context benchmarks
> - 6× compression = same GPU handles 6× concurrent users
> - Provably optimal: operates near information-theoretic lower bounds

---

**Xiao Tan** @tvytlx 2026-03-24

Google Research 昨天发了 TurboQuant。

KV cache 压到 3-bit，精度零损失，H100 上推理快 8 倍。

方法拆解：

传统量化有个很讽刺的问题：压缩数据是为了省内存，但压缩过程本身要存一堆校准常数，反而多占 1-2 bit。省下的空间被自己吃回去一部分。

TurboQuant 的核心操作叫 PolarQuant：把向量从笛卡尔坐标系转成极坐标系。

听起来像高中数学。

但效果很实在：笛卡尔坐标下，每组数据范围不同，你必须额外存归一化参数。极坐标下，角度分布是已知的、高度集中的，不需要存任何额外信息。

一个坐标系的切换，把量化的隐性内存开销从"必须有"变成了"零"。

然后用 QJL（基于 Johnson-Lindenstrauss 变换的算法）把残差压到 1-bit，只保留正负号。同样零额外开销。

两步叠加的结果：

- 4-bit 量化在 H100 上比 32-bit 原始 key 快 8 倍
- KV cache 内存缩小 6 倍以上
- LongBench、Needle-in-a-Haystack 等长上下文基准上精度无损
- 不需要重新训练，不需要微调，即插即用

大家都在卷模型能力，但真正卡住 AI 大规模部署的，经常是这种基础设施层的瓶颈。

KV cache 的内存占用直接决定了你能跑多长的上下文、同时服务多少用户。6 倍压缩意味着同样的 GPU 能处理 6 倍的并发。

而且这组算法有严格的理论证明，逼近了信息论下界。不只是 work，是 provably optimal 级别的 work。

用 18 世纪的极坐标变换，解 2026 年的 AI 推理瓶颈。

---

*See also: [[TurboQuant]], [[KV cache quantization]], [[Machine Learning]]*
