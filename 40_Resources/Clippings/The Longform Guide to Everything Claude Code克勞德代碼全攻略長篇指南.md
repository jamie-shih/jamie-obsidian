---
title: "The Longform Guide to Everything Claude Code克勞德代碼全攻略長篇指南"
categories:
  - "[[Clippings]]"
type: clipping
source: web
tags:
  - clippings
author:
  - "[[affaanmustafa]]"
url: https://x.com/affaanmustafa/status/2014040193557471352
created: 2026-03-12
published: 2026-01-17
topics:
  - "[[Claude Code]]"
  - "[[AI Agents]]"
  - "[[Context Management]]"
  - "[[LLM]]"
status: archive
---
In "The Shorthand Guide to Everything Claude Code", I covered the foundational setup: skills and commands, hooks, subagents, MCPs, plugins, and the configuration patterns that form the backbone of an effective Claude Code workflow. Its a setup guide and the base infrastructure.在《Claude Code 速成指南》中，我介紹了基礎設定：技能和命令、鉤子、子代理、MCP、插件以及構成高效 Claude Code 工作流程核心的配置模式。這是一份設定指南和基礎架構。

> Jan 17

This longform guide goes the techniques that separate productive sessions from wasteful ones. If you haven't read the [Shorthand Guide](https://x.com/affaanmustafa/status/2012378465664745795?s=20)**,** go back and set up your configs first. What follows assumes you have skills, agents, hooks, and MCPs already configured and working.

The themes here: token economics, memory persistence, verification patterns, parallelization strategies, and the compound effects of building reusable workflows. These are the patterns I've refined over 10+ months of daily use that make the difference between being plagued by context rot within the first hour, versus maintaining productive sessions for hours.本文探討的主題包括：代幣經濟、記憶體持久化、驗證模式、平行化策略以及建構可重複使用工作流程的複合效應。這些模式是我在十多個月的日常使用中不斷完善的，它們決定了你是會在第一個小時內就被上下文資訊混亂所困擾，還是能夠保持數小時的高效會話。

