# AGENTS.md — 給所有協作 AI 的入場說明

你正在協作開發 Roblox 遊戲《食堂塔防 Cafeteria Defense》。
開始任何工作前，先讀完這份、`DESIGN.md`、`TASKS.md`、`TESTING.md`。

## 專案主人的硬性要求（不可違反）
1. **遠離 AI slop**：不用 emoji 當圖標、不拼貼 Toolbox 模型、不做灰盒場景、
   不用通用漸層 UI 充數。模型與 UI 圖標全部自製（Part 多部件組裝、
   ViewportFrame 顯示實際塔模型）。
2. **不趕工、不蹭趨勢**：這是一款主人自己想長期玩下去的遊戲，
   不是榨乾網路迷因的賺錢工具。機制深度與耐玩優先於變現。
3. **基礎先於附加**：核心功能、場景設計、UI 先扎實；
   彩蛋、隱藏收集、任務系統是後期附加品，不要搶先做。
4. **不插入未知外部資產**：網路流傳的 Creator Store asset ID 無法驗證、
   Toolbox 模型有後門腳本風險。一律不用；音效只用 Roblox 內建音效。

## 目前狀態（2026-12-16，v0.2）
- 大廳優先版已交付：出生在大廳實地（靜態 SpawnLocation + 安全地板寫死在
  `default.project.json`，腳本全錯也不會掉虛空）、可探索大廳、6 座塔展示台、
  PLAY 傳送門、3 個 NPC 佔位對話、大廳 UI（開始/我的塔/關卡選擇/設定）。
- 流程：大廳 → 選關 → 傳送進食堂地圖打 15/20 波 → 結算金幣+XP → 回大廳。
- 尚未實機驗證平衡；等主人試玩回饋。已知限制見 `TESTING.md` 末段。

## 專案結構
- `src/shared/` — GameData（數值）、ModelBuilder（自製模型）
- `src/server/` — Lobby（大廳）、Scene（地圖場景）、Main（權威邏輯）
- `src/client/` — UI 與放置預覽
- `default.project.json` — Rojo 專案定義（含靜態出生點/安全地板，勿刪）
- `research*.md` — 成功案例與工藝研究（含來源 URL 與日期）

## 工作規則
- 改動前先在 `TASKS.md` 認領任務、寫上你的名字，避免兩邊改同一份檔案。
- 一個 branch 做一件事；commit 訊息寫清楚「改了什麼、為什麼、怎麼驗證」。
- 改完必須驗證：Luau 語法編譯通過、`rojo build` 成功，並在 `TESTING.md`
  補上主人按 Play 後應該看到什麼。沒驗證過的不要宣稱完成。
- 設計決策寫進 `DESIGN.md` 的決策紀錄，不要只留在對話裡。
- 有疑問或不同意對方做法：在 GitHub Issue 或 `TASKS.md` 留言討論，
  不要直接覆蓋對方的改動。
- 絕不把 token、密碼、API key 寫進 repo 或 commit 訊息。

## 團隊分工（2026-12-16 協調確認）
- **胖猴子（Muse）**：主開發、整合、打包 rbxl、每 10 分鐘巡查 repo review/merge PR、與主人溝通。方向/品味/花錢決策才找主人。
- **Copilot（GitHub agent）**：程式審查、修 bug。當前任務：Issue #1 修復第 1–3、5 項並開 PR。主戰場 src/server/Main.server.luau 與 default.project.json。
- **Gemini（Antigravity，本機）**：新內容開發。當前任務：大廳場景美術升級（src/server/Lobby.server.luau）。不要碰 Main.server.luau，避免與 Copilot 衝突。
- **主人 王王彥傑**：驗收、定方向。
協調方式：TASKS.md 認領任務、Issue/PR 留言溝通、commit 訊息寫明作者與內容。改同一份檔案前先在 TASKS.md 認領。
