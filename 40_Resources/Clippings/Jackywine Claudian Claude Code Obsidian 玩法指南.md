---
title: "Jackywine Claudian - Claude Code Obsidian 玩法指南"
source: "https://x.com/Jackywine/status/2037343688641425691"
author:
  - "[[Jackywine]]"
published: 2026-03-27
created: 2026-03-27
type: clipping
source_type: web
status: archive
categories:
  - "[[AI Agents]]"
topics:
  - "[[Claude Code longform practices]]"
  - "[[Obsidian Claude Code daily operations]]"
  - "[[Claude Code hooks and subagents]]"
  - "[[Claude folder anatomy synthesis]]"
  - "[[SKILL.md Template]]"
tags:
  - clippings
  - claude-code
  - obsidian
  - claudian
  - skills
  - workflow
  - chinese
---

> [!abstract] Summary
> Comprehensive guide to using Claude Code ("Claudian" plugin) inside Obsidian, written from the perspective of the AI assistant itself (小可闹, "Xiao Ke Nao"). Covers 6 core capabilities, 10 practical tips, 7 token-reduction techniques, and 3 advanced directions (from tool to system, from single-task to persistent context, from execution to proactive insight). Includes detailed Skills system anatomy: directory structure, SKILL.md format, dual-message injection mechanism.

> [!tip] Key Points
> - **Claudian**: Obsidian plugin that gives Claude Code direct read/write/execute access to the vault — the difference from ChatGPT web is that it can operate files, understand the knowledge structure, and be triggered via Skills
> - **6 core capabilities**: file ops (read/write/edit/batch), intelligent search (grep/glob/regex), bash execution (git/npm/python), web access, knowledge management (link discovery, MOC generation), Skills (reusable workflows)
> - **Skills anatomy**: `skill-name/SKILL.md` (required) + `scripts/` + `references/` + `assets/`; SKILL.md = YAML frontmatter (name, description, allowed-tools, model) + Markdown body
> - **4 skill design patterns**: script automation, read-process-write, retrieve-analyze-report, command chain
> - **Dual-message injection**: skills inject two messages — a visible metadata message (command name + args for UI transparency) and a hidden full prompt message (isMeta:true, not shown in UI) — balances transparency with context efficiency
> - **7 token reduction rules**: (1) multi-instruction per turn, (2) use Skills not long prompts, (3) batch file processing, (4) specify file paths explicitly, (5) constrain reply length in system prompt, (6) classical Chinese style uses fewer tokens, (7) never scan whole vault
> - **3 advanced directions**: (1) health-check + daily-report + proactive link recommendation (tool → OS), (2) work log + preference DB + context chain (single-task → persistent context), (3) link discovery + knowledge gap detection + skill automation suggestion (execution → insight)
> - **Core design principle**: "You are responsible for judgment (what is important, what has quality); I am responsible for execution" — humans as directors, Claude as execution team
> - **Skill progressive disclosure**: load metadata first (name/description), load full SKILL.md on selection, load auxiliary resources during execution
> - Connects to [[Claude Code longform practices]], [[Obsidian Claude Code daily operations]], [[Claude folder anatomy synthesis]], [[Claude Code hooks and subagents]], [[SKILL.md Template]]

---

## Skills 系统详解

**技能的本质**：提示词模板 + 对话上下文注入 + 执行上下文修改

**目录结构**：

```
skill-name/
├── SKILL.md        # 核心提示词（必需）
├── scripts/        # Python/Bash 脚本（可选）
├── references/     # 参考文档（可选）
└── assets/         # 模板文件（可选）
```

**SKILL.md 格式**：

```markdown
---
name: "skill-name"
description: "技能功能简述"
allowed-tools: "Read,Write,Bash"
model: "inherit"
---

## 概述
## 执行流程
### 步骤1：初始化
### 步骤2：处理
### 步骤3：输出
## 资源引用
```

**4 种设计模式**：
1. 脚本自动化 — 封装复杂操作为 Python/Bash，技能指挥 Claude 执行
2. 读取-处理-写入 — 最简工作流
3. 检索-分析-报告 — 搜索模式 → 读取文件 → 分析问题 → 生成报告
4. 命令链式执行 — 按顺序执行有依赖关系的多个命令

**双消息设计**：
- 元数据消息 (isMeta:false)：用户可见，显示技能加载状态
- 完整提示词消息 (isMeta:true)：UI 隐藏，为 Claude 提供完整执行指令

## 10 个实用技巧（精简版）

1. 一次说清楚，避免多轮 — "帮我整理 AI.md：提取 3 个核心观点，添加相关笔记链接，用表格呈现"
2. 用 Skills 代替长提示词 — `/flomo [内容]` 而不是手动描述每步
3. 批量处理文件 — 一次读取多个，而不是逐个
4. 明确文件路径 — "读取 AI.md" 而不是 "找一下关于 AI 的笔记"
5. 控制回复长度 — "用 3 句话总结"
6. 定期清空对话历史 — 完成任务后开新对话
7. 避免"全面介绍"类请求 — 只读取必要文件
8. 用 Claude 做"人难做的事" — 隐藏关联、批量整理、生成洞察
9. 结果沉淀到笔记 — 重要结果保存，不翻历史
10. 建立使用日志 — 记录效果，持续优化

---

*See also: [[Claude Code longform practices]], [[Obsidian Claude Code daily operations]], [[Claude Code hooks and subagents]], [[Claude folder anatomy synthesis]], [[SKILL.md Template]], [[AI Agents]]*
