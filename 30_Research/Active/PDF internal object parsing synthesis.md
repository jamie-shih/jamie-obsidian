---
categories:
  - "[[AI Agents]]"
type: reference
created: 2026-03-26
tags:
  - research
status: draft
---

從 PDF 內部物件還原「可讀結構」是分層問題：字元級幾何與運算子最可靠；行塊與段落依賴規則與幾何啟發；閱讀順序在複雜版面上需要強於簡單 XY 排序的演算法。根本限制是 [[PDF presentation vs structure]]——版面語意常需從座標推斷，邊界不確定時可引入 [[LLM-assisted PDF paragraph boundaries]]。

## Takeaways

- **三層**：字元／文本塊／文檔（段落 + 閱讀順序）；底層可規則化，越高層越依賴假設與模型。
- **工具鏈**：pdfminer 類參數控制字元→詞→行→塊；opendataloader-pdf 等補段落與 [[XY-Cut reading order]]。
- **與 LLM 結合**：規則先聚類與標記「模糊邊界」，再對少數邊界做語義判斷，控成本與可解釋性。

## Source

- [[PDF内部对象解析调研 - yang_luo - Confluence]]

## Atomic concepts

- [[PDF presentation vs structure]]
- [[pdfminer character to text block clustering]]
- [[XY-Cut reading order]]
- [[LLM-assisted PDF paragraph boundaries]]
