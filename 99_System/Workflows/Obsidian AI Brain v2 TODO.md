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

- [ ] 盤點目前可沿用目錄：`Clippings/`、`Notes/`、`References/`、`Categories/`、`Templates/`、`Daily/`。
- [ ] 盤點既有模板可復用項目（尤其 `Templates/Clipping Template.md` 與 `Templates/Bases/*.base`）。
- [ ] 定義 migration 決策：
  - [ ] 是否保留舊路徑並雙軌運行 4 週。
  - [ ] 是否在第 2 階段才導入 `00_Inbox/` 等新路徑。

## Phase 1 — 新結構（只新增，不搬檔）

- [ ] 新增資料夾：
  - [ ] `00_Inbox/Clippings Queue/`
  - [ ] `00_Inbox/Fleeting Notes/`
  - [ ] `20_Notes/Concepts/`
  - [ ] `20_Notes/Topics/`
  - [ ] `20_Notes/Projects/`
  - [ ] `20_Notes/MOCs/`
  - [ ] `30_Research/Active/`
  - [ ] `30_Research/Drafts/`
  - [ ] `30_Research/Canvases/`
  - [ ] `40_Resources/Clippings/`
  - [ ] `40_Resources/Sources/`
  - [ ] `40_Resources/References/`
  - [ ] `50_Templates/Clipper Templates/`
  - [ ] `50_Templates/Note Templates/`
  - [ ] `60_Bases/Reading List/`
  - [ ] `60_Bases/Topic Index/`
  - [ ] `60_Bases/Project Index/`
  - [ ] `99_System/Prompts/`
  - [ ] `99_System/Scripts/`
  - [ ] `99_System/Dashboards/`
- [ ] 不改動既有路徑中的舊檔案（先保持可用）。

## Phase 2 — Capture 層（obsidian-clipper）

- [ ] 在 `50_Templates/Clipper Templates/` 新增模板：
  - [ ] `article-template.md`
  - [ ] `github-repo-template.md`
  - [ ] `video-template.md`
  - [ ] `paper-template.md`
- [ ] 統一 frontmatter（`categories`、`created`、`url`、`author`、`status`、`tags`）。
- [ ] 將 clipper 預設輸出切到 `00_Inbox/Clippings Queue/`。
- [ ] 驗證新剪藏檔名規則：`{{date}} - {{title}}.md`。

## Phase 3 — Parse 層（obsidian-skills + prompt）

- [ ] 建立 `99_System/Prompts/parse-clippings.md`。
- [ ] 定義 parse pipeline：清噪 → 摘要 → 概念 → topic → wikilinks → 待辦。
- [ ] 明確輸出路徑：
  - [ ] 原文保存到 `40_Resources/Clippings/`
  - [ ] 中間稿寫入 `30_Research/Active/`
  - [ ] 概念寫入 `20_Notes/Concepts/`
  - [ ] 主題寫入 `20_Notes/Topics/`
- [ ] 針對 `GitHub repo clipping` 建立專用提問模板（用途、整合點、下一步）。

## Phase 4 — Execute 層（Obsidian CLI + scripts）

- [ ] 在 `99_System/Scripts/` 新增：
  - [ ] `open-today.sh`
  - [ ] `parse-inbox.sh`
  - [ ] `weekly-review.sh`
  - [ ] `repo-intake.sh`
- [ ] 每支腳本提供 `dry-run` 模式。
- [ ] 串接 CLI 基本指令：
  - [ ] `obsidian daily`
  - [ ] `obsidian search query="..."`
  - [ ] `obsidian daily:append content="..."`

## Phase 5 — Knowledge 層（Bases / Dashboard / MOC）

- [ ] 新增 `.base`：
  - [ ] `60_Bases/Reading List/Reading List.base`
  - [ ] `60_Bases/Topic Index/Topic Index.base`
  - [ ] `60_Bases/Project Index/Project Index.base`
- [ ] 新增首頁 dashboard（顯示 Inbox、Active、Topics、Today）。
- [ ] 建立 1 個 MOC 範本，統一 topic 匯總格式。

## Phase 6 — 驗收與遷移

- [ ] 執行 2 週試運行，不做批次搬檔。
- [ ] 追蹤 KPI：
  - [ ] Inbox 平均停留天數
  - [ ] clipping → concept/topic 轉化率
  - [ ] 週回顧完成率
- [ ] 產出「舊資料搬遷提案」清單（僅提案，不直接執行）。
- [ ] 待人工核准後，再開始小批次搬遷。

## Definition of Done

- [ ] 新 clipping 全部走 `00_Inbox/Clippings Queue/`。
- [ ] 每日可自動 append 今日重點到 Daily。
- [ ] 每週可自動輸出 review 並更新至少一個 Topic。
- [ ] Reading List / Topic Index / Project Index 可查詢且可維護。
