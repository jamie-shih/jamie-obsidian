---
title: "The Shorthand Guide to Everything Claude Code克勞德代碼速記指南"
categories:
  - "[[Clippings]]"
type: clipping
source: web
tags:
  - clippings
author:
  - "[[affaanmustafa]]"
url: https://x.com/affaanmustafa/status/2012378465664745795
created: 2026-03-12
published: 2025-09-16
topics:
  - "[[Claude Code]]"
  - "[[AI Agents]]"
  - "[[Context Management]]"
  - "[[LLM]]"
status: archive
---
Here's my complete setup after 10 months of daily use: skills, hooks, subagents, MCPs, plugins, and what actually works.這是我經過 10 個月的日常使用後的完整設定：技能、鉤子、子代理、MCP、插件以及實際有效的功能。

Been an avid Claude Code user since the experimental rollout in Feb, and won the Anthropic x Forum Ventures hackathon with [Zenith](https://zenith.chat/) alongside [@DRodriguezFX](https://x.com/@DRodriguezFX) completely using Claude Code. 自從二月實驗性推出以來，我一直是 Claude Code 的忠實用戶，並贏得了 Anthropic x Forum Ventures 黑客馬拉松大賽。 [Zenith](https://zenith.chat/) 旁邊 [@DRodriguezFX](https://x.com/@DRodriguezFX) 完全使用克勞德代碼。

> Sep 16, 2025
> 
> took the W at the @AnthropicAI x @forumventures hackathon in NYC thanks for hosting guys was a great event (and for the 15k in Anthropic Credits) @DRodriguezFX and I built PMFProbe to take founders from 0 -> 1, validate your idea at the pre MVP stage more to come soon拿下勝利 @AnthropicAI x @forumventures 紐約黑客松 感謝各位的組織，活動非常棒（也感謝你們提供的15,000美元人道積分）。 @DRodriguezFX 我創建 PMFProbe 的目的是幫助創辦人從零開始，在 MVP 之前的階段驗證他們的想法。 更多內容即將推出

## Skills and Commands技能和指令

Skills operate like rules, constricted to certain scopes and workflows. They're shorthand to prompts when you need to execute a particular workflow.技能就像規則一樣，只能在特定的範圍和工作流程中使用。它們是執行特定工作流程時發出的提示的簡寫形式。

After a long session of coding with Opus 4.5, you want to clean out dead code and loose .md files? 使用 Opus 4.5 長時間編碼後，您是否想要清理無用程式碼和遺失的 .md 檔案？

Run **/refactor-clean**. Need testing? **/tdd**, **/e2e**, **/test-coverage**. Skills and commands can be chained together in a single prompt運行 **/refactor-clean** 。需要測試？ **/tdd** 、 **/e2e** 、 **/test-coverage** 。可以在單一提示符號中將技能和命令串聯起來。

![Image](https://pbs.twimg.com/media/G-0-_fZagAA9Kqk?format=jpg&name=large)

chaining commands together將命令串聯起來

I can make a skill that updates codemaps at checkpoints - a way for Claude to quickly navigate your codebase without burning context on exploration.我可以創建一個技能，在檢查點更新程式碼映射——這樣 Claude 就可以快速瀏覽你的程式碼庫，而不會在探索過程中丟失上下文資訊。

**~/.claude/skills/codemap-updater.md**

Commands are skills executed via slash commands. They overlap but are stored differently:指令是透過斜線指令執行的技能。它們之間有重疊之處，但儲存方式不同：

- **Skills:** ~/.claude/skills - broader workflow definitions**技能：** ~/.claude/skills - 更廣泛的工作流程定義
- **Commands:** ~/.claude/commands - quick executable prompts**指令：** ~/.claude/commands - 快速執行提示

```bash
# Example skill structure
~/.claude/skills/
  pmx-guidelines.md      # Project-specific patterns
  coding-standards.md    # Language best practices
  tdd-workflow/          # Multi-file skill with README.md
  security-review/       # Checklist-based skill
```

## Hooks鉤子

Hooks are trigger-based automations that fire on specific events. Unlike skills, they're constricted to tool calls and lifecycle events.鉤子是基於觸發器的自動化流程，會在特定事件發生時觸發。與技能不同，它們僅限於工具呼叫和生命週期事件。

**Hook Types鉤子類型**

1. **PreToolUse** - Before a tool executes (validation, reminders)**工具預使用** \- 在工具執行之前（驗證、提醒）
2. **PostToolUse** - After a tool finishes (formatting, feedback loops)**工具使用**後 - 工具完成後（格式化、回饋循環）
3. **UserPromptSubmit** - When you send a message**使用者提示提交** \- 當您發送訊息時
4. **Stop** - When Claude finishes responding**停止** －當克勞德回答完畢時
5. **PreCompact** - Before context compaction**預壓縮** \- 上下文壓縮之前
6. **Notification** - Permission requests**通知** \- 權限請求

**Example: tmux reminder before long-running commands例如：tmux 在長時間運行命令之前發出提醒**

```json
{
  "PreToolUse": [
    {
      "matcher": "tool == \"Bash\" && tool_input.command matches \"(npm|pnpm|yarn|cargo|pytest)\"",
      "hooks": [
        {
          "type": "command",
          "command": "if [ -z \"$TMUX\" ]; then echo '[Hook] Consider tmux for session persistence' >&2; fi"
        }
      ]
    }
  ]
}
```

![Image](https://pbs.twimg.com/media/G-1Gwvab0AM7Xr9?format=png&name=large)

Example of what feedback you get in Claude Code, while running a PostToolUse hook以下是在 Claude Code 中執行 PostToolUse 鉤子時收到的回饋範例

**Pro tip:** Use the \`hookify\` plugin to create hooks conversationally instead of writing JSON manually. Run **/hookify** and describe what you want.**專業提示：** 使用 \`hookify\` 外掛程式可以以對話方式建立鉤子，而無需手動編寫 JSON 程式碼。執行 **\`/hookify\` 命令**並描述您的需求。

## Subagents次級代理商

Subagents are processes your orchestrator (main Claude) can delegate tasks to with limited scopes. They can run in background or foreground, freeing up context for the main agent.子代理程式是編排器（主代理 Claude）可以委派任務的進程，它們擁有有限的權限範圍。子代理程式可以在背景或前台運行，從而為主代理程式釋放上下文資源。

Subagents work nicely with skills - a subagent capable of executing a subset of your skills can be delegated tasks and use those skills autonomously. They can also be sandboxed with specific tool permissions.子代理與技能配合使用效果很好－能夠執行部分技能的子代理人可以被委派任務，並自主使用這些技能。它們也可以被隔離在沙盒環境中，並擁有特定的工具權限。

```bash
# Example subagent structure
~/.claude/agents/
  planner.md           # Feature implementation planning
  architect.md         # System design decisions
  tdd-guide.md         # Test-driven development
  code-reviewer.md     # Quality/security review
  security-reviewer.md # Vulnerability analysis
  build-error-resolver.md
  e2e-runner.md
  refactor-cleaner.md
```

Configure allowed tools, MCPs, and permissions per subagent for proper scoping.為每個子代理程式配置允許的工具、MCP 和權限，以實現正確的範圍界定。

## Rules and Memory規則與記憶

Your \`.rules\` folder holds \`.md\` files with best practices Claude should ALWAYS follow. Two approaches:您的 \`.rules\` 資料夾包含 \`.md\` 文件，其中列出了 Claude 應該始終遵循的最佳實踐。有兩種方法：

1. **Single CLAUDE.md** - Everything in one file (user or project level)**單一 CLAUDE.md 檔案** \- 所有內容都在一個檔案中（使用者層級或專案層級）
2. **Rules folder -** Modular \`.md\` files grouped by concern**規則資料夾 -** 按關注點分組的模組化 \`.md\` 文件

```bash
~/.claude/rules/
  security.md      # No hardcoded secrets, validate inputs
  coding-style.md  # Immutability, file organization
  testing.md       # TDD workflow, 80% coverage
  git-workflow.md  # Commit format, PR process
  agents.md        # When to delegate to subagents
  performance.md   # Model selection, context management
```

**Example rules: 規則範例：**

- No emojis in codebase程式碼庫中沒有表情符號
- Refrain from purple hues in frontend前端設計應避免使用紫色調。
- Always test code before deployment部署前務必測試程式碼。
- Prioritize modular code over mega-files優先考慮模組化程式碼，而不是大型檔案。
- Never commit console.logs永遠不要提交 console.log 檔案。

## MCPs (Model Context Protocol)MCP（模型上下文協定）

MCPs connect Claude to external services directly. Not a replacement for APIs - it's a prompt-driven wrapper around them, allowing more flexibility in navigating information.MCP 將 Claude 直接連接到外部服務。它並非 API 的替代品，而是對 API 的提示驅動式封裝，從而在資訊導航方面提供了更大的靈活性。

**Example**: Supabase MCP lets Claude pull specific data, run SQL directly upstream without copy-paste. Same for databases, deployment platforms, etc.**例如** ：Supabase MCP 允許 Claude 提取特定數據，並直接向上游運行 SQL，無需複製貼上。資料庫、部署平台等也同樣適用。

![Image](https://pbs.twimg.com/media/G-1KHqfawAA-PPK?format=jpg&name=large)

Example of the supabase mcp listing the tables within the public schema範例：superbase mcp 列出公共模式中的表

**Chrome in Claude:** is a built-in plugin MCP that lets Claude autonomously control your browser - clicking around to see how things work.**Claude 中的 Chrome：** 是內建插件 MCP，它可以讓 Claude 自主控制你的瀏覽器——點擊瀏覽以了解其工作原理。

**CRITICAL: Context Window Management關鍵：上下文視窗管理**

Be picky with MCPs. I keep all MCPs in user config but **disable everything unused**. Navigate to **/plugins** and scroll down or run **/mcp**.要謹慎選擇 MCP。我把所有 MCP 都保留在使用者設定中，但**停用所有未使用的** 。導航到 **/plugins** 並向下滾動，或運行 **/mcp** 。

Your 200k context window before compacting might only be 70k with too many tools enabled. Performance degrades significantly.壓縮前 200k 的上下文窗口，如果啟用了過多工具，可能只有 70k。性能會顯著下降。

![Image](https://pbs.twimg.com/media/G-1K2ZJawAAQnV3?format=jpg&name=large)

using /plugins to navigate to MCPs to see which ones are currently installed and their status 使用 /plugins 導航至 MCP，查看目前已安裝的插件及其狀態

**Rule of thumb:** Have 20-30 MCPs in config, but keep under 10 enabled / under 80 tools active.**經驗法則：** 配置中保留 20-30 個 MCP，但啟用的 MCP 不超過 10 個，啟動的 MCP 不超過 80 個。

## Plugins外掛

Plugins package tools for easy installation instead of tedious manual setup. A plugin can be a skill + MCP combined, or hooks/tools bundled together.插件將工具打包在一起，方便安裝，無需繁瑣的手動設定。一個插件可以是技能和 MCP 的組合，也可以是鉤子/工具的捆綁。

**Installing plugins: 安裝插件：**

```bash
# Add a marketplace
claude plugin marketplace add https://github.com/mixedbread-ai/mgrep

# Open Claude, run /plugins, find new marketplace, install from there
```

![Image](https://pbs.twimg.com/media/G-1Loo1bYAAI_tz?format=jpg&name=large)

displaying the newly installed Mixedbread-Grep marketplace顯示新安裝的 Mixedbread-Grep 市場

**LSP Plugins:** are particularly useful if you run Claude Code outside editors frequently. Language Server Protocol gives Claude real-time type checking, go-to-definition, and intelligent completions without needing an IDE open.**LSP 插件：** 如果您經常在編輯器之外運行 Claude Code，它們將特別有用。語言伺服器協定（LSP）使 Claude 無需開啟 IDE 即可實現即時類型檢查、跳到定義和智慧程式碼補全。

```bash
# Enabled plugins example
typescript-lsp@claude-plugins-official  # TypeScript intelligence
pyright-lsp@claude-plugins-official     # Python type checking
hookify@claude-plugins-official         # Create hooks conversationally
mgrep@Mixedbread-Grep                   # Better search than ripgrep
```

Same warning as MCPs - watch your context window.與 MCP 相同的警告——請注意上下文視窗。

## Tips and Tricks技巧和竅門

**Keyboard Shortcuts鍵盤快速鍵**

- **Ctrl+U** - Delete entire line (faster than backspace spam)**Ctrl+U** - 刪除整行（比狂按退格鍵更快）
- **!** - Quick bash command prefix**!** - 快速 bash 指令前綴
- **@** - Search for files**@** - 搜尋文件
- **/** - Initiate slash commands**/** - 發起斜杠命令
- **Shift+Enter** - Multi-line input**Shift+Enter** - 多行輸入
- **Tab** - Toggle thinking display**標籤頁** \- 切換思維顯示
- **Esc Esc** - Interrupt Claude / restore code**Esc Esc** - 中斷 Claude / 恢復程式碼

**Parallel Workflows並行工作流程**

**/fork** - Fork conversations to do non-overlapping tasks in parallel instead of spamming queued messages**/fork** - 分支對話，以便並行執行不重疊的任務，而不是向佇列中發送大量訊息。

**Git Worktrees** - For overlapping parallel Claudes without conflicts. Each worktree is an independent checkout**Git 工作樹** \- 用於並行重疊且無衝突的 Claude 分支。每個工作樹都是獨立的檢出。

```bash
git worktree add ../feature-branch feature-branch
# Now run separate Claude instances in each worktree
```

**tmux for Long-Running Commands:** Stream and watch logs/bash processes Claude runs.**tmux 用於長時間運行的命令：** 串流和監視 Claude 運行的日誌/bash 進程。

<video preload="none" tabindex="-1" playsinline="" aria-label="Embedded video" poster="https://pbs.twimg.com/amplify_video_thumb/2012355175609188352/img/W8EylFWmB9IKfdTV.jpg" style="width: 100%; height: 100%; position: absolute; background-color: black; top: 0%; left: 0%; transform: rotate(0deg) scale(1.005);"><source type="video/mp4" src="https://x.com/a8504ec2-9e34-4cd2-a9d9-d4c8edaffb03"></video>

![](https://pbs.twimg.com/amplify_video_thumb/2012355175609188352/img/W8EylFWmB9IKfdTV.jpg?name=large)

letting claude code spin up the frontend and backend servers and monitoring the logs by attaching to the session using tmux讓 Claude Code 啟動前端和後端伺服器，並透過 tmux 連接到會話來監控日誌。

```bash
tmux new -s dev
# Claude runs commands here, you can detach and reattach
tmux attach -t dev
```

**mgrep > grep:** \`mgrep\` is a significant improvement from ripgrep/grep. Install via plugin marketplace, then use the **/mgrep** skill. Works with both local search and web search.**mgrep > grep：** \`mgrep\` 是 ripgrep/grep 的重大改進。透過插件市場安裝，然後使用 **/mgrep** 技能。支援本地搜尋和網路搜尋。

```bash
mgrep "function handleSubmit"  # Local search
mgrep --web "Next.js 15 app router changes"  # Web search
```

**Other Useful Commands其他實用命令**

- **/rewind** - Go back to a previous state**/rewind** - 回到之前的狀態
- **/statusline** - Customize with branch, context %, todos**/statusline** - 可自訂分支、上下文、百分比、待辦事項
- **/checkpoints** - File-level undo points**/checkpoints** - 檔案級撤銷點
- **/compact** \- Manually trigger context compaction**/compact** - 手動觸發上下文壓縮

**GitHub Actions CI/CD**

Set up code review on your PRs with GitHub Actions. Claude can review PRs automatically when configured.使用 GitHub Actions 為你的 PR 設定程式碼審查。配置完成後，Claude 可以自動檢視 PR。

![Image](https://pbs.twimg.com/media/G-1U7nSbAAAK7hf?format=jpg&name=large)

claude approving a bug fix PR克勞德批准了修復漏洞的公關稿

**Sandboxing沙盒**

Use sandbox mode for risky operations - Claude runs in restricted environment without affecting your actual system. (Use --dangerously-skip-permissions - to do the opposite of this and let claude roam free, this can be destructive if not careful.)對於高風險操作，請使用沙盒模式—Claude 將在受限環境中運行，不會影響您的實際系統。 （使用 \`--dangerously-skip-permissions\` 參數可以反其道而行之，讓 Claude 自由運行，但如果不小心，這可能會造成破壞。）

## On Editors關於編輯

While an editor isn't needed it can positively or negatively impact your Claude Code workflow. While Claude Code works from any terminal, pairing it with a capable editor unlocks real-time file tracking, quick navigation, and integrated command execution.雖然並非必須使用編輯器，但它會對你的 Claude Code 工作流程產生正面或負面的影響。 Claude Code 可在任何終端運行，但搭配功能強大的編輯器使用，可解鎖即時檔案追蹤、快速導航和整合命令執行等功能。

**Zed (My Preference)Zed（我的偏好）**

I use [Zed](https://zed.dev/) - a Rust-based editor that's lightweight, fast, and highly customizable.我使用[澤德](https://zed.dev/) \- 一款基於 Rust 的編輯器，它輕量級、速度快、高度可自訂。

**Why Zed works well with Claude Code:Zed 與 Claude Code 配合良好的原因：**

- **Agent Panel Integration** - Zed's Claude integration lets you track file changes in real-time as Claude edits. Jump between files Claude references without leaving the editor**代理面板整合** \- Zed 的 Claude 整合功能讓您可以即時追蹤 Claude 編輯的檔案變更。無需離開編輯器即可在 Claude 引用的檔案之間跳轉。
- **Performance** - Written in Rust, opens instantly and handles large codebases without lag**效能卓越** －採用 Rust 編寫，瞬間打開，即使處理大型程式碼庫也毫無卡頓。
- **CMD+Shift+R Command Palette** - Quick access to all your custom slash commands, debuggers, and tools in a searchable UI. Even if you just want to run a quick command without switching to terminal**CMD+Shift+R 命令面板** \- 透過可搜尋的介面快速存取所有自訂斜杠命令、調試器和工具。即使您只想快速運行命令而無需切換到終端，也能輕鬆使用。
- **Minimal Resource Usage** - Won't compete with Claude for system resources during heavy operations**資源佔用極低** －在高負載運行時不會與克勞德爭奪系統資源
- **Vim Mode** - Full vim keybindings if that's your thing**Vim 模式** \- 完整的 Vim 快捷鍵綁定，如果你喜歡的話

![Image](https://pbs.twimg.com/media/G-1Cy8gbAAA2fE-?format=jpg&name=large)

Zed Editor with custom commands dropdown using CMD+Shift+R.使用 CMD+Shift+R 的 Zed 編輯器，可自訂命令下拉選單。

Following mode shown as the bullseye in the bottom right.跟隨模式顯示在右下角的靶心處。

1. **Split your screen** - Terminal with Claude Code on one side, editor on the other using **將螢幕分成兩半** －一邊是終端機和 Claude Code，另一邊是編輯器，使用以下方式：
2. **Ctrl + G** \- quickly open the file Claude is currently working on in Zed**Ctrl + G** - 在 Zed 中快速開啟 Claude 目前正在處理的文件
3. **Auto-save** - Enable autosave so Claude's file reads are always current**自動儲存** \- 啟用自動儲存功能，以便 Claude 讀取的檔案始終保持最新狀態。
4. **Git integration** - Use editor's git features to review Claude's changes before committing**Git 整合** \- 使用編輯器的 Git 功能在提交之前查看 Claude 的更改
5. **File watchers** - Most editors auto-reload changed files, verify this is enabled**文件監視器** \- 大多數編輯器會自動重新載入已變更的文件，請確認此功能已啟用。

**VSCode / CursorVSCode / 遊標**

This is also a viable choice and works well with Claude Code. You can use it in either terminal format, with automatic sync with your editor using **\\ide** enabling LSP functionality (somewhat redundant with plugins now). Or you can opt for the extension which is more integrated with the Editor and has a matching UI.這也是一個可行的選擇，並且與 Claude Code 相容性很好。你可以在終端機模式下使用它，並透過 **\`\\ide\`** 指令啟用 LSP 功能，實現與編輯器的自動同步（現在有了插件，這個功能有點多餘）。或者，你也可以選擇使用擴充程序，它與編輯器整合度更高，並且擁有匹配的使用者介面。

![Image](https://pbs.twimg.com/media/G-1b3F_aMAApve3?format=jpg&name=large)

from the docs directly at [https://code.claude.com/docs/en/vs-code](https://code.claude.com/docs/en/vs-code)直接摘自文檔 [https://code.claude.com/docs/en/vs-code](https://code.claude.com/docs/en/vs-code)

## My Setup我的配置

**Plugins外掛**

Installed: (I usually only have 4-5 of these enabled at a time)已安裝：（我通常一次只啟用其中 4-5 個）

```markdown
ralph-wiggum@claude-code-plugins       # Loop automation
frontend-design@claude-code-plugins    # UI/UX patterns
commit-commands@claude-code-plugins    # Git workflow
security-guidance@claude-code-plugins  # Security checks
pr-review-toolkit@claude-code-plugins  # PR automation
typescript-lsp@claude-plugins-official # TS intelligence
hookify@claude-plugins-official        # Hook creation
code-simplifier@claude-plugins-official
feature-dev@claude-code-plugins
explanatory-output-style@claude-code-plugins
code-review@claude-code-plugins
context7@claude-plugins-official       # Live documentation
pyright-lsp@claude-plugins-official    # Python types
mgrep@Mixedbread-Grep                  # Better search
```

**MCP ServersMCP 伺服器**

Configured (User Level):已配置（使用者等級）：

```json
{
  "github": { "command": "npx", "args": ["-y", "@modelcontextprotocol/server-github"] },
  "firecrawl": { "command": "npx", "args": ["-y", "firecrawl-mcp"] },
  "supabase": {
    "command": "npx",
    "args": ["-y", "@supabase/mcp-server-supabase@latest", "--project-ref=YOUR_REF"]
  },
  "memory": { "command": "npx", "args": ["-y", "@modelcontextprotocol/server-memory"] },
  "sequential-thinking": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-sequential-thinking"]
  },
  "vercel": { "type": "http", "url": "https://mcp.vercel.com" },
  "railway": { "command": "npx", "args": ["-y", "@railway/mcp-server"] },
  "cloudflare-docs": { "type": "http", "url": "https://docs.mcp.cloudflare.com/mcp" },
  "cloudflare-workers-bindings": {
    "type": "http",
    "url": "https://bindings.mcp.cloudflare.com/mcp"
  },
  "cloudflare-workers-builds": { "type": "http", "url": "https://builds.mcp.cloudflare.com/mcp" },
  "cloudflare-observability": {
    "type": "http",
    "url": "https://observability.mcp.cloudflare.com/mcp"
  },
  "clickhouse": { "type": "http", "url": "https://mcp.clickhouse.cloud/mcp" },
  "AbletonMCP": { "command": "uvx", "args": ["ableton-mcp"] },
  "magic": { "command": "npx", "args": ["-y", "@magicuidesign/mcp@latest"] }
}
```

Disabled per project (context window management):每個項目已停用（上下文視窗管理）：

```markdown
# In ~/.claude.json under projects.[path].disabledMcpServers
disabledMcpServers: [
  "playwright",
  "cloudflare-workers-builds",
  "cloudflare-workers-bindings",
  "cloudflare-observability",
  "cloudflare-docs",
  "clickhouse",
  "AbletonMCP",
  "context7",
  "magic"
]
```

This is the key - I have 14 MCPs configured but only ~ 5-6 enabled per project. Keeps context window healthy.關鍵在於——我配置了 14 個 MCP，但每個專案只啟用 5-6 個。這樣可以保持上下文視窗的良好運作。

**Key Hooks鑰匙鉤**

```json
{
  "PreToolUse": [
    // tmux reminder for long-running commands
    { "matcher": "npm|pnpm|yarn|cargo|pytest", "hooks": ["tmux reminder"] },
    // Block unnecessary .md file creation
    { "matcher": "Write && .md file", "hooks": ["block unless README/CLAUDE"] },
    // Review before git push
    { "matcher": "git push", "hooks": ["open editor for review"] }
  ],
  "PostToolUse": [
    // Auto-format JS/TS with Prettier
    { "matcher": "Edit && .ts/.tsx/.js/.jsx", "hooks": ["prettier --write"] },
    // TypeScript check after edits
    { "matcher": "Edit && .ts/.tsx", "hooks": ["tsc --noEmit"] },
    // Warn about console.log
    { "matcher": "Edit", "hooks": ["grep console.log warning"] }
  ],
  "Stop": [
    // Audit for console.logs before session ends
    { "matcher": "*", "hooks": ["check modified files for console.log"] }
  ]
}
```

**Custom Status Line自訂狀態行**

Shows user, directory, git branch with dirty indicator, context remaining %, model, time, and todo count:顯示使用者、目錄、帶有髒值指示器的 Git 分支、剩餘上下文百分比、模型、時間和待辦事項數量：

![Image](https://pbs.twimg.com/media/G-1iYlHaEAAbS0C?format=jpg&name=large)

example statusline in my Mac root directory我的 Mac 根目錄中的範例狀態行

**Rules Structure規則結構**

```markdown
~/.claude/rules/
  security.md      # Mandatory security checks
  coding-style.md  # Immutability, file size limits
  testing.md       # TDD, 80% coverage
  git-workflow.md  # Conventional commits
  agents.md        # Subagent delegation rules
  patterns.md      # API response formats
  performance.md   # Model selection (Haiku vs Sonnet vs Opus)
  hooks.md         # Hook documentation
```

**Subagents次級代理商**

```markdown
~/.claude/agents/
  planner.md           # Break down features
  architect.md         # System design
  tdd-guide.md         # Write tests first
  code-reviewer.md     # Quality review
  security-reviewer.md # Vulnerability scan
  build-error-resolver.md
  e2e-runner.md        # Playwright tests
  refactor-cleaner.md  # Dead code removal
  doc-updater.md       # Keep docs synced
```

## Key Takeaways重點總結

1. Don't overcomplicate - treat configuration like fine-tuning, not architecture不要把事情複雜化——把配置看成是微調，而不是架構設計。
2. Context window is precious - disable unused MCPs and plugins上下文視窗非常寶貴——禁用未使用的 MCP 和插件
3. Parallel execution - fork conversations, use git worktrees並行執行－建立多個會話，使用 Git 工作樹
4. Automate the repetitive - hooks for formatting, linting, reminders自動化重複性任務－格式化、程式碼檢查、提醒等鉤子
5. Scope your subagents - limited tools = focused execution明確你的子代理範圍－工具有限=執行更有效率。

## References參考

\- [Plugins Reference](https://code.claude.com/docs/en/plugins-reference)\- [插件參考](https://code.claude.com/docs/en/plugins-reference)

\- [Hooks Documentation](https://code.claude.com/docs/en/hooks)\- [鉤子文檔](https://code.claude.com/docs/en/hooks)

\- [Checkpointing](https://code.claude.com/docs/en/checkpointing)\- [檢查點](https://code.claude.com/docs/en/checkpointing)

\- [Interactive Mode](https://code.claude.com/docs/en/interactive-mode)\- [互動模式](https://code.claude.com/docs/en/interactive-mode)

\- [Memory System](https://code.claude.com/docs/en/memory)\- [記憶體系統](https://code.claude.com/docs/en/memory)

\- \[[Subagents](https://code.claude.com/docs/en/sub-agents)\]- \[ [次級代理商](https://code.claude.com/docs/en/sub-agents) \]

\- \[[MCP Overview](https://code.claude.com/docs/en/mcp-overview)\]- \[ [MCP 概述](https://code.claude.com/docs/en/mcp-overview) \]

**Note**: This is a subset of detail. I might make more posts on specifics if people are interested.**註** ：這只是部分細節。如果大家有興趣，我可能會發布更多具體內容。

## Synthesis

- [[Claude Code shorthand setup]]

## Related in vault

- [[Clippings]]
- [[The Longform Guide to Everything Claude Code克勞德代碼全攻略長篇指南]]
- [[AI Agents]]
- [[AGENTS]]