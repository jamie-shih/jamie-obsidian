---
title: "Thread by @ai_muzi - autoresearch agent system design"
source: "https://x.com/ai_muzi/status/2037490168412750233"
author:
  - "[[@ai_muzi]]"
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
  - "[[Karpathy autoresearch]]"
tags:
  - clippings
  - autoresearch
  - agent-loop
  - karpathy
  - chinese
---

> [!abstract] Summary
> Reflection by @ai_muzi (a data scientist of 4 years) on Karpathy's autoresearch. The core observation: the loop that autoresearch automates — understand the domain, choose a model, tune hyperparameters, run training, read metrics, adjust, repeat — is exactly what data scientists do manually. The insight is that the same loop can be applied recursively to agent system design itself, not just ML training.

> [!tip] Key Points
> - The data scientist's work loop is: understand business → model selection → hyperparameter experiments → training loop → run → read metrics → adjust → repeat
> - autoresearch automates this loop for ML training: fixed 5-minute budget per experiment; modifies not just learning rate/batch size but training code itself (optimizer, attention pattern, model depth, training loop details)
> - System: propose experiment → run → keep if better → rollback if worse → continue
> - The most repetitive, time-consuming, pipeline-like layer is now automated
> - **Extension to agent systems**: apply the same loop to agent system design — let an agent search and iterate over: prompts, tool combinations, memory rules, routing, task decomposition, handoff structure, evaluation methods
> - The optimization target shifts from "model training" to "agent system design" — but the loop is identical
> - This makes the autoresearch loop recursive: an agent loop optimizing the parameters of another agent loop

---

**木子不写代码** @ai_muzi [2026-03-27](https://x.com/ai_muzi/status/2037490168412750233)

Karpathy 这个autoresearch开源项目，让我有些恍惚。

做过将近 4 年数据科学家/时间序列预测，当时很多 Data Scientist 和 ML Researcher 工作正在被替代，而且是被同行发明的工具替代。

过去数据科学家的工作，本质上就是这一套循环：

了解业务 → 选模型建模 → 实验超参数，模型深度，优化器选择 → 训练循环细节 → 跑训练 → 看指标 → 调整以上的策略 → 然后继续下一轮

而 autoresearch，它给了一个小但真实的 语言模型 训练环境，让它在固定的 5 分钟预算里反复做实验，而且它改的不只是 learning rate 或 batch size，它可以直接改训练代码本身，包括模型深度，优化器选择，attention pattern，训练循环细节，甚至模型结构的一部分。

然后系统自己跑实验，自己看结果，有效就保留，无效就回滚，再继续往前推进。

最重复，最耗时间，最像实验流水线的那一层，都被自动化了。

而且这件事对今天做 agent 的我们也很有启发，完全可以把同样的方法用到 agent 系统本身：

- prompt
- tool 组合
- memory 规则
- routing 方式
- 任务拆分
- handoff 结构
- 评估方法

跑一轮，看结果，保留更好的版本，继续迭代。

同一个循环，只是优化对象从 model training，变成了 agent system design。

---

*See also: [[autoresearch - iteration methodology]], [[Karpathy autoresearch]], [[AI Agents]], [[Machine Learning]]*
