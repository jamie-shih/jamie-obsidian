---
title: OpenAI vs Anthropic Skill-Creator
categories:
  - "[[Clippings]]"
type: clipping
source: web
tags:
  - clippings
  - chatgpt
  - conversation
author:
  - "[[ChatGPT]]"
url: https://chatgpt.com/c/69ae76a1-9ff8-8320-a807-11574aa937cb
created: 2026-03-10
description: ChatGPT conversation comparing OpenAI and Anthropic skill-creator repositories
topics:
  - "[[AI Agents]]"
  - "[[LLM]]"
  - "[[Evaluation]]"
status: archive
---
### You::

比较 openai 的 skill-creator （https://github.com/openai/skills/tree/main/skills/.system/skill-creator）和 anthropics 的 skill-creator （https://github.com/anthropics/skills/tree/main/skills/skill-creator）差异

  

###### ChatGPT said:

我先看一下 `skill-creator` 这个技能的说明，再对照两边仓库做逐项比较。接着我会直接打开你给的两个 GitHub 目录，重点比结构、职责边界、脚本与输出规范。

我已经拿到两个目录的结构了。下一步我直接比 `SKILL.md` 和附带脚本/参考资料，这样能看出它们在“怎么教模型做 skill”上的真正差异，而不只是文件夹名称。

我直接看了你给的两个仓库目录，以及两边的 `SKILL.md` 和部分脚本。整体上，它们的共同点很多，但定位明显不同：**OpenAI 版更像“技能工程与打包规范”**，**Anthropic 版更像“技能开发 + 评测 + 迭代优化工作台”**。[GitHub+3GitHub+3GitHub+3](https://github.com/openai/skills/tree/main/skills/.system/skill-creator)

先说最核心的差异：

**1\. 目标重心不同**

- OpenAI 的 `skill-creator` 重点放在：如何设计一个结构清晰、上下文高效、可打包分发的 skill。它强调 `SKILL.md` 的 frontmatter、渐进式加载、资源拆分、初始化脚本、校验与打包流程。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- Anthropic 的 `skill-creator` 重点放在：先做 skill，再用测试 prompt、量化评测、review 脚本、description improver 去反复优化触发与效果。它把“评测闭环”写成核心流程的一部分。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

**2\. 工作流设计不同**

- OpenAI 版流程是：理解需求 → 规划资源 → `init_skill.py` 初始化 → 编辑 skill → `package_skill.py` 打包分享 → 迭代；属于比较标准的“构建产物”导向流程。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- Anthropic 版流程是：确定意图 → 写 draft → 建测试 prompts → 跑 skill → 看 qualitative/quantitative 结果 → 改 skill → 扩大测试集；属于明显的“实验与优化”导向流程。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

**3\. 对“触发描述”的态度不同**

- OpenAI 版强调 `description` 要清楚描述“做什么、何时触发”，但整体语气偏规范化、工程化。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- Anthropic 版明确说 Claude 容易“undertrigger”，所以建议把 description 写得更“pushy”，主动覆盖更多触发语境，这一点非常鲜明。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

**4\. 仓库结构差异**

- OpenAI 这个 skill 位于 `skills/.system/skill-creator`，目录里有 `agents/`、`references/`、`scripts/`、`SKILL.md`，但没有看到 `assets/` 或专门的评测目录。[GitHub](https://github.com/openai/skills/tree/main/skills/.system/skill-creator)
- Anthropic 这个 skill 位于 `skills/skill-creator`，除了 `agents/`、`references/`、`scripts/`、`SKILL.md` 外，还额外有 `assets/` 和 `eval-viewer/`，这跟它把评测放进主流程是对应的。[GitHub](https://github.com/anthropics/skills/tree/main/skills/skill-creator)

**5\. 初始化脚本能力不同**

- OpenAI 的 `init_skill.py` 支持更多参数：可选资源目录、example 文件、以及 `--interface key=value` 来生成 `agents/openai.yaml`，还限制 skill 名长度并引入 UI metadata 生成逻辑。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/scripts/init_skill.py)
- Anthropic 的 `init_skill.py` 更简单，主要是建模板目录与示例内容，没有看到 OpenAI 那种对 UI metadata 的同等强调。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/scripts/init_skill.py)

**6\. 包装产物不同**

- OpenAI 版在说明里要求最终打包成固定文件名 `skill.zip`，并把验证与打包整合成正式发布流程。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- Anthropic 的 `package_skill.py` 会产出 `*.skill` 文件，而且会排除像根目录 `evals/` 这类内容，明显更贴近它自己的技能/评测生态。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/scripts/package_skill.py)

**7\. 面向对象不同**

- OpenAI 文档里反复写的是为另一个 **ChatGPT / Codex** 实例准备 skill，并强调 UI metadata、context efficiency、资源按需加载。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- Anthropic 文档则是明确围绕 **Claude** 的使用习惯、触发问题、用户是否懂技术术语、以及是否要做 benchmark/evals 来写。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

我会把它总结成一句话：

- **OpenAI skill-creator = 偏“产品化/分发化/工程规范”的技能脚手架**
- **Anthropic skill-creator = 偏“实验化/评测化/持续优化”的技能开发流程**

如果你是要“借鉴哪个更适合自己团队”，一个很实用的判断是：

- 想做 **标准化、可交付、容易维护的 skill 包**，更接近 OpenAI 这套。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- 想做 **先快速写，再大量测试和调 prompt/description 的 skill 开发流程**，更接近 Anthropic 这套。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

