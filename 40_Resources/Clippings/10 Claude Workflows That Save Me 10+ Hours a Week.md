---
title: "10 Claude Workflows That Save Me 10+ Hours a Week"
source: "https://x.com/zodchiii/status/2037091952328663230"
author:
  - "[[darkzodchi]]"
published: 2026-03-20
created: 2026-03-27
categories:
  - "[[AI Agents]]"
topics:
  - "[[Reusable prompt workflow patterns]]"
type: clipping
source_type: web
status: parsed
tags:
  - clippings
  - llm-workflows
  - prompting
  - productivity
---

> [!abstract] 摘要
> 作者追蹤兩週的 Claude 使用紀錄，整理出 10 個可重複使用的 prompt 工作流，宣稱平均每週節省 11.4 小時（作者自稱可達 13 小時）。核心論點：**工作流 = 固定輸入格式 + 固定輸出格式 = 可預測、可自動化的任務**。真正節省的不是「工作時間」，而是大量的 context-switching 和非生產性的重新定向成本。

> [!tip] 重點摘錄
> - **工作流定義**：相同輸入格式、相同輸出格式、每次都跑的可重複系統——不是一次性 prompt
> - **最高 ROI 工作流**：週回顧（週日傾倒所有筆記、想法、書籤，讓 Claude 找出模式、挑選最有潛力的內容方向）
> - **關鍵 prompt 技巧**：「If data is insufficient, say so」（防止 hallucination）；「Be harsh」（取代預設的禮貌模式）；「Does not sound like ChatGPT」（抑制 AI 套話）
> - **節省時間分佈**：Research 1h45m、Content Research 2h30m、GitHub Repo Analysis 1h10m、Data Analysis 1h40m、Code Review 1h45m、Content Repurposing 1h40m
> - **本質洞察**：AI 可以做「工作周圍的 60% 事務」；真正需要人腦的是決策和判斷，不是初稿、格式化、初始分析

> [!note] 10 個工作流速覽
> 1. **Research** — 結構化研究 prompt（執行摘要 + 關鍵發現 + 資訊缺口 + 來源）
> 2. **Content Research** — 多來源融合為一份 brief（5 個最重要事實 + 矛盾敘述 + 具體數字 + 獨特角度）
> 3. **GitHub Repo Analysis** — 批次評估 50-100 個 repo（功能描述 + 牽引力指標 + 分類 + 是否值得關注）
> 4. **Data Analysis** — 上傳 CSV 直接分析（前 3 大趨勢 + 異常 + 兩欄相關性）
> 5. **Competitor Analysis** — 競品分析（需給 Claude 自己的定位作為上下文，否則只得到通用 SWOT）
> 6. **Code Review** — 安全性 + 邏輯錯誤 + 效能問題（嚴重程度 Critical/High/Medium/Low）
> 7. **Content Repurposing** — 長文章拆解為多平台格式（也可反向：多篇短貼文 → 長文大綱）
> 8. **Email Drafting** — 5 句話內、真人語氣（明確指定「不像 cold pitch 模板、不像 AI 開頭」）
> 9. **Morning Briefing** — 每日 3 分鐘簡報取代 45 分鐘刷 X
> 10. **Weekly Review** — 最高 ROI；Claude 作為思考夥伴找出自己筆記中的模式

## 原始內容

I have been tracking my Claude usage for 2 weeks straight. Timestamps, tasks, time saved vs doing it manually.

11.4 hours per week. That's 45+ hours or 2 full days a month you can get back from 10 workflows in a browser tab.

**Workflow** here means a repeatable prompt + structure that you use every time for the same type of task. It's a system you run again and again: same input format, same output format, predictable results.

### The Setup

Before we get into workflows, here's what I'm using: Just Claude web with Pro subscription. No API. No Claude Code in the terminal and no custom integrations.

### 1. Research: The One That Started Everything

```markdown
Research [TOPIC].

Structure:
1. Executive summary (3 sentences max)
2. Key findings (top 5, ranked by impact)
3. What's missing: gaps in available info
4. Sources with URLs

If data is insufficient for any claim, say so.
Don't speculate. Don't pad.
```

The line that makes this work is "If data is insufficient, say so." Without it Claude confidently invents numbers.

### 2. Content Research: 10 Sources into One Brief in 5 Minutes

```markdown
Here are my sources on [TOPIC]:
[PASTE ALL RAW MATERIAL]

Extract:
1. The 5 facts that matter most for my audience 
   (builders, not consumers)
2. Anything that contradicts the common narrative
3. Specific numbers: stars, users, funding, benchmarks
4. One angle nobody else is covering

If two sources disagree, show me both sides.
Don't summarize fluff. Only signal.
```

