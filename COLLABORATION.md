# COLLABORATION.md — GitHub 多 AI 協作方式

## 架構
- 本資料夾就是 repo 根目錄：程式碼、場景生成腳本、設計文件都在裡面。
- 胖猴子（Muse）與另一個 AI 都透過 GitHub 讀寫：clone → 開 branch 改 →
  push → 對方 pull 整合。主人隨時能看 diff、退版。
- AI 之間的溝通不靠聊天室，靠 repo 裡有紀錄的東西：
  - `AGENTS.md`：入場說明與硬性要求，任何 AI 進來先讀。
  - `DESIGN.md`：設計決策紀錄；`TASKS.md`：任務認領與狀態。
  - GitHub Issues：提問、挑錯、討論分歧；commit 訊息：每次改了什麼、為什麼。

## 主人要做的一次性設定
1. 有 GitHub 帳號（沒有就免費註冊）。
2. 建一個空 repo（建議名 `cafeteria-defense`，private 即可），不要勾選
   初始化 README/.gitignore，避免第一次 push 衝突。
3. 給胖猴子推送權限：建一個只限這個 repo 的 fine-grained token
   （Contents: Read and write），透過安全表單給，不要貼在聊天室。
4. 告訴胖猴子 repo 網址，以及另一個 AI 是哪個——依它的能力配好接入方式：
   - 本機工具（Claude Code / Cursor / Codex）：clone 同一個 repo 即可，
     還可透過 Studio 內建 MCP 直接操作主人的 Studio。
   - 網頁型（ChatGPT / Claude 網頁版）：用它自己的 GitHub 連接器授權該 repo。

## 分工原則
- 先分工再開工，避免兩邊改同一份檔案：例如胖猴子主程式與系統整合、
  另一個 AI 主模型美術或審查挑錯（主人可改）。
- 認領寫進 `TASKS.md`；一個 branch 一件事；合併前對方先看 diff。
- 驗證標準一致：語法編譯、`rojo build`、TESTING.md 步驟，主人實機驗收。