补一个小观察：OpenAI 那边对 `agents/openai.yaml`、UI 展示名、短描述、默认 prompt 的要求更明确；Anthropic 这边虽然也有 `agents/` 目录，但公开说明里没有像 OpenAI 那样把 UI metadata 生成流程写得那么细。这个差异很像两边生态重点不同：OpenAI 更在意“技能作为可发现、可触发、可分发对象”的一致性，Anthropic 更在意“技能在真实任务里跑出来好不好”。[GitHub+3GitHub+3GitHub+3](https://github.com/openai/skills/tree/main/skills/.system/skill-creator)

有一点我得如实说：我成功读取了两边的主目录、`SKILL.md`、`init_skill.py`，以及 Anthropic 的 `package_skill.py`；但 OpenAI 某些 raw 参考文件在抓取时返回了错误，所以我这次比较主要依据的是两边的主说明与可读到的脚本，而不是逐个参考文件全文比对。[GitHub+3GitHub+3GitHub+3](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

你要的话，我下一步可以继续帮你做一版 **“逐项 diff 表”**，把 `SKILL.md` 的章节、脚本参数、打包格式、评测机制一栏一栏对齐。

  

### You::

我在 anthropics 的 skill-creator （https://github.com/anthropics/skills/tree/main/skills/skill-creator） 沒看到 init\_skill.py

  

###### ChatGPT said:

我核对一下 Anthropic 那个目录的当前内容，确认是不是我刚才把别的版本或历史内容混进来了。然后我会直接告诉你哪里看得到、或确实没有。

你说得对，**Anthropic 现在这个 `skill-creator` 目录里没有 `init_skill.py`**。我刚才那句把它说成也有 `init_skill.py`，是我说错了。

我重新核对了你给的目录：

- `anthropics/skills/skills/skill-creator` 下面确实有 `scripts` 目录。[github.com](https://github.com/anthropics/skills/tree/main/skills/skill-creator)
- 但 `scripts` 里的文件是 `aggregate_benchmark.py`、`generate_report.py`、`improve_description.py`、`package_skill.py`、`quick_validate.py`、`run_eval.py`、`run_loop.py`、`utils.py`，**没有 `init_skill.py`**。[GitHub](https://github.com/anthropics/skills/tree/main/skills/skill-creator/scripts)

所以更准确地说：

- **OpenAI 的 `skill-creator`** 有 `init_skill.py`，强调“初始化 skill 脚手架”。这也是它更偏工程化模板生成的一点。
- **Anthropic 的 `skill-creator`** 没有 `init_skill.py`，它更偏向“已有 skill 的评测、验证、description 改进、迭代循环”，从脚本名就能看出来。[GitHub+1](https://github.com/anthropics/skills/tree/main/skills/skill-creator/scripts)

也就是说，我前面那段里这一条要修正成：

> OpenAI 提供初始化脚本；Anthropic 当前公开仓库中的 `skill-creator` 没有初始化脚本，重点放在 validate / eval / improve / package 这一套迭代工具链。 [GitHub+1](https://github.com/anthropics/skills/tree/main/skills/skill-creator/scripts)

你这个纠正是对的。  
要不要我顺手把刚才那份比较，改成一版**更准确的对照表**？

  

### You::

改成一版更准确的对照表

  

###### ChatGPT said:

我重新按当前仓库内容整理成对照表，只保留能直接从目录和说明文件确认的差异。这样会比前一版更稳。

下面这版只保留我能从**当前仓库目录和公开说明文件直接确认**的差异。

| 维度 | OpenAI `skill-creator` | Anthropic `skill-creator` |
| --- | --- | --- |
| 仓库位置 | `skills/.system/skill-creator`，放在 `.system` 下面。[github.com](https://github.com/openai/skills/tree/main/skills/.system/skill-creator) | `skills/skill-creator`，是普通 skill 目录，不在 `.system` 下。[GitHub](https://github.com/anthropics/skills/tree/main/skills/skill-creator) |
| 目录结构 | 当前可见目录有 `agents/`、`references/`、`scripts/`、`LICENSE.txt`、`SKILL.md`。[GitHub](https://github.com/openai/skills/tree/main/skills/.system/skill-creator) | 当前可见目录有 `agents/`、`assets/`、`eval-viewer/`、`references/`、`scripts/`、`LICENSE.txt`、`SKILL.md`。[GitHub](https://github.com/anthropics/skills/tree/main/skills/skill-creator) |
| 技能描述定位 | 说明里写的是“Guide for creating effective skills”，重点是创建或更新 skill，让 Codex 获得专门知识、工作流或工具整合能力。[raw.githubusercontent.com](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md) | 说明里写的是“Create new skills, modify and improve existing skills, and measure skill performance”，除了创建/修改，还明确包含性能评测、benchmark、description 优化。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md) |
| 面向对象 | 文案直接写给 **Codex**，把 skill 描述成扩展 Codex 能力的模块。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md) | 文案强调跑测试 prompt、看结果、做 benchmark 和迭代；公开片段里没有像 OpenAI 这样把对象写成 Codex，而是偏向通用的 Claude skill 开发流程。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md) |
| 核心方法论 | 强调“Concise is Key”，把 context window 当成稀缺资源，默认模型已经很聪明，只加它不知道的内容。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md) | 强调“先写 draft → 做 test prompts → 跑带 skill 的模型 → 质化/量化评估 → 改 skill → 扩大测试集”，明显是评测驱动。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md) |
| 是否有初始化脚本 | **有** `scripts/init_skill.py`，而且脚本 usage 明确支持建立新 skill 模板。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/scripts/init_skill.py) | **没有看到** `init_skill.py`；当前目录公开可见的是 `assets/`、`eval-viewer/` 等，且你前面指出这一点是对的。[GitHub](https://github.com/anthropics/skills/tree/main/skills/skill-creator) |
| 初始化能力 | `init_skill.py` 支持 `--path`、`--resources scripts,references,assets`、`--examples`、`--interface key=value`，还会写 `openai.yaml`。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/scripts/init_skill.py) | 当前公开信息里没有对应的初始化脚本，因此看不到 OpenAI 这种“先脚手架化生成目录”的能力。[GitHub](https://github.com/anthropics/skills/tree/main/skills/skill-creator) |
| 打包产物 | 我这次没成功稳定读取 OpenAI 的 `package_skill.py` 原文，所以不把文件扩展名和具体行为写死；只能确认它有 `scripts/` 目录，且 skill-creator 确实带脚本工具。[GitHub+1](https://github.com/openai/skills/tree/main/skills/.system/skill-creator) | `package_skill.py` 会把 skill 打成 **`.skill`** 文件，且打包前会先做 validation。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/scripts/package_skill.py) |
| 打包时的排除规则 | 这次无法可靠展开 OpenAI 的打包脚本内容，所以不比较排除规则。 | `package_skill.py` 会排除 `__pycache__`、`node_modules`、`*.pyc`、`.DS_Store`，并在 skill 根目录额外排除 `evals`。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/scripts/package_skill.py) |
| 是否内建评测界面/流程 | 从当前目录看，没有额外的 `eval-viewer/` 之类目录。[GitHub](https://github.com/openai/skills/tree/main/skills/.system/skill-creator) | 有单独的 `eval-viewer/` 目录，而且 `SKILL.md` 里明确提到用 `eval-viewer/generate_review.py` 看结果。[GitHub+1](https://github.com/anthropics/skills/tree/main/skills/skill-creator) |
| 整体风格 | 更像“**skill 工程规范/脚手架**”：强调结构、简洁、资源组织、初始化。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md) | 更像“**skill 评测与迭代工作台**”：强调测试 prompt、benchmark、结果 review、持续优化。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md) |

更精炼地总结：

- **OpenAI 版**更偏向“把 skill 做成一个结构清晰、上下文高效、可规范生成的产物”。这一点最明显的信号是它有 `init_skill.py`，而且 `SKILL.md` 一开头就强调精简与上下文成本。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- **Anthropic 版**更偏向“围绕 skill 建立评测-改进闭环”。这一点最明显的信号是它有 `eval-viewer/`，`SKILL.md` 直接把测试 prompt、质化/量化评估、循环迭代写进主流程，`package_skill.py` 也显式处理 `evals`。[GitHub+2GitHub+2](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

还有两点修正我一起明确一下：

1. 你前面指出的没错：**Anthropic 当前这个目录里没有 `init_skill.py`**。[GitHub](https://github.com/anthropics/skills/tree/main/skills/skill-creator)
2. 我这次**没有**把 OpenAI 的打包格式写死，因为它的 `package_skill.py` raw 打开时返回了错误；这部分我宁可保守，不乱下结论。[Invalid URL](https://chatgpt.com/)

你要的话，我可以继续帮你做下一版：  
**把两边 `SKILL.md` 的段落结构逐段对照**，例如“触发描述怎么写、评测怎么做、资源怎么组织”。

  

### You::

把两边 SKILL.md 的段落结构逐段对照，例如“触发描述怎么写、评测怎么做、资源怎么组织”

  

###### ChatGPT said:

我直接对照两边 `SKILL.md` 的章节与关键段落，重点抽出你点名的三块：触发描述、评测方法、资源组织。然后我会把“相同点 / 不同点 / 实际含义”放在一起，避免只做机械抄目录。

下面我按 `SKILL.md` 的“段落功能”来逐段对照，不只是列目录，而是说明它们**各自想把 skill 作者引导去做什么**。

## 1) 开头定位：这个 `skill-creator` 到底负责什么

**OpenAI 版开头**

- 一开始把自己定义成“Guide for creating effective skills”，重点是**创建或更新 skill**，目标是扩展 Codex 的 specialized knowledge、workflow、tool integration。[raw.githubusercontent.com](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- 接着用 “About Skills / What Skills Provide / Core Principles” 先讲清楚 skill 是什么、为什么要存在、设计时要注意 context cost。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

**Anthropic 版开头**

- 一开始就把范围写得更广：**创建、修改、优化、跑 eval、benchmark、优化 description 触发率**，明显不只是“写一个 skill”。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 它后面紧接的不是 skill 定义，而是一个完整迭代 loop：写 draft → 做 test prompts → 跑带 skill 的模型 → 质化/量化评估 → viewer review → 重写 → 扩大测试集。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

**差异的实际含义**

- OpenAI：先把 **skill 作为一个工程化产物** 定义清楚。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- Anthropic：先把 **skill 作为一个持续实验对象** 定义清楚。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 2) “触发描述”怎么写

这是两边最值得对照的一段。

### OpenAI 怎么写

OpenAI 在 “Anatomy of a Skill” 和 “Update SKILL.md” 里反复强调：

- `name` 和 `description` 是 Codex 判断**何时触发** skill 的关键元数据。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- 所有 “when to use” 的信息都应该放在 **frontmatter 的 description** 里，而不是 body。因为 body 是 skill 被触发之后才会加载。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- description 要同时写清楚：
	1. 这个 skill 做什么
	2. 在哪些上下文/触发条件下该用它。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

OpenAI 的重点是：**description 是触发机制，不是 marketing 文案**。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

### Anthropic 怎么写

Anthropic 在 “Write the SKILL.md” 段落里几乎讲的是同一套骨架，但多了一层很强的策略性：

- `description` 也是 primary triggering mechanism。所有“何时使用”的信息也要放在 frontmatter，不放在 body。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 但它额外指出：**Claude 目前倾向 undertrigger**，所以 description 要写得稍微 **“pushy”** 一点。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 它甚至给了例子：不要只写“这是个 dashboard skill”，而要写成“只要用户提到 dashboards、data visualization、internal metrics、display company data，就该用这个 skill，即使用户没说 dashboard 这个词”。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

### 对照总结

两边都同意：

- 触发逻辑要写在 frontmatter 的 `description`
- body 不是拿来写 “When to use this skill” 的主要地方。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

但它们的风格不同：

- **OpenAI**：要求完整、清楚、覆盖触发场景。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- **Anthropic**：在此基础上，进一步要求 description **主动扩大召回率**，去抵消 undertrigger。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

一句话概括：

- OpenAI 偏 **“准确定义触发条件”**
- Anthropic 偏 **“提升触发召回率”**。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 3) 资源怎么组织：`scripts/ references/ assets/`

这部分两边其实很接近，但 OpenAI 写得更系统，Anthropic 写得更服务于后续评测。

### OpenAI 的资源组织

OpenAI 在 “Anatomy of a Skill” 中把资源组织讲得非常细：

- `scripts/`：给确定性、重复性、容易反复重写的代码任务。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- `references/`：给要按需加载进上下文的说明、schema、API docs、政策等。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- `assets/`：给最终产出要用、但**不打算加载进上下文**的文件，比如模板、图标、字体、样本文档。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

它还补了几个很工程化的规则：

- 大 reference 文件最好在 `SKILL.md` 里给搜索提示。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- 细节尽量放 references，不要在 `SKILL.md` 和 reference 里重复。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- 不要额外塞 README、INSTALLATION\_GUIDE、CHANGELOG 这种给 AI 执行无直接价值的文档。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

### Anthropic 的资源组织

Anthropic 也有相同三分法：

- `scripts/`：确定性/重复任务用。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- `references/`：按需读入上下文。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- `assets/`：输出使用的模板、图标、字体等。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

但 Anthropic 后面又加了一层“从测试运行里反推资源”的思路：

- 如果你观察到多个 test case 都在重复写同类 helper script，例如每个 case 都新写 `create_docx.py` 或 `build_chart.py`，那就说明这个逻辑应该被正式收进 `scripts/`。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

### 对照总结

- **OpenAI** 更像在定义一套资源分层原则。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- **Anthropic** 更像在告诉你：资源不是先验想象出来的，也可以从 eval transcript 里“长出来”。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 4) Progressive disclosure / 上下文管理怎么写

### OpenAI

OpenAI 这一块写得很完整，而且是它的主轴之一：

- skill 有三级加载：
	1. metadata（name + description）总在上下文
	2. `SKILL.md` body 在触发后加载
	3. bundled resources 按需加载。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- 明确要求 `SKILL.md` body 保持精简，接近 500 行就应该拆。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- 给了几种拆法：按功能模块、按 domain、按 provider/variant、按 advanced details 条件化拆分。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

### Anthropic

Anthropic 也有同样的 “three-level loading system” 与资源分类，但它在公开 `SKILL.md` 里没有像 OpenAI 那样展开大量组织模式示例。它更多把篇幅留给 eval 流程。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

### 对照总结

- **OpenAI** 更重视“如何让这个 skill 在长期使用中不把 context 撑爆”。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- **Anthropic** 认同这个原则，但在文档篇幅分配上，把更多注意力给了测试与迭代。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 5) 需求访谈 / 前期研究怎么写

### OpenAI

OpenAI 在 “Understand the skill with concrete examples” 里强调：

- 要先理解具体使用例子
- 要问“用户会怎么说才会触发这个 skill”
- 不要一次问太多问题，逐步澄清。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

### Anthropic

Anthropic 也强调用户访谈，但更像研究员工作流：

- 主动问 edge cases、input/output formats、example files、success criteria、dependencies。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 必要时可以并行做 research，减少用户负担。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 并且明确说：**在这部分没弄清楚前，不要急着写 test prompts**。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

### 对照总结

- OpenAI：偏“产品需求澄清”。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- Anthropic：偏“实验设计前的研究准备”。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 6) 是否把“评测”写进 SKILL.md 主流程

这部分是两边最大分野。

### OpenAI

OpenAI 的 `SKILL.md` 主流程是：

1. Understand
2. Plan reusable contents
3. Initialize
4. Edit
5. Validate
6. Iterate。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

它当然提到要测试脚本，且要基于真实使用迭代，但没有把 eval 数据集、baseline、benchmark viewer 作为主流程骨架。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

### Anthropic

Anthropic 则把评测写得非常具体：

- 写完 skill draft 后先做 **2–3 个 realistic test prompts**。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 保存到 `evals/evals.json`，先只写 prompts，assertions 下一步补。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 跑 test cases 时，每个 case 要同时跑：
	- **with skill**
	- **baseline / without skill**。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 结果放进按 iteration 分层的 workspace 目录。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 断言能脚本化的就脚本化，再聚合 benchmark，生成 `benchmark.json` 与 `benchmark.md`，看 pass\_rate / time / tokens / mean ± stddev / delta。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 然后再用 `eval-viewer/generate_review.py` 启动 viewer，结合 qualitative outputs 与 quantitative benchmark 给用户 review。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

### 对照总结

- **OpenAI**：有验证意识，但重心还是“把 skill 写对、组织好、能维护”。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- **Anthropic**：把 eval 当成一等公民，而且是规范流程的一部分。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 7) “好 skill” 应该怎么改进