Everything covered in the shorthand and longform articles are available on github here: [everything-claude-code](https://github.com/affaan-m?tab=repositories)

## Context & Memory Management

For sharing memory across sessions, a skill or command that summarizes and checks in on progress then saves to a \`.tmp\` file in your \`.claude\` folder and appends to it until the end of your session is the best bet. The next day it can use that as context and pick up where you left off, create a new file for each session so you don't pollute old context into new work. Eventually you'll have a big folder of these session logs - just back it up somewhere meaningful or prune the session conversations you don't need. 為了在不同會話之間共享記憶，最佳方案是使用技能或命令，它可以總結並檢查進度，然後將記錄保存到 \`.claude\` 資料夾中的 \`.tmp\` 檔案中，並在會話結束時追加更新。這樣，第二天就可以利用這些記錄作為上下文，從上次中斷的地方繼續工作。建議每次會話都建立一個新文件，避免將舊上下文污染到新的工作。最終，你會得到一個包含大量會話日誌的資料夾——只需將其備份到合適的位置，或刪除不需要的會話對話。

Claude creates a file summarizing current state. Review it, ask for edits if needed, then start fresh. For the new conversation, just provide the file path. Particularly useful when you're hitting context limits and need to continue complex work. These files should contain - what approaches worked (verifiably with evidence), which approaches that were attempted did not work, which approaches have not been attempted and what's left to do.克勞德會建立一個文件來總結目前狀態。審閱該文件，如有需要，請提出修改意見，然後重新開始。在新對話中，只需提供檔案路徑即可。當您遇到上下文限制，需要繼續進行複雜工作時，這種方法尤其有用。這些文件應包含以下內容：哪些方法有效（需提供證據驗證）、哪些嘗試過但無效、哪些方法尚未嘗試以及剩餘待辦事項。

![Image](https://pbs.twimg.com/media/G_Jqmo5asAAc_w3?format=png&name=large)

Example of session storage -> [https://github.com/affaan-m/everything-claude-code/tree/main/examples/sessions](https://github.com/affaan-m/everything-claude-code/tree/main/examples/sessions)

**Clearing Context Strategically:策略性地釐清背景：**

Once you have your plan set and context cleared (default option in plan mode in claude code now), you can work from the plan. This is useful when you've accumulated a lot of exploration context that's no longer relevant to execution. For strategic compacting, disable auto compact. Manually compact at logical intervals or create a skill that does so for you or suggests upon some defined criteria.一旦你制定好計劃並清除上下文（現在在 Claude 代碼的計劃模式下這是預設選項），你就可以按照計劃執行任務了。當你累積了大量與當前任務無關的探索資訊時，這非常有用。為了進行策略性壓縮，請停用自動壓縮功能。你可以手動按邏輯間隔進行壓縮，或建立一個技能來自動執行壓縮，或根據某些預設條件給予建議。

[Strategic Compact Skill](https://github.com/affaan-m/everything-claude-code/tree/main/skills/strategic-compact) **(Direct Link):**

(Embedded for quick reference)（嵌入以便快速查閱）

```bash
#!/bin/bash
# Strategic Compact Suggester
# Runs on PreToolUse to suggest manual compaction at logical intervals
#
# Why manual over auto-compact:
# - Auto-compact happens at arbitrary points, often mid-task
# - Strategic compacting preserves context through logical phases
# - Compact after exploration, before execution
# - Compact after completing a milestone, before starting next

COUNTER_FILE="/tmp/claude-tool-count-$$"
THRESHOLD=${COMPACT_THRESHOLD:-50}

# Initialize or increment counter
if [ -f "$COUNTER_FILE" ]; then
  count=$(cat "$COUNTER_FILE")
  count=$((count + 1))
  echo "$count" > "$COUNTER_FILE"
else
  echo "1" > "$COUNTER_FILE"
  count=1
fi

# Suggest compact after threshold tool calls
if [ "$count" -eq "$THRESHOLD" ]; then
  echo "[StrategicCompact] $THRESHOLD tool calls reached - consider /compact if transitioning phases" >&2
fi
```

Hook it to PreToolUse on Edit/Write operations - it'll nudge you when you've accumulated enough context that compacting might help.將其連接到編輯/寫入操作的 PreToolUse 事件 - 當您累積了足夠的上下文信息，壓縮操作可能有所幫助時，它會提醒您。

**Advanced: Dynamic System Prompt Injection進階：動態系統提示注入**

One pattern I picked up and am trial running is: instead of solely putting everything in CLAUDE.md (user scope) or \`.claude/rules/\` (project scope) which loads every session, use CLI flags to inject context dynamically.我學到的一種模式是：與其將所有內容放在 CLAUDE.md（使用者範圍）或 \`.claude/rules/\`（專案範圍）中（這會在每個會話中載入），不如使用 CLI 標誌動態注入上下文。

```bash
claude --system-prompt "$(cat memory.md)"
```

This lets you be more surgical about what context loads when. You can inject different context per session based on what you're working on.這樣一來，您可以更精確地控制何時要載入哪些上下文。您可以根據目前工作內容，在每個會話中註入不同的上下文。

**Why this matters vs @ file references: 為什麼這與 @ 文件引用不同：**

When you use \`[@memory](https://x.com/@memory).md\` or put something in \`.claude/rules/\`, Claude reads it via the Read tool during the conversation - it comes in as tool output. When you use \`--system-prompt\`, the content gets injected into the actual system prompt before the conversation starts.

The difference is instruction hierarchy. System prompt content has higher authority than user messages, which have higher authority than tool results. For most day-to-day work this is marginal. But for things like strict behavioral rules, project-specific constraints, or context you absolutely need Claude to prioritize - system prompt injection ensures it's weighted appropriately.差別在於指令層級。系統提示內容的權限高於使用者訊息，使用者訊息的權限又高於工具結果。對於大多數日常工作而言，這種差異微乎其微。但對於嚴格的行為規則、專案特定約束或上下文等情況，您絕對需要 Claude 來判斷優先順序——系統提示注入確保了其權重得到適當的體現。

**Practical setup:**

A valid way to do this is to utilize \`.claude/rules/\` for your baseline project rules, then have CLI aliases for scenario-specific context you can switch between:一種有效的方法是使用 \`.claude/rules/\` 檔案來存放專案基準規則，然後為特定場景的上下文建立 CLI 別名，以便在這些別名之間切換：

```bash
# Daily development
alias claude-dev='claude --system-prompt "$(cat ~/.claude/contexts/dev.md)"'

# PR review mode
alias claude-review='claude --system-prompt "$(cat ~/.claude/contexts/review.md)"'

# Research/exploration mode
alias claude-research='claude --system-prompt "$(cat ~/.claude/contexts/research.md)"'
```

[System Prompt Context Example Files](https://github.com/affaan-m/everything-claude-code/tree/main/contexts) **(Direct Link):**

- dev.md focuses on implementation
- review.md on code quality/securityreview.md 關於程式碼品質/安全性
- research.md on exploration before actingresearch.md 在行動前進行探索

Again, for most things the difference between using \`.claude/rules/context1.md\` and directly appending \`context1.md\` to your system prompt is marginal. The CLI approach is faster (no tool call), more reliable (system-level authority), and slightly more token efficient. But it's a minor optimization and for many its more overhead than its worth.再次強調，對於大多數情況而言，使用 \`.claude/rules/context1.md\` 和直接在系統提示符號後面附加 \`context1.md\` 之間的差異微乎其微。命令列方式速度更快（無需工具呼叫）、更可靠（系統級權限），且令牌效率略高。但這只是微小的最佳化，對許多用戶來說，其帶來的額外開銷可能大於收益。

**Advanced: Memory Persistence Hooks**

There are hooks most people don't know about or do but just don't really utilize that help with memory:有一些記憶技巧大多數人並不知道，或者知道但沒有真正加以利用：

```plaintext
SESSION 1                              SESSION 2
─────────                              ─────────

[Start]                                [Start]
   │                                      │
   ▼                                      ▼
┌──────────────┐                    ┌──────────────┐
│ SessionStart │ ◄─── reads ─────── │ SessionStart │◄── loads previous
│    Hook      │     nothing yet    │    Hook      │    context
└──────┬───────┘                    └──────┬───────┘
       │                                   │
       ▼                                   ▼
   [Working]                           [Working]
       │                               (informed)
       ▼                                   │
┌──────────────┐                           ▼
│  PreCompact  │──► saves state       [Continue...]
│    Hook      │    before summary
└──────┬───────┘
       │
       ▼
   [Compacted]
       │
       ▼
┌──────────────┐
│  Stop Hook   │──► persists to ──────────►
│ (session-end)│    ~/.claude/sessions/
└──────────────┘
```

- **PreCompact Hook:** Before context compaction happens, save important state to a file**PreCompact 鉤子：** 在上下文壓縮發生之前，將重要狀態儲存到檔案中。
- **SessionComplete Hook:** On session end, persist learnings to a file**會話完成鉤子：** 會話結束時，將學習內容儲存到文件中
- **SessionStart Hook:** On new session, load previous context automatically**會話啟動鉤子：** 在新會話開始時，自動載入先前的上下文

[Memory Persistant Hooks](https://github.com/affaan-m/everything-claude-code/tree/main/hooks/memory-persistence/) **(Direct Link):**

(Embedded for quick reference)（嵌入以便快速查閱）

```json
{
  "hooks": {
    "PreCompact": [{
      "matcher": "*",
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/memory-persistence/pre-compact.sh"
      }]
    }],
    "SessionStart": [{
      "matcher": "*",
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/memory-persistence/session-start.sh"
      }]
    }],
    "Stop": [{
      "matcher": "*",
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/memory-persistence/session-end.sh"
      }]
    }]
  }
}
```

What these do:這些功能的作用：

- [pre-compact.sh](https://pre-compact.sh/)**:** Logs compaction events, updates active session file with compaction timestamp
- [session-start.sh](https://session-start.sh/)**:** Checks for recent session files (last 7 days), notifies of available context and learned skills
- [session-end.sh](https://session-end.sh/)**:** Creates/updates daily session file with template, tracks start/end times

Chain these together for continuous memory across sessions without manual intervention. This builds on the hook types from Article 1 (PreToolUse, PostToolUse, Stop) but targets the session lifecycle specifically.將這些功能串聯起來，即可在無需手動幹預的情況下跨會話持續記憶。此功能基於文章 1 中的鉤子類型（PreToolUse、PostToolUse、Stop），但專門針對會話生命週期。

## Continuous Learning / Memory持續學習/記憶

We talked about continuous memory updating in the form of updating codemaps, but this applies to other things too such as learning from mistakes. If you've had to repeat a prompt multiple times and Claude ran into the same problem or gave you a response you've heard before this is applicable to you. 我們討論過以更新程式碼映射形式體現的持續記憶體更新，但這同樣適用於其他方面，例如從錯誤中學習。如果你重複某個多次提示，而 Claude 遇到了同樣的問題，或是給了你以前聽過的答案，那麼這同樣適用於你。

Most likely you needed to fire a second prompt to "resteer" and calibrate Claude's compass. This is applicable to any such scenario - those patterns must be appended to skills.很可能你需要發出第二個提示來「重新轉向」並校準克勞德的羅盤。這適用於任何類似情況——這些模式必須添加到技能中。

Now you can automatically do this by simply telling Claude to remember it or add it to your rules, or you can have a skill that does exactly that.現在，你可以直接告訴克勞德記住它，或者把它加到你的規則中，或者你可以擁有一個專門用來做這件事的技能。

**The Problem:** Wasted tokens, wasted context, wasted time, your cortisol spikes as you frustratingly yell at claude to not do something that you already had told it not to do in a previous session.**問題：** 浪費代幣、浪費上下文、浪費時間，當你沮喪地對著 Claude 大喊不要做你在之前的會話中已經告訴過它不要做的事情時，你的皮質醇飆升。

**The Solution:** When Claude Code discovers something that isn't trivial- a debugging technique, a workaround, some project-specific pattern - it saves that knowledge as a new skill. Next time a similar problem comes up, the skill gets loaded automatically.**解決方案：** 當 Claude Code 發現一些非同尋常的知識——例如調試技巧、變通方法或專案特定的模式——它會將這些知識保存為一項新技能。下次遇到類似問題時，該技能會自動載入。

[Continuous Learning Skill (Direct Link):持續學習技能（直接連結）：](https://github.com/affaan-m/everything-claude-code/tree/main/skills/continuous-learning)

Why did I use a **Stop hook** instead of **UserPromptSubmit**? **UserPromptSubmit** runs on every single message you send - that's a lot of overhead, adds latency to every prompt, and frankly overkill for this purpose. Stop runs once at session end - lightweight, doesn't slow you down during the session, and evaluates the complete session rather than piecemeal.為什麼我使用 **Stop 鉤子**而不是 **UserPromptSubmit** ？ **UserPromptSubmit** 會在你發送的每個訊息上都運行一次——這會帶來很大的開銷，增加每次提示的延遲，坦白說，對於這個目的來說有點殺雞用牛刀了。 Stop 鉤子只在會話結束時運行一次——輕量級，不會在會話期間拖慢你的速度，而且會評估整個會話，而不是零散地評估。

**Installation:**

```bash
# Clone to skills folder
git clone https://github.com/affaan-m/everything-claude-code.git ~/.claude/skills/everything-claude-code

