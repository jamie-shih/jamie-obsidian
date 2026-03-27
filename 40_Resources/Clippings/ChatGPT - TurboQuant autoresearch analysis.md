---
title: "ChatGPT - TurboQuant autoresearch analysis"
source: "https://chatgpt.com/c/69c64bff-f4e0-83ab-b272-197d01252b20"
author:
  - "[[ChatGPT]]"
published:
created: 2026-03-27
categories:
  - "[[Machine Learning]]"
topics:
  - "[[KV cache quantization]]"
  - "[[autoresearch - iteration methodology]]"
type: clipping
source_type: web
status: parsed
tags:
  - clippings
  - turbo-quant
  - autoresearch
  - kv-cache
  - llm-optimization
---

> [!abstract] 摘要
> 一段 ChatGPT 對話紀錄，核心問題：`github.com/BioInfo/turboquant-dgx` 如何使用 autoresearch？解析涵蓋 `batch_run.py`、`program.md`、`infer.py` 三個組件的角色，以及 autoresearch 在 repo 中定位為「Phase 4 / autonomous parameter optimization」。第二段比較 [[Karpathy autoresearch]] 原版（真正的 LLM agent loop）與 turboquant 簡化版（parameter sweep + logging）的本質差異。

> [!tip] 重點摘錄
> - **turboquant autoresearch 的本質**：不是真正的 LLM agent，而是「用腳本反覆改 `infer.py` 的量化設定，執行 benchmark，根據 metrics 留下好的配置，並把所有實驗結果記錄下來」
> - **三組件架構**：`program.md`（agent 指令定義）→ `batch_run.py`（執行器，regex 改寫 CONFIG + subprocess 跑 infer）→ `infer.py`（評測 harness，回傳單行 JSON）
> - **CONFIG search space**：`num_bits`、`quantize_values`、`codebook_iterations`、`use_qjl`、`qjl_projection_dim`、`eval_context`
> - **評估指標**：`cosine_sim`、`compression_ratio`、`throughput_tok_s`、`peak_vram_mb`
> - **保守設計**：`program.md` 明確限制「ONLY modify the CONFIG dict in infer.py」，研究代理只能在有限 search space 內探索
> - **與 Karpathy 的關鍵差異**：Karpathy 版本用 LLM 自己想實驗、可任意改 code、LLM 理解結果並決定下一步（open-ended）；turboquant 版本是固定 search space、只 parse JSON、無真正決策能力

> [!warning] 已知問題
> `batch_run.py` 原始碼接受 `sys.argv[1]` 的 JSON experiment list，但 README 寫 `--budget 100`，兩者介面不一致。repo 此段可能仍在調整中。

## Karpathy vs TurboQuant autoresearch 對比

| 功能 | Karpathy autoresearch | turboquant autoresearch |
| --- | --- | --- |
| 實驗生成 | LLM 自己想 | 手動 / 固定 search space |
| 改 code | 任意修改 | 只能改 CONFIG |
| 評估 | LLM 理解結果 | 只 parse JSON |
| 決策 | LLM 決定下一步 | 沒有（或非常弱） |
| 探索能力 | 高（open-ended） | 低（grid/random search） |
| 本質 | AI research agent | 自動 benchmark runner |

## 相關連結

- [[TurboQuant]] — paper 與技術背景
- [[Karpathy autoresearch]] — 原版 autoresearch framework
- [[KV cache quantization]] — quantization 技術脈絡
- [[autoresearch - iteration methodology]] — 方法論整合草稿

## 原始對話內容

### 問題一：turboquant-dgx repo 如何使用 autoresearch？

這個 repo 裡的 `autoresearch`，本質上是在做**自動化參數搜尋**，幫 TurboQuant 找出比較好的 KV cache quantization 設定，不是把整個研究流程都自動生成，而是把「改參數 → 跑實驗 → 記錄結果」這段自動化。README 直接把它稱為 **"Autonomous experiment runner"**，快速開始指令：

```bash
python autoresearch/batch_run.py --budget 100
```

運作方式：

1. `autoresearch/program.md` 先定義「研究代理」該怎麼做：讀 `infer.py` 的目前設定，提出假設，只改 `CONFIG` 區塊，執行 `python infer.py`，讀最後一行輸出的 JSON metrics，然後決定保留或丟棄，最後把結果 append 到 `results.tsv`。
2. 真正被改的是 `autoresearch/infer.py` 裡的 `CONFIG`，search space 包含：`num_bits`、`quantize_values`、`codebook_iterations`、`use_qjl`、`qjl_projection_dim`、`eval_context`。
3. `autoresearch/batch_run.py` 是執行器：用 regex 改寫 `infer.py` 裡的 `CONFIG` → 用 `subprocess.run()` 執行 `python3 infer.py` → 從 stdout 最後一行抓 JSON 結果 → 寫進 `results.tsv` → 失敗時標成 `crash` 或 `timeout`。
4. `infer.py` 是評測 harness：載入模型、建立 `TurboQuantCache`，跑一次 generation，回傳 JSON 結果（壓縮率用理論 FP16 KV 大小除以 quantized cache 實際 memory usage；吞吐用生成 token 數除以耗時）。

`CLAUDE.md` 和 `PROGRESS.md` 顯示這件事在 repo 的定位是 **Phase 4 / autonomous parameter optimization**，也就是核心 library 和 kernel 完成後，用 autoresearch 去找更好的 production config。

### 問題二：跟 karpathy/autoresearch 是相同的邏輯嗎？

**概念上有借鏡，但實作層級差很多，不是同一套邏輯。**

> Karpathy 的 autoresearch = 「通用 AI 研究代理框架」
> turboquant 的 autoresearch = 「簡化版、自動跑參數實驗的腳本系統」

**有一部分是一樣的：** 兩者都在做「自動提出實驗 → 執行 → 評估 → 記錄 → 再試下一個」，這是 **research loop automation（研究迭代自動化）**。turboquant 的 `program.md` 明顯模仿 Karpathy 那套「agent instructions」設計（有規則、有任務、有觀察、有記錄）。

**最大差異：** Karpathy 版本是真正的 AI agent，用 LLM 想實驗、改 code（不限 CONFIG）、分析結果、決定下一步，是 open-ended 的 research system。turboquant 版本沒有真正的 LLM agent loop，只是改 config、跑程式、記錄結果，本質是 **parameter sweep + logging system**，外面包了一層「看起來像 agent 的 program.md」。

為什麼 turboquant 要這樣做？這是**工程上合理的取捨**：在已知 search space 內搜尋、成本低、結果可重現、不需要 LLM API。代價是不會真的「發現新方法」，只是找最佳參數，沒有 research creativity。

> turboquant 的 autoresearch **只是「模仿 Karpathy 架構精神」的簡化版工具，不是完整的 AI 研究代理系統。**