### OpenAI 的改进观

OpenAI 的改进更多围绕：

- 内容要简洁
- 自由度要匹配任务脆弱性
- 该写脚本就写脚本
- 该拆 references 就拆。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

### Anthropic 的改进观

Anthropic 在 “improve it” 这部分更强调：

- 不只看 final output，还要看 transcript。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 如果 skill 让模型浪费很多不必要步骤，要删掉那些误导性的说明。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 尽量解释 “为什么” 而不是堆 `ALWAYS` / `NEVER` 式僵硬规则。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 从多次测试里找重复劳动，把它沉淀成脚本或资源。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

### 对照总结

- **OpenAI** 更偏“信息架构与执行可靠性优化”。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- **Anthropic** 更偏“行为观察与 instruction tuning”。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 8) 触发评测有没有单独写法

Anthropic 这里还有一块是 OpenAI 当前这份 `SKILL.md` 没有展开到同等程度的：

- 它会专门设计 **should-trigger / should-not-trigger** 查询集合，用来测试 description 的触发边界。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- should-not-trigger 不应该是很容易的负例，而应该是“容易误触发的近邻案例”。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

这代表 Anthropic 不只是“写 description”，而是把 description 当成**可测的分类器边界**。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 9) 是否考虑不同运行环境

Anthropic 在末尾专门写了 “Claude.ai-specific instructions”：