# Or just grab the continuous-learning skill
mkdir -p ~/.claude/skills/continuous-learning
curl -sL https://raw.githubusercontent.com/affaan-m/everything-claude-code/main/skills/continuous-learning/evaluate-session.sh > ~/.claude/skills/continuous-learning/evaluate-session.sh
chmod +x ~/.claude/skills/continuous-learning/evaluate-session.sh
```

[Hook Configuration](https://github.com/affaan-m/everything-claude-code/tree/main/hooks) **(Direct Link):**

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "*",
        "hooks": [
          {
            "type": "command",
            "command": "~/.claude/skills/continuous-learning/evaluate-session.sh"
          }
        ]
      }
    ]
  }
}
```

This uses the **Stop hook** to run an activator script on every prompt, evaluating the session for knowledge worth extracting. The skill can also activate via semantic matching, but the hook ensures consistent evaluation.此功能利用**停止鉤子**在每次提示時運行激活腳本，評估會話中是否存在值得提取的知識。該技能也可以透過語義匹配激活，但鉤子確保了評估的一致性。

The **Stop hook** triggers when your session ends - the script analyzes the session for patterns worth extracting (error resolutions, debugging techniques, workarounds, project-specific patterns etc.) and saves them as reusable skills in \`~/.claude/skills/learned/\`.當會話結束時， 停止**鉤子**會觸發 - 這個腳本會分析會話中值得提取的模式（錯誤解決方法、偵錯技巧、變通方法、專案特定模式等），並將它們作為可重複使用的技能保存在 \`~/.claude/skills/learned/\` 中。

**Manual Extraction with /learn:使用 /learn 進行手動提取：**

You don't have to wait for session end. The repo also includes a \`/learn\` command you can run mid-session when you've just solved something non-trivial. It prompts you to extract the pattern right then, drafts a skill file, and asks for confirmation before saving. See [here](https://github.com/affaan-m/everything-claude-code/tree/main/commands/learn.md).

**Session Log Pattern:**

The skill expects session logs in \`.tmp\` files. The pattern is: \`~/.claude/sessions/YYYY-MM-DD-topic.tmp\` - one file per session with current state, completed items, blockers, key decisions, and context for next session. Example session files are in the repo at [examples/sessions/](https://github.com/affaan-m/everything-claude-code/tree/main/examples/sessions).

**Other Self-Improving Memory Patterns:其他自我提升記憶力的方法：**

One approach from [@RLanceMartin](https://x.com/@RLanceMartin) involves reflecting over session logs to distill user preferences - essentially building a "diary" of what works and what doesn't. After each session, a reflection agent extracts what went well, what failed, what corrections you made. These learnings update a memory file that loads in subsequent sessions.

Another approach from [@alexhillman](https://x.com/@alexhillman) has the system proactively suggest improvements every 15 minutes rather than waiting for you to notice patterns. The agent reviews recent interactions, proposes memory updates, you approve or reject. Over time it learns from your approval patterns.

## Token Optimization

I've gotten a lot of questions from price-elastic consumers, or those who run into limit issues frequently as power users. When it comes to token optimization there's a few tricks you can do.我收到很多來自價格敏感型消費者或經常遇到限額問題的重度使用者的提問。關於代幣優化，有一些技巧可以嘗試。

**Primary Strategy: Subagent Architecture主要策略：子代理架構**

Primarily in optimizing the tools you use and subagent architecture designed to delegate the cheapest possible model that is sufficient for the task to reduce waste. You have a few options here - you could try trial and error and adapt as you go. Once you learn what is what, you can delegate to Haiku versus what you can delegate to Sonnet versus what you can delegate to Opus.主要在於優化你使用的工具和子代理架構，旨在委派成本最低且足以完成任務的模型，從而減少浪費。你有幾種選擇——你可以嘗試反覆試驗，並根據實際情況進行調整。一旦你了解了每種模型的功能，你就可以決定哪些任務可以委派給 Haiku，哪些任務可以委派給 Sonnet，哪些任務可以委派給 Opus。

**Benchmarking Approach (More Involved):基準測試方法（更深入）：**

Another way that's a little more involved is that you can get Claude to set up a benchmark where you have a repo with well-defined goals and tasks and a well-defined plan. In each git worktree, have all subagents be of one model. Log as tasks are completed - ideally in your plan and in your tasks. You will have to use each subagent at least once.另一種稍微複雜一些的方法是，您可以讓 Claude 設定一個基準測試環境，其中包含一個定義明確的目標、任務和計畫的倉庫。在每個 Git 工作樹中，所有子代理程式都使用同一個模型。任務完成後要進行日誌記錄－理想情況下，應該在計畫和任務中都記錄。每個子代理至少需要使用一次。

Once you've completed a full pass and tasks have been checked off your Claude plan, stop and audit the progress. You can do this by comparing diffs, creating unit and integration and E2E tests that are uniform across all worktrees. That will give you a numerical benchmark based on cases passed versus cases failed. If everything passes on all, you'll need to add more test edge cases or increase the complexity of the tests. This may or may not be worth it, depending on how much this really even matters to you.當你完成整個測試流程，並且所有任務都已從 Claude 計劃中勾選後，請停下來審核進度。你可以透過比較差異、創建在所有工作樹中統一的單元測試、整合測試和端到端測試來實現這一點。這將為你提供一個基於通過測試用例與失敗測試用例數量的數值基準。如果所有測試案例都通過，則需要添加更多測試邊界用例或增加測試的複雜度。這樣做是否值得，取決於你對這個目標的重視程度。

**Model Selection Quick Reference:型號選擇快速參考指南：**

![Image](https://pbs.twimg.com/media/G_KO-ICaoAAyNtt?format=jpg&name=large)

Hypothetical setup of subagents on various common tasks and reasoning behind the choices

Default to Sonnet for 90% of coding tasks. Upgrade to Opus when first attempt failed, task spans 5+ files, architectural decisions, or security-critical code. Downgrade to Haiku when task is repetitive, instructions are very clear, or using as a "worker" in multi-agent setup. Frankly Sonnet 4.5 currently sits in a weird spot at $3 per million input tokens and $15 per million output tokens, the cost savings are ~ 66.7% over Opus, absolutely speaking thats a good saving but relatively its more or less insignificant to most people. Haiku and Opus combo makes the most sense as Haiku vs Opus is a 5x cost difference, compared to a 1.67x price difference against Sonnet.90% 的編碼任務預設使用 Sonnet。如果首次嘗試失敗、任務涉及 5 個以上文件、涉及架構決策或包含安全關鍵程式碼，則升級至 Opus。如果任務重複、指令非常清晰，或在多代理設定中用作“工作節點”，則降級到 Haiku。坦白說，Sonnet 4.5 目前的價格有點尷尬，每百萬個輸入令牌 3 美元，每百萬個輸出令牌 15 美元，雖然比 Opus 節省了約 66.7% 的成本，但嚴格來說，這確實是一筆可觀的節省，不過對大多數人而言，相對而言意義不大。 Haiku 和 Opus 的組合才是最合理的選擇，因為 Haiku 和 Opus 的價格相差 5 倍，而與 Sonnet 的價格相差僅為 1.67 倍。

![Image](https://pbs.twimg.com/media/G_KSUOmaoAE-DVF?format=jpg&name=large)

Source: [https://platform.claude.com/docs/en/about-claude/pricing](https://platform.claude.com/docs/en/about-claude/pricing)

In your agent definitions, specify model:在代理定義中，指定模型：

```yaml
---
name: quick-search
description: Fast file search
tools: Glob, Grep
model: haiku # Cheap and fast
---
```

**Tool-Specific Optimizations:工具特定優化：**

Think about the tools that Claude calls the most frequently. For example, replace grep with mgrep - that on various tasks has an effective token reduction on average of around half compared to traditional grep or ripgrep, which is what Claude uses by default.想想克勞德最常被召喚的工具。例如，用 mgrep 取代 grep——在各種任務中，mgrep 的有效標記減少量平均比傳統的 grep 或 ripgrep（克勞德預設使用的工具）減少一半左右。

![Image](https://pbs.twimg.com/media/G_KQApzX0AA0o3u?format=jpg&name=large)

Source: [https://github.com/mixedbread-ai/mgrep/blob/main/README.md](https://github.com/mixedbread-ai/mgrep/blob/main/README.md)

**Background Processes:背景過程：**

When applicable, run background processes outside Claude if you don't need Claude to process the entire output and be streaming live directly. This can be achieved easily with tmux (see [Shorthand Guide](https://x.com/affaanmustafa/status/2012378465664745795?s=20) and [Tmux Commands Reference (Direct Link)](https://tmuxcheatsheet.com/). Take the terminal output and either summarize it or copy the part you need only. This will save on a lot of input tokens, which is where the majority of cost comes from - $5 per million tokens for Opus 4.5 and output is $25 per million tokens.

**Modular Codebase Benefits:模組化程式碼庫的優勢：**

Having a more modular codebase with reusable utilities, functions, hooks and more - with main files being in the hundreds of lines instead of thousands of lines - helps both in token optimization costs and getting a task done right on the first try, which correlate. If you have to prompt Claude multiple times you're burning through tokens, especially as it reads over and over on very long files. You'll notice it has to make a lot of tool calls to finish reading the file. Intermediary, it lets you know that the file is very long and it will continue reading. Somewhere along this process, Claude may lose some information. Also, stopping and rereading costs extra tokens. This can be avoided by having a more modular codebase. Example below ->擁有一個模組化程度更高的程式碼庫，其中包含可重複使用的實用程式、函數、鉤子等等——主檔案只有幾百行而不是幾千行——有助於降低令牌優化成本，並確保任務一次性成功完成，這兩者是相互關聯的。如果需要多次提示 Claude，就會消耗大量的令牌，尤其是在它反覆讀取非常長的檔案時。你會注意到，它需要呼叫很多工具才能完成檔案讀取。在這個過程中，它會提示你文件很長，並會繼續讀取。在這個過程中，Claude 可能會遺失一些資訊。此外，停止並重新讀取也會消耗額外的令牌。而使用模組化程度較高的程式碼庫可以避免這種情況。範例如下 ->

```plaintext
root/
├── docs/                   # Global documentation
├── scripts/                # CI/CD and build scripts
├── src/
│   ├── apps/               # Entry points (API, CLI, Workers)
│   │   ├── api-gateway/    # Routes requests to modules
│   │   └── cron-jobs/      
│   │
│   ├── modules/            # The core of the system
│   │   ├── ordering/       # Self-contained "Ordering" module
│   │   │   ├── api/        # Public interface for other modules
│   │   │   ├── domain/     # Business logic & Entities (Pure)
│   │   │   ├── infrastructure/ # DB, External Clients, Repositories
│   │   │   ├── use-cases/  # Application logic (Orchestration)
│   │   │   └── tests/      # Unit and integration tests
│   │   │
│   │   ├── catalog/        # Self-contained "Catalog" module
│   │   │   ├── domain/
│   │   │   └── ...
│   │   │
│   │   └── identity/       # Self-contained "Auth/User" module
│   │       ├── domain/
│   │       └── ...
│   │
│   ├── shared/             # Code used by EVERY module
│   │   ├── kernel/         # Base classes (Entity, ValueObject)
│   │   ├── events/         # Global Event Bus definitions
│   │   └── utils/          # Deeply generic helpers
│   │
│   └── main.ts             # Application bootstrap
├── tests/                  # End-to-End (E2E) global tests
├── package.json
└── README.md
```

**Lean Codebase = Cheaper Tokens:精簡的程式碼庫 = 更低的代幣成本：**

This may be obvious, but the leaner your codebase is, the cheaper your token cost will be. It's crucial to identify dead code by using skills to continuously clean the codebase by refactoring using skills and commands. Also at certain points, I like to go through and skim the whole codebase looking for things that stand out to me or look repetitive, manually piece together that context, and then feed that into Claude alongside the refactor skill and dead code skill.這或許顯而易見，但程式碼庫越精簡，代幣成本就越低。識別死程式碼至關重要，這需要運用技能和命令，透過重構來持續清理程式碼庫。此外，我有時會瀏覽整個程式碼庫，尋找那些引人注目或重複的程式碼，手動拼湊出上下文，然後將其與重構技能和死程式碼技能一起輸入到 Claude 中。

**System Prompt Slimming (Advanced):系統提示瘦身（進階）：**

For the truly cost-conscious: Claude Code's system prompt takes ~18k tokens (~9% of 200k context). This can be reduced to ~10k tokens with patches, saving ~7,300 tokens (41% of static overhead). See YK's [system-prompt-patches](https://agenticcoding.substack.com/p/32-claude-code-tips-from-basics-to) if you want to go this route, personally I don't do this.

## Verification Loops and Evals驗證循環和求值

Evaluations and harness tuning - depending on the project, you'll want to use some form of observability and standardization.評估和工具調優－根據項目的不同，您需要使用某種形式的可觀測性和標準化。

**Observability Methods:可觀測性方法：**

One way to do this is to have tmux processes hooked to tracing the thinking stream and output whenever a skill is triggered. Another way is to have a PostToolUse hook that logs what Claude specifically enacted and what the exact change and output was.一種方法是讓 tmux 進程掛鉤，以便在技能觸發時追蹤思維流和輸出。另一種方法是使用 PostToolUse 鉤子，記錄 Claude 具體執行了哪些操作，以及具體的變更和輸出是什麼。

**Benchmarking Workflow:基準測試工作流程：**

Compare that to asking for the same thing without the skill and checking the output difference to benchmark relative performance:相較之下，如果要求別人做同樣的事情，但對方不具備相應的技能，那麼透過比較結果差異來衡量相對錶現就容易得多：

```plaintext
[Same Task]
                         │
            ┌────────────┴────────────┐
            ▼                         ▼
    ┌───────────────┐         ┌───────────────┐
    │  Worktree A   │         │  Worktree B   │
    │  WITH skill   │         │ WITHOUT skill │
    └───────┬───────┘         └───────┬───────┘
            │                         │
            ▼                         ▼
       [Output A]                [Output B]
            │                         │
            └──────────┬──────────────┘
                       ▼
                  [git diff]
                       │
                       ▼
              ┌────────────────┐
              │ Compare logs,  │
              │ token usage,   │
              │ output quality │
              └────────────────┘
