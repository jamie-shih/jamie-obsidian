---
categories:
  - "[[AI Agents]]"
type: reference
created: 2026-03-26
tags:
  - research
status: draft
---

速記指南定位為 **Claude Code 基礎設施地圖**：Skills、Commands、hooks、subagents、MCP、plugins 的目錄與心智模型，以及「少開 MCP、平行執行、用 hooks 自動化瑣事」等預設好習慣。

## Takeaways

- **Skills vs Commands**：同為流程封裝，存放位置與觸發介面不同；可鏈式呼叫。
- **上下文昂貴**：關閉不用的 MCP／插件；用子代理縮小工具面。
- **進階**：長文指南處理 token／記憶／評測與長會話策略。

## Source

- [[The Shorthand Guide to Everything Claude Code克勞德代碼速記指南]]
- 延伸：[[Claude Code longform practices]]

## Atomic concepts

- [[Claude Code skills versus commands]]
- [[Claude Code hooks and subagents]]