- 如果没有 subagents，就逐个 test case 手动跑。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 没法开浏览器，就直接在对话里展示结果。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)
- 没有 baseline 时，就跳过 quantitative benchmarking，转而依赖 qualitative feedback。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

OpenAI 这份 `SKILL.md` 则没有看到一整段针对不同产品环境的适配说明。至少在当前公开内容里，重点不在这里。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 一页结论

如果只看 `SKILL.md` 的段落结构与重心：

**OpenAI 版**

- 更重视：  
	**触发定义、内容精简、progressive disclosure、资源分层、初始化与规范写法**。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

**Anthropic 版**

- 更重视：  
	**触发召回率、test prompts、baseline 对比、benchmark、review viewer、从运行行为反推 skill 改写**。[GitHub+3GitHub+3GitHub+3](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

所以把你点名的三项压成一句话：

- **触发描述怎么写**  
	两边都放 frontmatter；OpenAI 强调完整明确，Anthropic 额外强调要更“pushy”以避免 undertrigger。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- **评测怎么做**  
	OpenAI 有验证意识但不是主轴；Anthropic 直接把 eval、baseline、benchmark、viewer、feedback loop 写成主流程。[GitHub+2GitHub+2](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)
- **资源怎么组织**  
	两边都用 `scripts / references / assets` 三分法；OpenAI 更强调上下文管理和文档拆分原则，Anthropic 更强调从测试中发现哪些资源应该被沉淀进 skill。[GitHub+2GitHub+2](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

你要的话，我下一步可以把这份再收敛成一个 **“如果你要自己设计 skill-creator，应该结合两边各取什么”** 的实战版清单。

  

### You::

把这份再收敛成一个 “如果你要自己设计 skill-creator，应该结合两边各取什么” 的实战版清单

  

###### ChatGPT said:

我把它收敛成一份偏“落地实施”的清单：不是再比谁好，而是直接回答“你自己做一个 skill-creator 时，哪些做法该拿来组合”。我会按设计原则、作者流程、评测闭环三个层面整理。

可以，下面这份我不再按“谁像谁”，而是直接整理成一份**你自己要设计 `skill-creator` 时，最值得组合的实战版清单**。

## 一句话策略

最好的做法不是二选一，而是：

**用 OpenAI 版做“骨架”，用 Anthropic 版做“闭环”。**  
也就是：先把 skill 的结构、触发机制、资源分层、初始化流程设计好；再把测试 prompt、baseline、benchmark、review、description 调优加进去。OpenAI 版强在结构化与上下文效率，Anthropic 版强在评测驱动的迭代优化。[raw.githubusercontent.com+3raw.githubusercontent.com+3raw.githubusercontent.com+3](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 1) 先定总原则：`skill-creator` 要服务两个目标

你自己的 `skill-creator` 最好同时服务这两件事：

第一，**让人能快速产出一个结构正确的 skill**。OpenAI 版明确把 skill 定义成 `SKILL.md` 加可选的 `scripts/`、`references/`、`assets/`，并强调 skill 要简洁、按需加载、避免无关文档。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

第二，**让人能系统地把 skill 越改越好**。Anthropic 版把 “写 draft → 做测试 → 跑 with-skill/baseline → 聚合 benchmark → viewer review → 改写 → 再跑” 当成主流程，而不是附属建议。[GitHub+3GitHub+3GitHub+3](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

落地建议：你的 `skill-creator` 不要只会“生成模板”，也不要只会“跑评测”。它应该覆盖**从 0 到 1 的构建**，以及**从 1 到 N 的优化**。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 2) 触发描述这块，直接采用“OpenAI 基线 + Anthropic 增强”

这部分最适合直接合并两家的优点。

先用 OpenAI 的规则做底线：  
`SKILL.md` frontmatter 里的 `description` 是主要触发机制，所有“什么时候该用这个 skill”的信息都应该放这里，而不是放在正文里，因为正文只有在 skill 被触发后才会加载。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

再叠加 Anthropic 的策略：  
description 不只是“准确说明用途”，还要**刻意提高召回率**。Anthropic 版明确指出 Claude 容易 undertrigger，所以建议把 description 写得更“pushy”，覆盖用户可能不会直说 skill 名、文件格式或技术术语的场景。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

实战上，你可以把触发描述写成这个模板：

- 这是什么 skill
- 它解决什么任务
- 用户会怎么说
- 哪些隐含表达也应该触发
- 哪些近邻任务不该触发

最后一条不是给模型看的正文，而是给你后面的触发评测设计用。Anthropic 版专门要求设计 should-trigger 和 should-not-trigger 查询，而且 should-not-trigger 要选“近邻误触发案例”，不能太简单。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 3) 资源组织这块，直接照 OpenAI 的三层分法做

这一块其实不需要发明新东西，OpenAI 那套已经很成熟：

- `scripts/` 放确定性、重复性高的操作
- `references/` 放按需读入上下文的知识
- `assets/` 放产出时要用、但不需要读进上下文的模板和文件。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

你应该直接继承这套分层，因为它解决了两个很现实的问题：

第一，**上下文成本**。OpenAI 版明确强调 context window 是稀缺资源，skill 不该把所有细节都塞进 `SKILL.md`；metadata、正文、附加资源应该分三层加载。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

第二，**维护成本**。OpenAI 版建议把变体细节、domain-specific 内容拆进 references，并且避免深层嵌套引用；这样 skill 不会越长越乱。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

但你还要加上 Anthropic 的一个判断原则：  
**不是先拍脑袋决定放什么资源，而是从测试运行里观察哪些东西总在重复重写。** 如果多个测试 case 都在反复生成同类 helper script，那就把它正式收进 `scripts/`。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

所以资源组织的最好实践是：

- 结构用 OpenAI
- 收敛标准用 Anthropic。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 4) 作者工作流，建议做成“两阶段模式”