```

Fork the conversation, initiate a new worktree in one of them without the skill, pull up a diff at the end, see what was logged. This ties in with the Continuous Learning and Memory section.建立一個新的對話分支，在其中一個分支中建立一個不包含對應技能的新工作樹，最後查看差異，看看記錄了什麼。這與「持續學習和記憶」部分相關。

**Eval Pattern Types:評估模式類型：**

More advanced eval and loop protocols enter here. The split is between checkpoint-based evals and RL task-based continuous evals.更高級的評估和循環協議在此引入。差異在於基於檢查點的評估和基於強化學習任務的連續評估。

```plaintext
CHECKPOINT-BASED                         CONTINUOUS
─────────────────                        ──────────

  [Task 1]                                 [Work]
     │                                        │
     ▼                                        ▼
  ┌─────────┐                            ┌─────────┐
  │Checkpoint│◄── verify                 │ Timer/  │
  │   #1    │    criteria                │ Change  │
  └────┬────┘                            └────┬────┘
       │ pass?                                │
   ┌───┴───┐                                  ▼
   │       │                            ┌──────────┐
  yes     no ──► fix ──┐                │Run Tests │
   │              │    │                │  + Lint  │
   ▼              └────┘                └────┬─────┘
  [Task 2]                                   │
     │                                  ┌────┴────┐
     ▼                                  │         │
  ┌─────────┐                          pass     fail
  │Checkpoint│                          │         │
  │   #2    │                           ▼         ▼
  └────┬────┘                        [Continue] [Stop & Fix]
       │                                          │
      ...                                    └────┘