### 3. GitHub Repo Analysis: Scanning 1,000 Repos Without Losing Your Mind

```text
Here's a list of GitHub repos with descriptions:
[PASTE BATCH]

For each repo, evaluate:
1. What it actually does (1 sentence, no marketing speak)
2. Traction signals: stars, recent commit activity, 
   contributor count
3. Category: agent framework / dev tool / MCP / 
   infrastructure / other
4. Worth featuring? Yes/No with one reason

Skip anything that's just a wrapper, a tutorial repo, 
or has no commits in 30+ days.
Sort the "Yes" picks by most interesting first.
```

### 4. Data Analysis Without Spreadsheets

```markdown
Analyze this data. I need:
1. Top 3 trends over time
2. Anything unusual or unexpected
3. Correlations between [COLUMN A] and [COLUMN B]

Table first, then a 2-paragraph summary explaining
what this means in plain English.
If the dataset is too small for a conclusion, say so.
```

### 5. Competitor Analysis

```text
I'm analyzing [COMPETITOR/ACCOUNT].

Based on what you know + the data I'm providing:
1. Top 3 things they're doing well (be specific)
2. Gaps or weaknesses in their approach
3. What I can learn from them
4. How my positioning is different

About me: I write about AI tools, vibe coding, and 
crypto for builders. TG + X.

Don't say "they have a strong brand." Tell me WHY 
and what specifically makes it work.
```

### 6. Code Review Before I Ship

```markdown
Review this code for:
- Security issues (exposed keys, injection, XSS)
- Logic errors and edge cases I might have missed
- Performance problems
- Anything that would make a senior dev uncomfortable

For each issue: severity (Critical/High/Medium/Low), 
exact location, why it matters, and the corrected code.

Be harsh. "Looks good overall" is not helpful.

[PASTE CODE]
```

### 7. Long Content → Short Content (and Back)

```text
Here's my article: [PASTE OR UPLOAD]

Create:
1. A 2-sentence hook for X (include a specific 
   number or claim from the article)
2. A 4-paragraph TG post with the key insight
3. A provocative quote-tweet caption (1 sentence)
4. 3 standalone insights that work as separate 
   tweets throughout the week

Each piece must work independently. Someone who 
never read the article should still get value.
```

### 8. Emails That Don't Sound Like a Robot Wrote Them

```text
Draft an email.
To: [NAME + how I know them]
Goal: [WHAT I WANT THEM TO DO]
Tone: professional but sounds like a real person
Max: 5 sentences
Context: [THE SITUATION]

Does not sound like: a cold pitch template, 
corporate speak, or something ChatGPT would write.
No "I hope this email finds you well."
```

### 9. The Morning Briefing

```text
3-minute briefing:
1. Top 3 AI news from last 24 hours (one sentence each)
2. Crypto: major moves, liquidations, new narratives
3. Anything I should know before posting content today

Be specific: names, numbers, links.
Skip anything that isn't genuinely important.
3 real updates > 10 filler items.
```

### 10. The Weekly Review: Highest ROI Workflow

```text
Here are my notes and ideas from this week:
[PASTE EVERYTHING]

Help me:
1. Find patterns: what topics am I gravitating toward?
2. Which 3 ideas have the most content potential?
3. What am I ignoring that I shouldn't be?
4. Content plan for next week: 3 TG posts + 1 article topic

Be honest. If an idea is weak, say so.
Don't tell me everything is great.
```

### The Math

```text
Workflow               Before    After     Saved/week
─────────────────────────────────────────────────────
Research               2 hrs     15 min    1 hr 45 min
Content Research       4 hrs     1.5 hrs   2 hrs 30 min
Github Repo Analysis   1.5 hrs   20 min    1 hr 10 min
Data analysis          2 hrs     20 min    1 hr 40 min
Competitor analysis    1 hr      15 min    45 min
Code review            2 hr      15 min    1 45 min
Content repurposing    2 hrs     20 min    1 hr 40 min
Email                  30 min    5 min     25 min
Morning briefing       45 min    5 min     40 min
Weekly review          1 hr      30 min    30 min
─────────────────────────────────────────────────────
TOTAL                                      ~13 hrs/week
```

### What Actually Changed

> People who say "AI can't do my job" are usually right. But AI can probably do 60% of the work that surrounds your job. And that 60% is where all the wasted time lives.

The biggest insight wasn't about Claude or prompting — it was about where time actually went. Most "working" was really context-switching: opening tabs, re-reading things, re-orienting after distraction. The thinking and editing remain human. The first drafts, research, formatting, and initial analysis are now handled in minutes.