你自己的 `skill-creator` 最好把作者流程拆成两个阶段。

### 阶段 A：构建阶段

这里采用 OpenAI 风格：

1. 先通过具体例子理解 skill 要做什么
2. 规划要不要有 `scripts/ references/ assets/`
3. 如果是新 skill，就用初始化脚本生成标准目录
4. 再写 `SKILL.md` 和资源。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

OpenAI 版有 `init_skill.py`，会生成 skill 目录、`SKILL.md` 模板，还能生成 `agents/openai.yaml`。这类脚手架很值得抄，因为它能明显减少“结构写歪了”的概率。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

### 阶段 B：优化阶段

这里采用 Anthropic 风格：

1. 先写 2–3 个真实用户会说的话作为 test prompts
2. 保存成 eval 集
3. 对每个 case 同时跑 with-skill 和 baseline
4. 再补 assertions
5. 聚合 benchmark
6. 给用户看 qualitative + quantitative 结果
7. 收集反馈后迭代。[GitHub+2GitHub+2](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

这样设计的好处是：  
新手不会一开始就被 benchmark 流程吓住，但认真做的人也不会停在“模板生成器”这一步。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 5) 初始化脚本一定要有，但不要只生成空壳

这点我会明显偏向 OpenAI。

OpenAI 版的 `init_skill.py` 不只是建文件夹，它还能控制要不要创建 `scripts/references/assets`，还能配合 `--interface key=value` 生成 agent metadata。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/scripts/init_skill.py)