Best for: Linear workflows              Best for: Long sessions
with clear milestones                   exploratory refactoring
```

**Checkpoint-Based Evals:基於檢查點的評估：**

- Set explicit checkpoints in your workflow在工作流程中設定明確的檢查點
- Verify against defined criteria at each checkpoint在每個檢查點根據既定標準進行驗證
- If verification fails, Claude must fix before proceeding如果驗證失敗，克勞德必須先修復才能繼續。
- Good for linear workflows with clear milestones適用於具有明確里程碑的線性工作流程

**Continuous Evals:持續評估：**

- Run every N minutes or after major changes每隔 N 分鐘運行一次，或在重大更改後運行
- Full test suite, build status, lint完整測試套件、建置狀態、程式碼檢查
- Report regressions immediately立即報告回歸情況。
- Stop and fix before continuing停止並修復後再繼續
- Good for long-running sessions適合長時間會話

The deciding factor is the nature of your work. Checkpoint-based works for feature implementation with clear stages. Continuous works for exploratory refactoring or maintenance where you don't have clear milestones.決定性因素在於你的工作性質。基於檢查點的工作方式適用於功能實現，階段清晰明確。而持續性工作方式則適用於探索性重構或維護，這類工作沒有明確的里程碑。

I would say with some intervention, the verification approach is enough to avoid most tech debt. Having Claude validate after it completes tasks by running the skills and PostToolUse hooks aids in that. Having the continuous codemap updating also helps because it keeps a log of changes and how the codemap evolves over time, serving as a source of truth outside just the repo itself. With strict rules, Claude will avoid creating random .md files cluttering everything as well as duplicate files for similar code and leaving a wasteland of dead code.我認為，只要稍加乾預，驗證機制就足以避免大部分技術債。 Claude 在完成任務後運行技能和 PostToolUse 鉤子進行驗證，有助於實現這一點。持續更新程式碼映射也至關重要，因為它會記錄變更以及程式碼映射隨時間演變的過程，從而成為程式碼庫之外的真實資料來源。透過嚴格的規則，Claude 可以避免創建雜亂無章的 .md 文件，以及為類似程式碼建立重複文件，最終導致大量無用程式碼堆積。

[Grader Types (From Anthropic - Direct Link):分級器類型（來自 Anthropic - 直接連結）：](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents)

**Code-Based Graders:** String match, binary tests, static analysis, outcome verification. Fast, cheap, objective, but brittle to valid variations.**基於程式碼的評分器：** 字串比對、二進位測試、靜態分析、結果驗證。速度快、成本低、客觀，但對有效的變體不敏感。

**Model-Based Graders:** Rubric scoring, natural language assertions, pairwise comparison. Flexible and handles nuance, but non-deterministic and more expensive.**基於模型的評分器：** 採用評分標準、自然語言斷言和成對比較。靈活且能處理細微差別，但結果不確定且成本更高。

**Human Graders:** SME review, crowdsourced judgment, spot-check sampling. Gold standard quality, but expensive and slow.**人工評分：** 專家評審、眾包判斷、抽樣檢查。品質達到黃金標準，但成本高昂且耗時。

**Key Metrics:關鍵指標：**

```plaintext
pass@k: At least ONE of k attempts succeeds
        ┌─────────────────────────────────────┐
        │  k=1: 70%  k=3: 91%  k=5: 97%      │
        │  Higher k = higher odds of success  │
        └─────────────────────────────────────┘

pass^k: ALL k attempts must succeed
        ┌─────────────────────────────────────┐
        │  k=1: 70%  k=3: 34%  k=5: 17%      │
        │  Higher k = harder (consistency)    │
        └─────────────────────────────────────┘
