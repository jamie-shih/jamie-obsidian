---
categories:
  - "[[AI Agents]]"
type: reference
created: 2026-03-26
tags:
  - research
status: draft
---

兩套 skill-creator 的張力：**OpenAI 路線偏產物與打包**（目錄、frontmatter、漸進載入、腳本初始化與 package）；**Anthropic 路線偏實驗閉環**（測試 prompt、對照 with-skill／baseline、質化／量化評估、description 迭代）。實務上可混用：用打包規範收斂資產，用評測環對抗 [[Anthropic skill undertrigger]]。

## Takeaways

- **責任邊界**：OpenAI 強調「給另一個模型實例讀的說明書」與資源分層；Anthropic 強調觸發率與任務品質證據。
- **工作流**：build pipeline vs measure-and-refine loop；見 [[Skill-creator packaging versus evaluation loop]]。
- **落地**：觸發描述要覆蓋足夠語境；評測集要含 should-trigger 與 should-not-trigger。

## Source

- [[OpenAI vs Anthropic Skill-Creator]]

## Atomic concepts

- [[Anthropic skill undertrigger]]
- [[Skill-creator packaging versus evaluation loop]]