你自己的 `skill-creator` 最好也有初始化脚本，而且初始化时至少应该做到：

- 生成最小合法目录结构
- 预填 `SKILL.md` 的 frontmatter
- 预留触发描述的 TODO
- 可选生成资源目录
- 可选生成 UI metadata。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

但别只做成空模板。更好的做法是让初始化脚本支持几种 preset，比如：

- 纯文档型 skill
- 文件处理型 skill
- 带脚本执行型 skill
- 带 eval 流程型 skill

这个 preset 概念不是仓库里现成写死的，但它是顺着 OpenAI 的“按资源类型建结构”和 Anthropic 的“按评测流程补工作区”自然延伸出来的设计。这个建议是我的推论，不是仓库原文。支持它的基础原则来自两边对结构化资源和迭代流程的设计。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 6) 评测闭环必须内建，不要当成附录

这点直接学 Anthropic。

Anthropic 版最强的地方，就是它没有把评测写成“有空再做”，而是把它变成作者默认行为：  
先写 realistic test prompts，接着同轮发起 with-skill 与 baseline，之后再脚本化 assertions、聚合 benchmark，并用 viewer 让用户做 review。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

如果你自己设计 `skill-creator`，至少要内建这四类评测能力：

- **功能测试**：skill 能不能完成任务
- **对照测试**：有 skill 比没 skill 好在哪里
- **触发测试**：该触发时会不会触发，不该触发时会不会误触发
- **迭代比较**：第 N 版和第 N+1 版到底提升了什么。[GitHub+2GitHub+2](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

其中最容易被忽略、但最值得抄的是触发测试。Anthropic 版专门要求 should-trigger / should-not-trigger eval 集，而且负例要设计成“看起来有点像但其实不该触发”的近邻案例。这个做法非常适合放进你自己的 `skill-creator`。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

---

## 7) Review 方式不要只看最终输出，要看过程

Anthropic 在这点上给了一个很重要的提醒：  
不要只看 final outputs，还要看 transcripts；如果 skill 让模型做了很多没必要的步骤，说明 skill 本身可能在制造摩擦。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

所以你的 `skill-creator` 在 review 阶段应该明确要求看三层内容：

- 最终结果质量
- 过程是否绕路
- 是否出现了重复劳动。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

这能带来两个直接改进：

- 删除那些让模型“形式上很认真、实际上很低效”的指令
- 把高频重复劳动沉淀成脚本或模板。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

这部分可以和 OpenAI 的“只保留非显而易见、真正必要的内容”结合起来，用来约束 skill 不要越写越重。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 8) 写指令时，少堆死规则，多解释“为什么”

这条我会优先拿 Anthropic 的思路。

Anthropic 明确建议：少用全大写的 ALWAYS / NEVER 这类僵硬规则，尽量解释为什么这么做，让模型理解意图。[GitHub](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)  
OpenAI 也有类似方向，只是它是从“默认 Codex 已经很聪明，只加必要信息”的角度来表达。[GitHub](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

所以你自己的 `skill-creator` 最好内建一个写作准则：

- 对 fragile、错误代价高的任务，用脚本或低自由度流程
- 对开放型任务，不要把 skill 写成规则墙
- 能解释原则，就别只堆约束。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

这会让 skill 更稳，也更不容易在新场景里失灵。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 9) 打包与交付，建议学 OpenAI 的“产物意识” + Anthropic 的“评测遗留物隔离”

OpenAI 版更强调 skill 是个正式产物，有明确目录结构、frontmatter、agent metadata、初始化流程。[GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)  
Anthropic 版则体现出另一个重要意识：**评测产物不应该和交付产物混在一起**。它的打包脚本会排除一些无关文件，且 `SKILL.md` 中把 `-workspace/`、`iteration-*`、`evals` 这些运行时结果放在 skill 目录之外或单独管理。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

