---
categories:
  - "[[AI Agents]]"
type: reference
created: 2026-03-26
tags:
  - research
status: draft
---

Perplexity Computer 將「可橫向擴展的沙箱矩陣 + 多模型編排 + 任務圖並行」綁成一條執行鏈：隔離與冷啟動速度來自 [[E2B Firecracker sandbox]]，任務拆解與路由來自 [[Multi-model meta-router]] 與 [[Task graph parallel sandboxes]]，長期一致性則靠記憶引擎精簡與跨模型上下文。

## Takeaways

- **Sandbox Matrix**：多個獨立沙箱同時跑不同子任務，橫向擴展吞吐而非單線程堆模型。
- **安全與邊界**：微虛擬機隔離、連接器與瀏覽器自動化仍在沙箱內；搭配人類檢查點與審計日誌降低不可逆操作風險。
- **設計啟發**：專業化分工 + 彈性伸縮 + 任務圖排程；提示可結構化為 Goal / Inputs / Outputs / Guardrails / Confirm。

## Source

- [[Perplexity Computer 深度解析：Sandbox Matrix 维护机制与快速任务执行的技术内幕]]
- 參考實體：[[Perplexity Computer]]、[[Claude Code]]

## Atomic concepts

- [[Sandbox Matrix (Perplexity Computer)]]
- [[E2B Firecracker sandbox]]
- [[Multi-model meta-router]]
- [[Task graph parallel sandboxes]]
