---
categories:
  - "[[AI Agents]]"
type: reference
created: 2026-03-26
tags:
  - research
status: draft
---

`.claude` 是「專案裡可版本化的行為協議」：CLAUDE.md 提供長期規則，`settings.json` 管權限，commands／skills／agents 封裝重複流程；使用者目錄下的 `~/.claude` 則放個人偏好與跨專案狀態。理解 [[Project versus global .claude directory]] 才能安全協作與審計。

## Takeaways

- **CLAUDE.md 最高槓桿**：先寫清建置／測試／禁忌，再漸進拆規則到 `.claude/rules`。
- **權限預設**：明確 allow／deny；至少保護 `.env` 與敏感路徑。
- **成長路徑**：/init → settings → 常用 commands → 規則拆分 → 全域個人 CLAUDE.md。

## Source

- [[Anatomy of the .claude folder]]

## Atomic concepts

- [[Project versus global .claude directory]]