```

Use **pass@k** when you just need it to work and any verifying feedback is enough. Use **pass^k** when consistency is essential and you need near deterministic output consistency (in terms of results/quality/style).當您只需要它能正常運行，並且任何驗證回饋都足夠時， 請使用 **pass@k** 。 當一致性至關重要，並且您需要近乎確定性的輸出一致性（在結果/品質/風格方面）時， 請使用 **pass^k** 。

**Building an Eval Roadmap (from the same Anthropic guide):制定評估路線圖（摘自 Anthropic 指南）：**

1. Start early - 20-50 simple tasks from real failures儘早開始－從真實失敗中總結 20-50 個簡單任務
2. Convert user-reported failures into test cases將使用者報告的故障轉換為測試案例
3. Write unambiguous tasks - two experts should reach same verdict任務描述要清晰明確──兩位專家應該要得出相同的結論。
4. Build balanced problem sets - test when behavior should AND shouldn't occur建構平衡的問題集——測試行為何時應該發生以及何時不應該發生。
5. Build robust harness - each trial starts from clean environment建構穩健的試驗裝置－每次試驗都從乾淨的環境開始
6. Grade what agent produced, not the path it took評價的是代理人產出的結果，而不是他所採取的路徑。
7. Read transcripts from many trials閱讀多場審判的筆錄
8. Monitor for saturation - 100% pass rate means add more tests監控測試飽和度－100% 通過率意味著需要增加測試次數。

## Parallelization平行化

When forking conversations in a multi-Claude terminal setup, make sure the scope is well-defined for the actions in the fork and the original conversation. Aim for minimal overlap when it comes to code changes. Choose tasks that are orthogonal to each other to prevent the possibility of interference.在多 Claude 終端機環境下建立對話分支時，請務必明確定義分支對話和原始對話中操作的範圍。程式碼修改時，盡量減少重疊。選擇彼此正交的任務，以避免相互幹擾。

**My Preferred Pattern:我喜歡的模式：**

Personally, I prefer the main chat to be working on code changes and the forks I do are for questions I have about the codebase and its current state, or to do research on external services such as pulling in documentation, searching GitHub for an applicable open source repo that would help in the task, or other general research that would be helpful.就我個人而言，我更喜歡在主聊天室裡討論程式碼更改，而我創建的分支則用於提出關於程式碼庫及其當前狀態的問題，或者研究外部服務，例如拉取文件、在 GitHub 上搜尋有助於完成任務的適用開源倉庫，或其他有用的常規研究。

**On Arbitrary Terminal Counts:關於任意終止計數：**

Boris [@bcherny](https://x.com/@bcherny) (the legend who created claude code) has some tips on parallelization that I agree and disagree with. He's suggested things like running 5 Claude instances locally and 5 upstream. I advise against setting arbitrary terminal amounts like this. The addition of a terminal and the addition of an instance should be out of true necessity and purpose. If you can take care of that task using a script, use a script. If you can stay in the main chat and get Claude to spin up an instance in tmux and stream it in a separate terminal that way, do that.

> Jan 3
> 
> 1/ I run 5 Claudes in parallel in my terminal. I number my tabs 1-5, and use system notifications to know when a Claude needs input https://code.claude.com/docs/en/terminal-config#iterm-2-system-notifications…1/ 我在終端機中並行運行 5 個 Claude 進程。我將標籤頁編號為 1-5，並使用系統通知來了解何時某個 Claude 進程需要輸入 https://code.claude.com/docs/en/terminal-config#iterm-2-system-notifications…

Your goal really should be: how much can you get done with the minimum viable amount of parallelization.你的目標應該是：用最少的平行化手段完成多少工作。

For most newcomers, I'd even stay away from parallelization until you get the hang of just running a single instance and managing everything within that. I'm not advocating to handicap yourself - I'm saying just be careful. Most of the time, even I only use 4 terminals or so total. I find I'm able to do most things with just 2 or 3 instances of Claude open usually.對於大多數新手來說，我建議你先別碰並行化，等熟練如何運行單一實例並管理所有操作後再說。我不是鼓勵你給自己設限，只是提醒你要謹慎一點。大多數時候，即使是我也只用到 4 個左右的終端。我發現通常只需要打開 2 到 3 個 Claude 實例就能完成大部分工作。

**When Scaling Instances:擴充實例時：**

IF you are to begin scaling your instances AND you have multiple instances of Claude working on code that overlaps with one another, it's imperative you use git worktrees and have a very well-defined plan for each. Furthermore, to not get confused or lost when resuming sessions as to which git worktree is for what (beyond the names of the trees), use \`/rename <name here>\` to name all your chats.如果您要開始擴展實例，並且有多個 Claude 實例正在處理彼此重疊的程式碼，那麼您必須使用 Git 工作樹，並為每個工作樹制定非常明確的計劃。此外，為了避免在復原會話時混淆或迷失在哪個 Git 工作樹負責什麼任務（除了樹的名稱之外），請使用 \`/rename\` 命令。<name here> \` 來命名你所有的聊天記錄。

**Git Worktrees for Parallel Instances:並行實例的 Git 工作樹：**

```bash
# Create worktrees for parallel work
git worktree add ../project-feature-a feature-a
git worktree add ../project-feature-b feature-b
git worktree add ../project-refactor refactor-branch

# Each worktree gets its own Claude instance
cd ../project-feature-a && claude
```

**Benefits:好處：**

- No git conflicts between instances實例之間不存在 Git 衝突
- Each has clean working directory每個目錄都是乾淨的。
- Easy to compare outputs易於比較輸出結果
- Can benchmark same task across different approaches可以對不同方法下的相同任務進行基準測試

**The Cascade Method:級聯法：**

When running multiple Claude Code instances, organize with a "cascade" pattern:執行多個 Claude Code 實例時，請使用「級聯」模式進行組織：

- Open new tasks in new tabs to the right在右側的新標籤頁中開啟新任務
- Sweep left to right, oldest to newest從左到右，從舊到新瀏覽
- Maintain consistent direction flow保持穩定的流向
- Check on specific tasks as needed根據需要檢查具體任務。
- Focus on at most 3-4 tasks at a time - more than that and mental overhead increases faster than productivity一次最多專注於 3-4 項任務——超過這個數量，精神負擔的成長速度就會超過效率的提升速度。

## Groundwork基礎工作

When starting fresh, the actual foundation matters a lot. This should be obvious but as complexity and size of codebase increases, tech debt also increases. Managing it is incredibly important and not as difficult if you follow a few rules. Besides setting up your Claude effectively for the project at hand (see the shorthand guide).從零開始時，基礎架構至關重要。這一點顯而易見，但隨著程式碼庫複雜性和規模的增加，技術債也會隨之增加。管理技術債極為重要，但只要遵守一些規則，管理起來並不難。此外，還需要針對目前專案有效地配置 Claude（請參閱簡寫指南）。

**The Two-Instance Kickoff Pattern:雙重實例啟動模式：**

For my own workflow management (not necessary but helpful), I like to start an empty repo with 2 open Claude instances.為了我自己的工作流程管理（雖然不是必須的，但很有幫助），我喜歡創建一個空的倉庫，並打開 2 個 Claude 實例。

**Instance 1: Scaffolding Agent實例 1：腳手架代理**

- Going to lay down the scaffold and groundwork準備搭建鷹架和進行地基工程
- Creates project structure建立專案結構
- Sets up configs (CLAUDE.md, rules, agents - everything from the shorthand guide)設定配置（CLAUDE.md、規則、代理程式－所有內容均來自簡明指南）
- Establishes conventions制定慣例
- Gets the skeleton in place把骨架固定好

**Instance 2: Deep Research Agent實例 2：深度研究代理**

- Connects to all your services, web search, etc.連接到您的所有服務、網路搜尋等。
- Creates the detailed PRD建立詳細的產品需求文件 (PRD)。
- Creates architecture mermaid diagrams創建建築美人魚圖
- Compiles the references with actual clips from actual documentation將參考資料與實際文件中的實際片段彙編在一起

![Image](https://pbs.twimg.com/media/G_KYgQYawAA9rXk?format=jpg&name=large)

Starting Setup: Left Terminal for Coding, Right Terminal for Questions - use /rename and /fork.

What you need minimally to start is fine - it's quicker that way over Context7 every time or feeding in links for it to scrape or using Firecrawl MCP sites. All those work when you are already knee deep in something and Claude is clearly getting syntax wrong or using dated functions or endpoints.只需滿足最低限度的需求即可——這比每次都用 Context7、手動輸入連結讓它抓取或使用 Firecrawl MCP 網站要快得多。所有這些方法都適用於你已經深陷其中，而 Claude 明顯語法錯誤或使用了過時的函數或介面的情況。

**llms.txt Pattern:llms.txt 模式：**

If available, you can find an llms.txt on many documentation references by doing \`/llms.txt\` on them once you reach their docs page. Here's an example: [https://www.helius.dev/docs/llms.txt](https://www.helius.dev/docs/llms.txt)

This gives you a clean, LLM-optimized version of the documentation that you can feed directly to Claude.這樣您就可以獲得一個乾淨的、針對 LLM 最佳化的文件版本，您可以將其直接提供給 Claude。

**Philosophy: Build Reusable Patterns理念：建構可重複使用的模式**

One insight from [@omarsar0](https://x.com/@omarsar0) that I fully endorse: "Early on, I spent time building reusable workflows/patterns. Tedious to build, but this had a wild compounding effect as models and agent harnesses improved."

**What to invest in:投資方向：**

- Subagents (the shorthand guide)次級代理人（簡明指南）
- Skills (the shorthand guide)技能（速記指南）
- Commands (the shorthand guide)命令（速記指南）
- Planning patterns規劃模式
- MCP tools (the shorthand guide)MCP 工具（速記指南）
- Context engineering patterns情境工程模式

**Why it compounds (**[@omarsar0](https://x.com/@omarsar0)**):** "The best part is that all these workflows are transferable to other agents like Codex." Once built, they work across model upgrades. Investment in patterns > investment in specific model tricks.

## Best Practices for Agents & Sub-Agents代理人和次級代理人的最佳實踐

In the shorthand guide, I listed the subagent structure - planner, architect, tdd-guide, code-reviewer, etc. In this part we focus on the orchestration and execution layer.在簡明指南中，我列出了子代理結構—規劃器、架構師、TDD 指導者、程式碼審查員等。在本部分，我們將重點放在編排和執行層。

**The Sub-Agent Context Problem:子代理上下文問題：**

Sub-agents exist to save context by returning summaries instead of dumping everything. But the orchestrator has semantic context the sub-agent lacks. The sub-agent only knows the literal query, not the PURPOSE/REASONING behind the request. Summaries often miss key details.子代理的存在是為了節省上下文訊息，它返回的是摘要而不是全部輸出。但是，協調器擁有子代理所缺乏的語意上下文。子代理只知道字面上的查詢，而不知道請求背後的目的/原因。摘要通常會遺漏關鍵細節。

The analogy from [@PerceptualPeak](https://x.com/@PerceptualPeak): "Your boss sends you to a meeting and asks for a summary. You come back and give him the rundown. Nine times out of ten, he's going to have follow-up questions. Your summary won't include everything he needs because you don't have the implicit context he has."

**Iterative Retrieval Pattern:迭代檢索模式：**

```plaintext
┌─────────────────┐
│  ORCHESTRATOR   │
│  (has context)  │
└────────┬────────┘
         │ dispatch with query + objective
         ▼
