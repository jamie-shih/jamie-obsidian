---
categories:
  - "[[AI Agents]]"
type: reference
created: 2026-03-26
tags:
  - research
status: draft
---

長文補齊「設定就緒之後」的生產性細節：token 經濟、跨會話狀態、驗證與平行化、以及把探索上下文與執行上下文分離。與速記指南形成層級關係——先完成基礎配置，再用長文模式對抗 context rot。

## Takeaways

- **記憶與交接**：以技能／命令寫入 `.claude` 內可復用摘要與會話檔，按日或按專案分檔避免污染。
- **策略性壓縮**：在計畫模式下清上下文後依計畫執行；可搭配自動化建議在邏輯節點手動 compact。
- **評測與驗證**：把 agent eval 思維帶進日常流程（證據、對照實驗、可重跑檢查）。

## Source

- [[The Longform Guide to Everything Claude Code克勞德代碼全攻略長篇指南]]
- 配套：[[The Shorthand Guide to Everything Claude Code克勞德代碼速記指南]]

## Atomic concepts

- [[Strategic compaction Claude Code]]
- [[Claude Code hooks and subagents]]
- [[Claude Code skills versus commands]]
