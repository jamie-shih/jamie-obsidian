---
categories:
  - "[[Workflows]]"
created: 2026-03-25
tags:
  - ai
  - prompt
  - parsing
---
## Goal

將 `00_Inbox/Clippings Queue/` 的內容轉為可執行知識，並保持原文可追溯。

## Parse Pipeline

1. 清噪：移除導覽、廣告、重複區塊。
2. 摘要：輸出 3-7 條可讀摘要。
3. 概念：抽取可複用概念與定義。
4. Topic：歸類到既有或新主題。
5. Wikilinks：補上 `[[...]]` 關聯。
6. 待辦：列出下一步 action items。

## Output Routing

- 原文保存：`40_Resources/Clippings/`
- 中間稿：`30_Research/Active/`
- 概念：`20_Notes/Concepts/`
- 主題：`20_Notes/Topics/`

## GitHub Repo Clipping Questions

- 這個 repo 解決什麼問題？
- 可與現有工作流整合的切入點是什麼？
- 最小可行下一步是什麼（30 分鐘內可完成）？
