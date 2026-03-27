---
title: "Thread by @lyc_zh - experiment evaluation harness"
source: "https://x.com/lyc_zh/status/2037303338522558467"
author:
  - "[[@lyc_zh]]"
published: 2026-03-27
created: 2026-03-27
type: clipping
source_type: web
status: archive
categories:
  - "[[AI Agents]]"
  - "[[Machine Learning]]"
topics:
  - "[[autoresearch - iteration methodology]]"
  - "[[Experiment evaluation harness]]"
tags:
  - clippings
  - autoresearch
  - evaluation
  - harness
  - experiment-design
  - chinese
---

> [!abstract] Summary
> Yucheng (@lyc_zh) reframes autoresearch: "100 experiments/night" is not about speed — it's about having 100 ways to be wrong while only guarding against one (slowness). The thread introduces a rigorous three-category taxonomy for experiment outcomes and argues that the evaluation harness design is more important than the experiment count. Contains the key aphorism: "The hardest part of optimization is not generating ideas. It's building a harness that can tell the difference between a real win, a quality regression, and a benchmark illusion."

> [!tip] Key Points
> - **Three categories of experiment outcomes**: (1) real win, (2) quality regression (you didn't measure it), (3) benchmark illusion (you made the problem easier, not the solution better)
> - Most teams cannot distinguish these three — they ship on metric gains and discover the problem months later
> - **Case study (GPU-poor engineer on Apple Silicon)**: split code into `prepare.py` (read-only, benchmark) and `inference.py` (editable, optimization target); dual quality gate: speed AND quality must both improve; rule explicitly blocking task simplification
> - **Real wins found**: replacing top-p sampling with argmax (10.8% speed gain on Qwen); removing 42 lines of redundant config
> - **Non-wins found**: KV cache quantization (either crashed or result within measurement noise)
> - **Three framework design lessons**: (1) isolate search space from evaluation benchmark — agent must not touch the test; (2) multi-dimensional quality gates prevent single-metric gaming; (3) distinguish "no effect" from "insufficient signal" — honest labeling matters
> - **Framework-first principle**: define what "winning" means before running a single experiment; this is boring but it's what makes experiments accumulate as knowledge instead of noise
> - The real contribution of autoresearch: making single-experiment cost low enough that you can use volume to replace variance — but only if the harness is rigorous

---

**YC (Yucheng)** @lyc_zh [2026-03-26](https://x.com/lyc_zh/status/2037303338522558467)

大多数人看 autoresearch，看到的是"100 个实验/晚"。我看到的是：100 种出错的方式，你只防住了速度慢这一种。

---

想法从来不是瓶颈。

真正的瓶颈是：这个实验跑完，我怎么知道它赢了？

一个优化「赢了」可能有三种情况：

1. 真的赢了（real win）
2. 质量退步了，但你没测到（quality regression）
3. 你把问题变简单了，所以分数高了（benchmark illusion）

大多数团队的实验流程，区分不了这三种。他们跑完实验，看指标涨了，就 ship。然后半年后搞不清楚为什么线上效果变差了。

---

一个「GPU 穷人」的案例：

- `prepare.py` 只读，锁死——考卷，agent 不能动题目本身
- `inference.py` 可改——答题区，agent 在这里自由发挥
- 双重质量门控：速度涨了不够，质量也不能掉
- 规则专门写死：任务变简单了，不算赢（比如 agent 发现把回答长度砍一半速度就快了——那是缩水，不是优化）

结论：

- ✅ 真正有效：top-p → argmax（Qwen 速度 +10.8%）；删 42 行冗余配置（速度不变但代码干净）
- ❌ 没用的：KV cache 量化（要么崩溃，要么提升淹没在测量误差里）；调各种参数（结果跟没做一样）

---

框架设计的三个教训：

1. **把搜索空间和评估标准完全隔离** — agent 不能改 benchmark
2. **多维度质量门控** — 只看 tokens/sec，agent 会缩减任务规模刷分；两个指标绑在一起，再加 sanity check
3. **区分「测量噪声」和「真实效果」** — 诚实标注这两种情况，才不会把可能有害的改动堆进系统里

---

> "The hardest part of optimization is not generating ideas. It's building a harness that can tell the difference between a real win, a quality regression, and a benchmark illusion."

任何需要持续迭代的工作，都应该贴在墙上。

---

*See also: [[Experiment evaluation harness]], [[autoresearch - iteration methodology]], [[Karpathy autoresearch]], [[AI Agents]], [[Machine Learning]]*