┌─────────────────┐
│   SUB-AGENT     │
│ (lacks context) │
└────────┬────────┘
         │ returns summary
         ▼
┌─────────────────┐      ┌─────────────┐
│   EVALUATE      │─no──►│  FOLLOW-UP  │
│   Sufficient?   │      │  QUESTIONS  │
└────────┬────────┘      └──────┬──────┘
         │ yes                  │
         ▼                      │ sub-agent
    [ACCEPT]              fetches answers
                                │
         ◄──────────────────────┘
              (max 3 cycles)
```

To fix this, make the orchestrator:要解決這個問題，請將編排器設定為：

- Evaluate every sub-agent return評估每個子代理的回報
- Ask follow-up questions before accepting it接受之前要問一些後續問題。
- Sub-agent goes back to source, gets answers, returns次級代理人返回源頭，獲得答案，然後返回
- Loop until sufficient (max 3 cycles to prevent infinite loops)循環直到次數足夠（最多 3 次循環，以防止無限循環）

**Pass objective context, not just the query.** When dispatching a subagent, include both the specific query AND the broader objective. This helps the subagent prioritize what to include in its summary.**傳遞目標上下文，而不僅僅是查詢語句。** 在調度子代理程式時，請同時包含具體查詢語句和更廣泛的目標。這有助於子代理確定摘要中應包含哪些內容。

**Pattern: Orchestrator with Sequential Phases模式：具有順序階段的編排器**

```markdown
Phase 1: RESEARCH (use Explore agent)

- Gather context
- Identify patterns
- Output: research-summary.md

Phase 2: PLAN (use planner agent)

- Read research-summary.md
- Create implementation plan
- Output: plan.md

Phase 3: IMPLEMENT (use tdd-guide agent)

- Read plan.md
- Write tests first
- Implement code
- Output: code changes

Phase 4: REVIEW (use code-reviewer agent)

- Review all changes
- Output: review-comments.md

Phase 5: VERIFY (use build-error-resolver if needed)

