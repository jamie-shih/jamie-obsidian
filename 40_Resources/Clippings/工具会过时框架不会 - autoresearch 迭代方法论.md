---
title: "工具会过时，框架不会 - autoresearch 迭代方法论"
source: "https://x.com/Lonely__MH/status/2036651579005194426"
author:
  - "[[Lonely]]"
published: 2026-03-23
created: 2026-03-27
type: clipping
source_type: web
status: archive
categories:
  - "[[AI Agents]]"
  - "[[Machine Learning]]"
topics:
  - "[[autoresearch - iteration methodology]]"
  - "[[Karpathy autoresearch]]"
tags:
  - clippings
  - autoresearch
  - frameworks
  - content-generation
  - chinese
---

> [!abstract] Summary
> "Tools become obsolete, frameworks don't." A Chinese-language accessible explanation of autoresearch, extended with two practical applications: a dual-layer AI content scoring system (rules checklist + reader perspective) and a content generation optimization loop. The key insight is that autoresearch is not an ML tool — it's a universal iteration framework applicable to any scoreable outcome. Contains a concrete A/B comparison showing a 33% → 62% quality improvement by iterating on evaluation criteria.

> [!tip] Key Points
> - **Core loop in one sentence**: change one thing → score → keep if better, rollback if worse → change next thing
> - The loop applies to anything with a scoring function: ad copy, cold emails, pricing, AI-generated content, any repeatable-but-variable task
> - **autoresearch's real contribution**: making single-experiment cost low enough for systematic iteration; 100 experiments/night = using volume to reduce variance, but only if the evaluation is rigorous
> - **Dual-layer scoring system**: Layer 1 = rules checklist (yes/no, objective, won't drift day-to-day); Layer 2 = reader perspective (subjective feel score); combined → decide: pass / targeted rewrite / full restart
> - **Why yes/no not 1-10**: objective criteria don't drift; "does the first sentence contain a specific number?" is a fact, not an opinion
> - **Practical result**: 6-criteria checklist → 33% quality gap (Skill vs no-Skill); expanded to 8 criteria → 62% gap
> - **Framework thinking vs tool thinking**: people without framework thinking see autoresearch as "an ML tool, not relevant to me"; people with it immediately map it to 10 applicable contexts
> - **The invariant**: tools become obsolete, the framework doesn't — Karpathy's real contribution is a methodology anyone can apply

---

## 核心逻辑只有一句话

Karpathy 的 autoresearch 核心逻辑：**改一个东西 → 打分 → 分高了保留，分低了回滚 → 再改下一个。**

把"训练代码"换成任何东西：
- 广告文案 → 改一个标题，测点击率，好的留着
- 冷启动邮件 → 改一句开场白，测回复率，好的留着
- 产品定价策略 → 改一个价格锚点，测转化，好的留着
- AI 生成的内容 → 改一条 prompt 规则，打分，好的留着

这是**一个通用的迭代框架**，不是 ML 工具。

## 双层打分系统（实践案例）

第一层，按规则逐条核查（yes/no checklist）：
1. 第一句话有没有具体数字或强反差？
2. 有没有用日常生活的比喻解释技术概念？
3. 有没有具体可验证的数字（不是"效果很好"这类空话）？
4. 有没有出现套话（"在当今AI飞速发展"、"改变游戏规则"）？
5. 结尾的互动问句够不够具体，用户能直接回答吗？
6. 字数在 150-600 字之间吗？

第二层，切换成"读者视角"，放下所有规则，只凭感受打分。

两层分数合并 → 直接通过 / 针对扣分项重写 / 整稿推倒重来。

## 数据结果

| Round | Skill | No Skill | Gap |
|-------|-------|----------|-----|
| 1 (6 criteria) | 100% | 66.7% | +33% |
| 2 (8 criteria) | 100% | 37.5% | +62% |

---

*See also: [[autoresearch - iteration methodology]], [[Karpathy autoresearch]], [[Experiment evaluation harness]], [[AI Agents]]*