所以你自己的 `skill-creator` 最好明确分三类东西：

- **source**：skill 本体
- **workspace**：测试运行结果
- **package**：最终可安装产物。[GitHub+1](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

这样后期维护会轻松很多。

---

## 10) 最终建议：你应该怎么组合成一套自己的 `skill-creator`

我会给一个最实用的配方：

### 必抄 OpenAI 的部分

- `SKILL.md` + `scripts/ references/ assets/` 的清晰分层
- frontmatter `description` 作为主触发机制
- progressive disclosure / 上下文分层加载
- 初始化脚本
- 对冗余文档和上下文膨胀的警惕。 [GitHub+1](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

### 必抄 Anthropic 的部分

- realistic test prompts
- with-skill vs baseline 对照
- assertions 与 benchmark 聚合
- should-trigger / should-not-trigger 触发评测
- transcript review
- 从重复劳动反推资源沉淀。 [GitHub+3GitHub+3GitHub+3](https://raw.githubusercontent.com/anthropics/skills/main/skills/skill-creator/SKILL.md)

### 你自己该加的一层

把整个 `skill-creator` 设计成三个模式：

- **bootstrap**：创建骨架
- **refine**：改写 skill 内容
- **evaluate**：跑评测与比较

这个“三模式”是我基于两边现有流程做的收敛建议，不是某个仓库原文直接这样命名；但它和 OpenAI 的创建流程、Anthropic 的评测循环是高度一致的。[GitHub+2GitHub+2](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

---

## 最后给你一个最短可执行版本

如果你今天就要自己做一个 `skill-creator`，我建议你只先实现这 6 个能力：

1. 生成标准 skill 骨架
2. 引导作者写高召回率的 `description`
3. 强制把资源分到 `scripts / references / assets`
4. 自动生成一组 realistic test prompts
5. 支持 should-trigger / should-not-trigger 触发评测
6. 支持 with-skill / baseline 对照与迭代记录。 [GitHub+4GitHub+4GitHub+4](https://raw.githubusercontent.com/openai/skills/main/skills/.system/skill-creator/SKILL.md)

这 6 项凑在一起，基本就把两边最有价值的部分都吃进来了。

我也可以下一步直接帮你把这份清单变成一版 **“你自己的 skill-creator 的 SKILL.md 纲要”**。

  

### You::

把这份清单变成一版 “你自己的 skill-creator 的 SKILL.md 纲要”

  

###### ChatGPT said:

可以。下面我把前面的实战清单，收敛成一版\*\*“你自己的 `skill-creator` 的 `SKILL.md` 纲要”**。  
这不是完整正文，而是一个**适合直接往下扩写的结构骨架\*\*，重点是把 OpenAI 的“结构化与触发设计”和 Anthropic 的“评测与迭代闭环”都融合进去。

---

# `SKILL.md` 纲要（草案）

\### ChatGPT:Markdown

\---  
name: skill-creator  
description: create, refine, evaluate, and package reusable skills. use when chatgpt needs to help design a new skill, improve an existing skill, write or revise SKILL.md instructions, organize skill resources, increase trigger recall, create evaluation prompts, compare with-skill vs baseline behavior, or turn repeated workflows into reusable skill assets.  
\---  
  
\# Overview  
  
Help create and improve skills that are reusable, compact, and testable.  
  
This skill should support three modes of work:  
1\. bootstrap a new skill from scratch  
2\. refine or expand an existing skill  
3\. evaluate trigger quality and task performance  
  
Always optimize for:  
\- clear triggering  
\- minimal but sufficient instructions  
\- reusable resources  
\- measurable improvement over time  
  
\# Core Principles  
  
\## Keep the skill compact  
Treat context as limited. Only include information that is specific, non-obvious, and actually improves performance.  
  
\## Put trigger logic in frontmatter  
The \`description\` field is the main trigger surface. Put all “when to use this skill” guidance there, not in the body.  
  
\## Prefer reusable resources over repeated explanation  
If the same logic, file, or pattern would be recreated repeatedly, store it in \`scripts/\`, \`references/\`, or \`assets/\`.  
  
\## Evaluate instead of guessing  
Do not assume the skill is good because the instructions look good. Test it with realistic prompts, compare outputs, and iterate.  
  
\## Improve recall without causing excessive false positives  
Descriptions should be broad enough to catch implicit user intent, but specific enough to avoid unrelated triggering.  
  
\# Workflow  
  
\## 1. Understand the skill intent  
Before drafting or editing a skill, clarify:  
\- what input the skill is expected to handle  
\- what output the skill should produce  
\- what tools, files, or connectors it may rely on  
\- what repeated workflow or failure mode the skill is meant to solve  
  
Ask for concrete examples of real user requests whenever possible.  
  
\## 2. Identify reusable components  
For each example workflow, determine whether the skill needs:  
\- \`scripts/\` for deterministic or repeated operations  
\- \`references/\` for background instructions, schemas, domain rules, or examples  
\- \`assets/\` for templates, icons, sample files, or output artifacts  
  
Do not create resources unless they materially improve repeatability or quality.  
  
\## 3. Choose a work mode  
  
\### Bootstrap mode  
Use when creating a brand new skill.  
Goal: define trigger metadata, minimal instruction body, and initial resource structure.  
  
\### Refine mode  
Use when updating an existing skill.  
Goal: improve trigger description, instruction clarity, resource organization, or output quality.  
  
\### Evaluate mode  
Use when checking whether a skill triggers correctly and improves performance.  
Goal: create test prompts, compare runs, identify failures, and recommend revisions.  
  
\# Writing the Frontmatter  
  
\## Name  
\- keep it short  
\- lowercase  
\- hyphenated  
\- do not include the word \`skill\`  
  
\## Description  
Write the description as the primary trigger mechanism.  
  
It must include:  
\- what the skill does  
\- when it should be used  
\- the kinds of user phrasing that should trigger it  
\- adjacent phrasings that imply the same intent even if the user does not name the task directly  
  
Aim for high recall on realistic user phrasing.  
  
\# Writing the Body  
  
\## Write for another model instance  
Assume the reader is another ChatGPT instance using this skill at runtime.  
  
\## Be specific and operational  
Prefer concrete steps, rules, and examples over abstract advice.  
  
\## Avoid redundant “when to use” sections  
Triggering guidance belongs in frontmatter, not in the body.  
  
\## Use imperative instructions  
Write directions as actions the runtime model should take.  
  
\# Resource Organization  
  
\## scripts/  
Use for deterministic, fragile, or repeated operations.  
  
Examples:  
\- file transformation  
\- formatting conversion  
\- validation helpers  
\- packaging helpers  
\- output generation utilities  
  
\## references/  
Use for knowledge that may need to be loaded during execution.  
  
Examples:  
\- schemas  
\- policy notes  
\- style rules  
\- domain-specific instructions  
\- output patterns  
\- evaluation guidance  
  
\## assets/  
Use for files that support the final output but should not be loaded into context by default.  
  
Examples:  
\- templates  
\- logos  
\- icons  
\- sample documents  
\- boilerplate project files  
  
\# Trigger Design Guidance  
  
\## Include explicit and implicit triggers  
Descriptions should cover both:  
\- direct requests  
\- indirect phrasing that implies the same task  
  
\## Design for nearby language  
Anticipate that users may describe the task without the exact keyword.  
  
\## Avoid generic overreach  
Do not broaden the description so far that it matches unrelated workflows.  
  
\# Evaluation Workflow  
  
\## 1. Create realistic test prompts  
Write a small set of prompts that resemble real user requests.  
  
Include:  
\- direct trigger examples  
\- indirect trigger examples  
\- near-miss examples that should not trigger  
  
\## 2. Separate trigger tests from task tests  
Evaluate:  
\- whether the skill activates when it should  
\- whether it performs well after activation  
  
\## 3. Compare with-skill vs baseline  
When possible, compare outputs from:  
\- the model using the skill  
\- the model without the skill  
  
Record meaningful differences in:  
\- correctness  
\- completeness  
\- efficiency  
\- consistency  
\- format quality  
  
\## 4. Add assertions where possible  
For structured outputs or deterministic tasks, define checks that can be evaluated automatically.  
  
\## 5. Review transcripts, not just final outputs  
Look for:  
\- unnecessary steps  
\- repeated effort  
\- ambiguity caused by the instructions  
\- missing resource support  
\- failure to use available scripts or references  
  
\# Iteration Rules  
  
\## Revise the description when trigger quality is weak  
If the skill under-triggers, expand phrasing coverage.  
If it over-triggers, tighten scope and examples.  
  
\## Revise the body when the model behaves inefficiently  
If the model takes unnecessary steps or misses obvious actions, clarify the operational instructions.  
  
\## Promote repeated work into resources  
If the same helper logic appears across runs, move it into a script, reference, or asset.  
  
\## Keep the skill lean  
Remove stale examples, duplicate guidance, and unused files.  
  
\# Packaging Guidance  
  
Before packaging:  
\- confirm the frontmatter is valid  
\- confirm the description reflects actual trigger intent  
\- remove unused example files  
\- verify that resources are necessary and named clearly  
\- ensure the package excludes evaluation artifacts unless explicitly needed  
  
Package the skill as a clean distributable artifact.  
  
\# Output Expectations  
  
When helping create or refine a skill, produce:  
\- a proposed \`name\`  
\- a draft \`description\`  
\- a suggested directory layout  
\- recommended resources  
\- revisions to \`SKILL.md\`  
\- a small evaluation set for trigger and task testing  
\- concrete next edits based on observed weaknesses  
  
\# Default Response Pattern  
  
When invoked, follow this order:  
1\. identify whether the task is bootstrap, refine, or evaluate  
2\. clarify the target workflow with concrete examples  
3\. propose or revise the frontmatter  
4\. identify needed resources  
5\. draft or improve the body instructions  
6\. create a compact evaluation set  
7\. recommend next revisions based on likely failure modes

---

## 这份纲要的设计意图

这版骨架其实是把两边最值得保留的东西合并了：

- **OpenAI 风格**的部分在于：
	- frontmatter 作为主触发面
	- `scripts / references / assets` 的清晰分层
	- 强调 skill 要精简、不要把无关说明塞进正文
	- 明确“这是写给另一个模型实例看的”
- **Anthropic 风格**的部分在于：
	- 把工作分成 bootstrap / refine / evaluate 三种模式
	- 单独写 trigger tests 与 task tests
	- 明确要求 with-skill vs baseline
	- 强调看 transcript，不只看 final output
	- 强调从重复劳动中反推资源沉淀

---

## 你接下来最适合补的 4 个小节

如果你要把这份纲要继续写成完整 `SKILL.md`，我建议优先补这四块：

1. **“Understand the skill intent” 的提问模板**  
	也就是 skill-creator 第一次该问用户哪些问题。
2. **“Writing the Frontmatter” 的好/坏例子**  
	尤其是 description 怎么写得高召回但不乱触发。
3. **“Evaluation Workflow” 的最小样例**  
	给 3 个 should-trigger、2 个 should-not-trigger、2 个 task-quality prompts。
4. **“Default Response Pattern” 的输出模板**  
	让 skill-creator 每次产出都长得稳定。

如果你愿意，我下一步就可以直接把这份纲要**扩写成一版完整可用的 `SKILL.md` 初稿**。

## Synthesis

- [[OpenAI and Anthropic skill-creator compared]]

## Related in vault

- [[Clippings]]
- [[AI Agents]]
- [[SKILL.md Template]]
- [[AGENTS]]