- Run tests
- Fix issues
- Output: done or loop back
```

**Key rules:關鍵規則：**

1. Each agent gets ONE clear input and produces ONE clear output每個代理接收一個明確的輸入並產生一個明確的輸出。
2. Outputs become inputs for next phase輸出成為下一階段的輸入
3. Never skip phases - each adds value切勿跳過任何階段－每個階段都會增加價值。
4. Use \`/clear\` between agents to keep context fresh在代理之間使用 \`/clear\` 來保持上下文新鮮
5. Store intermediate outputs in files (not just memory)將中間輸出儲存在檔案中（而不僅僅是記憶體中）

**Agent Abstraction Tierlist (from** [@menhguin](https://x.com/@menhguin)**):**

**Tier 1: Direct Buffs (Easy to Use)第一層：直接增益（易於使用）**

- **Subagents** - Direct buff for preventing context rot and ad-hoc specialization. Half as useful as multi-agent but MUCH less complexity**子智能體** －直接增強防止上下文腐化​​和臨時特化的能力。雖然其效用只有多智能體的一半，但複雜度卻低很多。
- **Metaprompting** - "I take 3 minutes to prompt a 20-minute task." Direct buff - improves stability and sanity-checks assumptions**元提示** ——“我花 3 分鐘提示一個 20 分鐘的任務。” 直接增益——提高穩定性並驗證假設的合理性
- **Asking user more at the beginning** - Generally a buff, though you have to answer questions in plan mode**一開始就向用戶詢問更多問題** ——通常來說是個優勢，不過你需要在計畫模式下回答問題。

**Tier 2: High Skill Floor (Harder to Use Well)第二層：上手難度高（較難精通）**

- **Long-running agents** - Need to understand shape and tradeoff of 15 min task vs 1.5 hour vs 4 hour task. Takes some tweaking and is obviously very long trial-and-error**長時間運作的智能體** －需要了解 15 分鐘任務、1.5 小時任務和 4 小時任務的結構和權衡。這需要一些調整，而且顯然需要非常漫長的反覆試驗。
- **Parallel multi-agent** - Very high variance, only useful on highly complex OR well-segmented tasks. "If 2 tasks take 10 minutes and you spend an arbitrary amount of time prompting or god forbid, merge changes, it's counterproductive"**平行多智能體** －變異數極大，僅適用於高度複雜或細分明確的任務。 “如果兩個任務耗時 10 分鐘，而你卻花費大量時間進行提示，或者更糟的是，合併更改，那隻會適得其反。”
- **Role-based multi-agent** - "Models evolve too fast for hard-coded heuristics unless arbitrage is very high." Hard to test**基於角色的多智能體** —「除非套利機會非常高，否則模型演化速度太快，無法使用硬編碼的啟發式演算法。」難以測試
- **Computer use agents** - Very early paradigm, requires wrangling. "You're getting models to do something they were definitely not even meant to do a year ago"**電腦應用代理程式** －非常早期的範式，需要不斷調整。 “你讓模型去做一些它們一年前絕對不可能做的事情。”

The takeaway: Start with Tier 1 patterns. Only graduate to Tier 2 when you've mastered the basics and have a genuine need.重點：先從一級模式開始。只有當你掌握了基礎知識並且真正有需要時，才能進階到二級模式。

## Tips and Tricks技巧和竅門

**Some MCPs are Replaceable and Will Free Up Your Context Window某些 MCP 是可替換的，這將釋放您的上下文視窗空間。**

Here's how.方法如下。

For MCPs such as version control (GitHub), databases (Supabase), deployment (Vercel, Railway) etc. - most of these platforms already have robust CLIs that the MCP is essentially just wrapping. The MCP is a nice wrapper but it comes at a cost.對於版本控制（GitHub）、資料庫（Supabase）、部署（Vercel、Railway）等多平台整合方案（MCP），大多數平臺本身就擁有強大的命令列介面（CLI），MCP 本質上只是對這些 CLI 進行封裝。 MCP 的確是不錯的封裝，但它也需要付出一定的代價。

To have the CLI function more like an MCP without actually using the MCP (and the decreased context window that comes with it), consider bundling the functionality into skills and commands. Strip out the tools the MCP exposes that make things easy and turn those into commands.為了讓 CLI 的功能更接近 MCP，但又無需實際使用 MCP（以及隨之而來的較小的上下文視窗），可以考慮將功能打包成技能和命令。剝離 MCP 提供的那些簡化操作的工具，並將它們轉換為命令。

Example: instead of having the GitHub MCP loaded at all times, create a \`/gh-pr\` command that wraps \`gh pr create\` with your preferred options. Instead of the Supabase MCP eating context, create skills that use the Supabase CLI directly. The functionality is the same, the convenience is similar, but your context window is freed up for actual work.例如：與其始終載入 GitHub MCP，不如建立一個 \`/gh-pr\` 命令，該命令使用您偏好的選項包裝 \`gh pr create\` 命令。與其讓 Supabase MCP 佔用上下文，不如建立直接使用 Supabase CLI 的技能。功能相同，使用起來也類似，但您的上下文視窗可以釋放出來用於實際工作。

This ties in with some of the other questions I've been getting. Over the past few days since I posted the original article, Boris and the Claude Code team has made a lot of progress in memory management and optimization, primarily with lazy loading of MCPs so that they don't eat your window from the start anymore. Previously I would've recommended converting MCPs into skills where you can, offloading the functionality to enact an MCP in one of two ways: by enabling it at that time (less ideal since you need to leave and resume session) or by having skills that use the CLI analogues to the MCP (if they exist) and having the skill be the wrapper around it - essentially having it act as a pseudo-MCP.這與我收到的其他一些問題有關。自從我發布原文以來，在過去的幾天裡，Boris 和 Claude Code 團隊在記憶體管理和優化方面取得了很大進展，主要是在 MCP 的延遲載入方面，這樣它們就不會從一開始就佔用大量視窗空間了。之前我會建議盡可能將 MCP 轉換為技能，並透過以下兩種方式之一卸載執行 MCP 的功能：在執行時啟用（不太理想，因為需要退出並重新進入會話），或者使用與 MCP 類似的 CLI 命令（如果存在），並讓技能作為其包裝器——本質上是讓它充當偽 MCP 的角色。

With **lazy loading**, the context window issue is mostly solved. But token usage and cost is not solved in the same way. The CLI + skills approach is still a token optimization method that may have results on par or near the effectiveness of using an MCP. Furthermore you can run MCP operations via CLI instead of in-context which reduces token usage significantly, especially useful for heavy MCP operations like database queries or deployments.透過**延遲加載** ，上下文視窗問題基本上已解決。但令牌的使用和成本問題並未同等解決。 CLI + 技術方法仍然是一種令牌優化方法，其效果可能與使用 MCP 相當甚至接近。此外，您可以透過 CLI 而不是在上下文中執行 MCP 操作，從而顯著降低令牌使用量，這對於資料庫查詢或部署等耗費資源的 MCP 操作尤其有用。

## VIDEO?影片?

As you suggested I'm thinking this paired with some of the other questions warrants a video to go alongside this article which covers these things.正如你所建議的，我認為這個問題結合其他一些問題，值得製作一個影片來配合這篇文章，而影片內容將涵蓋這些方面。

**Cover an END-TO-END PROJECT utilizing tactics from both articles:運用兩篇文章中的策略，完成一個端到端的專案報導：**

- Full project setup with configs from the shorthand guide完整的項目設置，配置參考速查指南
- Advanced techniques from this longform guide in action本長篇指南中的進階技巧實戰演示
- Real-time token optimization實時代幣優化
- Verification loops in practice實踐中的驗證循環
- Memory management across sessions跨會話的記憶體管理
- The two-instance kickoff pattern兩次開球模式
- Parallel workflows with git worktrees使用 Git 工作樹的平行工作流程
- Screenshots and recordings of actual workflow實際工作流程的螢幕截圖和錄影

I'll see what I can do.我看看我能做些什麼。

## References參考

\- \[Anthropic: Demystifying evals for AI agents\]([https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents)) (Jan 2026)

\- Anthropic: "Claude Code Best Practices" (Apr 2025)- Anthropic：《Claude Code 最佳實踐》（2025 年 4 月）

\- Fireworks AI: "Eval Driven Development with Claude Code" (Aug 2025)- Fireworks AI：「使用 Claude Code 進行評估驅動開發」（2025 年 8 月）

\- \[YK: 32 Claude Code Tips\]([https://agenticcoding.substack.com/p/32-claude-code-tips-from-basics-to](https://agenticcoding.substack.com/p/32-claude-code-tips-from-basics-to)) (Dec 2025)

\- Addy Osmani: "My LLM coding workflow going into 2026"- Addy Osmani：“我的 LLM 編碼工作流程展望 2026 年”

\- [@PerceptualPeak](https://x.com/@PerceptualPeak): Sub-Agent Context Negotiation

\- [@menhguin](https://x.com/@menhguin): Agent Abstractions Tierlist

\- [@omarsar0](https://x.com/@omarsar0): Compound Effects Philosophy

\- \[RLanceMartin: Session Reflection Pattern\]([https://rlancemartin.github.io/2025/12/01/claude\_diary/](https://rlancemartin.github.io/2025/12/01/claude_diary/))

\- [@alexhillman](https://x.com/@alexhillman): Self-Improving Memory System

## Synthesis

- [[Claude Code longform practices]]

## Related in vault

- [[Clippings]]
- [[The Shorthand Guide to Everything Claude Code克勞德代碼速記指南]]
- [[AI Agents]]
- [[AGENTS]]