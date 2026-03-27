---
title: "Thread by @Genzceo2k6 - TurboQuant overview"
source: "https://x.com/Genzceo2k6/status/2037403781449818122"
author:
  - "[[@Genzceo2k6]]"
published: 2026-03-27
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
---

> [!abstract] Summary
> A popular X thread that explains TurboQuant to a general audience. Google compressed LLM KV cache memory 6× with zero accuracy loss using PolarQuant + QJL. Key framing: this is runtime quantization of working memory, not weight quantization — and the two can be stacked.

> [!tip] Key Points
> - KV cache grows linearly with conversation length; TurboQuant shrinks it from 16-bit → 3-bit without retraining
> - PolarQuant rotates vectors into polar coordinates where distributions are predictable → zero normalization overhead
> - QJL cleans up residual error with a 1-bit correction (sign only)
> - Result: 8× speedup on H100s; memory chip stocks dropped within hours
> - Distinction: weight quantization = smaller model; KV cache quantization = longer context / more concurrency on same hardware
> - Both techniques can be stacked for compounded gains

---

**genzceo** @Genzceo2k6 [2026-03-27](https://x.com/Genzceo2k6/status/2037403781449818122)

Google just mass-compressed AI memory 6x with zero accuracy loss.

They call it TurboQuant.

The internet calls it Pied Piper.

What it actually does:

Your LLM's "working memory" (KV cache) grows linearly as conversations get longer.

Longer chat = more RAM eaten.

TurboQuant shrinks that cache from 16 bits → 3 bits.

No retraining. No fine-tuning. Just math.

Two-step trick:

→ PolarQuant rotates vectors into predictable distributions

→ QJL cleans up residual error with 1-bit correction

Result: 8x speedup on H100s.

Memory chip stocks dropped within hours.

This isn't weight quantization (making models smaller).

This is runtime quantization (making models remember more with less).

Stack both = smaller model + longer context on the same hardware.

The local LLM era just got real

---

*See also: [[TurboQuant]], [[KV cache quantization]], [[Machine Learning]]*
