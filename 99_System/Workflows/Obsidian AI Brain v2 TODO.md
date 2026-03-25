---
categories:
  - "[[Projects]]"
created: 2026-03-25
status:
  - "[[Active]]"
tags:
  - obsidian
  - ai
  - workflow
  - todo
---
## Scope

- 目標：以「不破壞現有 vault」為前提，將本 repo 演進到 **Obsidian AI Brain v2**（Capture → Parse → Execute → Knowledge）。
- 原則：先新增能力，再搬遷內容；所有搬遷 / 重命名都需人工確認。

## TODO（依執行順序）

## Phase 0 — Repo 基線盤點

- [x] 盤點目前可沿用目錄：`Clippings/`、`Notes/`、`References/`、`Categories/`、`Templates/`、`Daily/`。
- [x] 盤點既有模板可復用項目（尤其 `Templates/Clipping Template.md` 與 `Templates/Bases/*.base`）。
- [x] 定義 migration 決策：
  - [x] 保留舊路徑並雙軌運行 4 週。
  - [x] 第 2 階段再導入 `00_Inbox/` 等新路徑（本次已完成新路徑建立，但未搬遷舊檔）。

## Phase 1 — 新結構（只新增，不搬檔）

- [x] 新增資料夾：
  - [x] `00_Inbox/Clippings Queue/`
  - [x] `00_Inbox/Fleeting Notes/`
  - [x] `20_Notes/Concepts/`
  - [x] `20_Notes/Topics/`
  - [x] `20_Notes/Projects/`
  - [x] `20_Notes/MOCs/`
  - [x] `30_Research/Active/`
  - [x] `30_Research/Drafts/`
  - [x] `30_Research/Canvases/`
  - [x] `40_Resources/Clippings/`
  - [x] `40_Resources/Sources/`
  - [x] `40_Resources/References/`
  - [x] `50_Templates/Clipper Templates/`
  - [x] `50_Templates/Note Templates/`
  - [x] `60_Bases/Reading List/`
  - [x] `60_Bases/Topic Index/`
  - [x] `60_Bases/Project Index/`
  - [x] `99_System/Prompts/`
  - [x] `99_System/Scripts/`
  - [x] `99_System/Dashboards/`
- [x] 不改動既有路徑中的舊檔案（先保持可用）。

## Phase 2 — Capture 層（obsidian-clipper）

- [x] 在 `50_Templates/Clipper Templates/` 新增模板：
  - [x] `article-template.md`
  - [x] `github-repo-template.md`
  - [x] `video-template.md`
  - [x] `paper-template.md`
- [x] 統一 frontmatter（`categories`、`created`、`url`、`author`、`status`、`tags`）。
- [ ] 將 clipper 預設輸出切到 `00_Inbox/Clippings Queue/`（待在 Obsidian 插件內設定）。
- [x] 驗證新剪藏檔名規則：`{{date}} - {{title}}.md`（已在模板流程中採用）。

## Phase 3 — Parse 層（obsidian-skills + prompt）

- [x] 建立 `99_System/Prompts/parse-clippings.md`。
- [x] 定義 parse pipeline：清噪 → 摘要 → 概念 → topic → wikilinks → 待辦。
- [x] 明確輸出路徑：
  - [x] 原文保存到 `40_Resources/Clippings/`
  - [x] 中間稿寫入 `30_Research/Active/`
  - [x] 概念寫入 `20_Notes/Concepts/`
  - [x] 主題寫入 `20_Notes/Topics/`
- [x] 針對 `GitHub repo clipping` 建立專用提問模板（用途、整合點、下一步）。

## Phase 4 — Execute 層（Obsidian CLI + scripts）

- [x] 在 `99_System/Scripts/` 新增：
  - [x] `open-today.sh`
  - [x] `parse-inbox.sh`
  - [x] `weekly-review.sh`
  - [x] `repo-intake.sh`
- [x] 每支腳本提供 `dry-run` 模式。
- [x] 串接 CLI 基本指令：
  - [x] `obsidian daily`
  - [x] `obsidian search query="..."`
  - [x] `obsidian daily:append content="..."`

## Phase 5 — Knowledge 層（Bases / Dashboard / MOC）

- [x] 新增 `.base`：
  - [x] `60_Bases/Reading List/Reading List.base`
  - [x] `60_Bases/Topic Index/Topic Index.base`
  - [x] `60_Bases/Project Index/Project Index.base`
- [x] 新增首頁 dashboard（顯示 Inbox、Active、Topics、Today）。
- [x] 建立 1 個 MOC 範本，統一 topic 匯總格式。

## Phase 6 — 驗收與遷移

- [ ] 執行 2 週試運行，不做批次搬檔。
- [ ] 追蹤 KPI：
  - [ ] Inbox 平均停留天數
  - [ ] clipping → concept/topic 轉化率
  - [ ] 週回顧完成率
- [ ] 產出「舊資料搬遷提案」清單（僅提案，不直接執行）。
- [ ] 待人工核准後，再開始小批次搬遷。

## Definition of Done

- [ ] 新 clipping 全部走 `00_Inbox/Clippings Queue/`（待完成 clipper plugin 設定）。
- [ ] 每日可自動 append 今日重點到 Daily（腳本已建立，待接入排程）。
- [ ] 每週可自動輸出 review 並更新至少一個 Topic（腳本已建立，待實跑驗證）。
- [x] Reading List / Topic Index / Project Index 可查詢且可維護。
