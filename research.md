> **Internal research notes (2026-12-16).** Synthesis of the market and craft research behind Cafeteria Defense: key conclusions on successful Roblox tower-defense games, the visual/UI/audio craft recipe (self-made Part models, ViewportFrame icons, built-in sounds, no external assets), and the design decisions that follow from them. Detailed sources are in `research-td-games.md` and `research-craft.md`. The body below is kept in its original language; the locked decisions are summarized in English in `DESIGN.md`.

# 食堂塔防 Cafeteria Defense — 研究彙整與設計決策

日期：2026-12-16。詳細來源見 `research-td-games.md`（成功案例）與 `research-craft.md`（工藝/資源），均含 URL 與日期標記。

## 關鍵研究結論

### 市場（2026-12-16 快照，第三方追蹤器取樣 Roblox 公開 API）
- Anime Adventures 約 74,991 CCU 為塔防第一（動漫抽卡）；Toilet Tower Defense 約 54,861–59,834 CCU（迷因題材＋交易元遊戲，10 月曾跌到約 4k，靠更新復活）；Tower Defense Simulator 約 8,457–9,925 CCU、5.1B 造訪、94% 好評，是公平非抽卡的參考範本（5 塔配置、確定性金幣解鎖、模式階梯、約 14 分鐘一局）。
- All Star Tower Defense 有約 8B 造訪卻只剩約 958–1,441 CCU：單位再多、 grind 再長，中期節奏爛掉就留不住人。
- Garden Tower Defense（2025-05，約 854M 造訪、98.2% 好評、每週六更新、原創植物題材）證明原創題材＋穩定更新節奏可行，是我們最接近的對照組。
- 留存引擎：看得懂的循環、每約 10 秒一個決策、每波提一個問題（快/甲/隱形/Boss）、收集與進化、模式階梯、合作分工（經濟/DPS/輔助）。變現被接受的是皮膚/便利/加速，被怨恨的是最強策略只能用買的。
- 失敗主因：單一無腦塔、純血量膨脹的波次、第 15–22 波難度懸崖、空循環上疊進度、抄抽卡/交易卻沒人力運營、手機後期卡頓、粗糙視覺（縮圖就是行銷）。

### 工藝
- 純 Part 自建 + ViewportFrame 圖標 + 內建音效。網路流傳的 Creator Store asset ID 無法即時驗證、他人音效多為私有會靜默失敗，一律不用；Toolbox 模型有後門風險，永不插入未知腳本。
- 場景豐富度配方：剪影優先 → 每個平面加邊飾（踢腳、牆裙、框、簷口）→ 小色盤（大面積低飽和、塔/敵人/路徑才飽和、Neon 只用細條）→ 地板棋盤格與色階變化 → 邊緣堆道具講故事、中央保持可讀 → 重複母題 + 一個地標（巨型蘋果叉子雕像）。
- 燈光：Future、ClockTime 15.2、Brightness 2.6、暖色 Ambient、Atmosphere、ColorCorrection、Bloom（低強度）、陰影燈 ≤4–6 盞。
- UI：深色面板 (28,26,34)、奶油色文字、蘋果紅/金/青綠點綴；UICorner 16/12、UIStroke 2–3px 全域一致、UIGradient、底部實色唇邊做厚度；圖標用實際塔模型的 ViewportFrame（零 emoji）；底部中央熱鍵欄（手機拇指）、右側滑入升級面板；動畫 0.15–0.35s（hover 放大、按下縮小、面板 Back-Out 彈入、拒絕抖動、金幣跳動）。
- VFX：粒子 Emit 爆發優於持續噴射（手機上限約 100 粒子/秒/發射器）；旋轉蘋果投射物 + Trail；命中分層（閃光+火花+汁液+光環）；傷害數字池化；死亡紙片爆發 + 金幣飛向 HUD；音效音高隨機 ±6–10%。
- 已驗證內建音效（rbxasset://sounds/）：uuhhh.mp3、action_jump_land.mp3、impact_water.mp3、swordslash.wav、clickfast.wav、Rocket shot.wav、collide.wav 等，發布前在 Studio 冒煙測試一次。

## 設計決策（對應研究）
1. **定位**：TDS 式經典配置塔防 + 迷因可讀性與 juice；不跟抽卡巨頭拼收集量。
2. **6 座塔、確定性解鎖、每型上限防無腦 spam**：蘋果叉子發射器（便宜早期 DPS）、湯勺濺射（群體 AoE）、筷子狙擊（高台限定、打隱形/飛行、Boss DPS）、牛奶盒冷凍（減速快敵）、餐盤堆疊機（經濟塔，約 6 波回本、上限 8）、午餐鈴（輔助光環、上限 2）。每塔 3 級升級，模型與投射物有可見變化。
3. **敵人每種教一個反制**：風紀股長（基礎）、遲到狂奔者（快）、排隊人潮（群體）、餐盤盾老師（裝甲減傷）、臥底校長（隱形）、沒收無人機（飛行）、副校長小 Boss（暈塔，第 5/10 波）、校長本尊 Boss（第 15/20 波，75/50/25% 階段、對話泡泡、大血條）。
4. **模式**：快速 15 波約 8 分鐘（預設/首局）、一般 20 波；跳波與 2 倍速第一局就給；輸了也有部分獎勵。
5. **合作 1–4 人**：敵血 ×1/1.6/2.2/2.8、放置上限遞減、現金分開（防搶）、共享 20 點基地血；伺服器權威驗證現金/放置/傷害。
6. **地圖**：一張打磨過的 S 彎食堂（入口 → 供餐櫃檯瓶頸 → 餐桌迷宮 → 餐盤回收瓶頸 → 校長室/叉子金庫）；櫃檯面 = 高台格（狙擊塔限定）；路徑箭頭、綠/紅放置預覽 + 射程圈。
7. **首分鐘**：出生面對路徑與 PLAY、箭頭指高亮格、現金剛好買第一座塔（約 0:10）、第一次叉子命中 + 金幣彈出（約 0:25）、升級提示（約 0:45）、小 Boss 約 3:00、局末解鎖 + 可見下一目標。
8. **變現（信任優先，v0.1 不實作）**：所有塔/模式免費；未來賣皮膚、2 倍蘋果、VIP 外觀。不做付費抽卡/保底。
9. **平衡**：波次總血對照可負擔 DPS 試算；每波約 +12–18% 血量、靠組成變化施壓；敵人用錨點路徑移動（不用 Humanoid）保手機效能。

## 我們的創新
- 叉子沒收主題貫穿全部系統：貨幣是「叉子」、基地是「叉子金庫」、經濟塔產叉子、Boss 校長喊「叉子限量！」。
- 塔全部是蘋果+餐具機關：蘋果身體、叉子腿/叉齒、湯勺、筷子、牛奶盒、餐盤、鈴鐺，剪影各異、升級加廚師帽/金叉子等配件。
- 高台 = 供餐櫃檯面，把食堂場景本身變成玩法格。
- 午餐鈴光環 + 餐盤經濟塔形成合作分工（DPS/經濟/輔助），單人也能全包。

## 長期耐玩與反 AI-slop（2026-12-16 用戶追加方向）
用戶明確：不趕趨勢窗口、不做迷因變現工具，要一款自己會長期玩的遊戲；盡量避免 AI slop 感。
- 塔防長壽的共同點（TDS 活 6 年、Garden TD 靠週更）：核心循環本身有決策密度（塔位/經濟/索敵/升級時機）、精通曲線（同一張圖越打越好）、模式階梯與每日修飾詞提供變化、確定性進度讓人信任、更新節奏可預期。
- AI slop 的典型特徵（刻意避開）：emoji 當圖標、Toolbox 拼貼模型、灰盒場景、通用漸層 UI、淺循環（點一點就贏）、數值膨脹代替設計、迷因梗塞滿但玩法空洞。
- 對應做法：全部模型自製多部件且有剪影/配件語言；UI 圖標用實際塔模型 ViewportFrame + 自繪叉子/愛心；場景有地標、邊飾、故事道具；機制有經濟利息、完美波獎勵、索敵模式、Boss 階段、暈塔/隱形/飛行/裝甲反制鏈；平衡以「可負擔 DPS vs 波次血量」試算而非亂填。
- 後續深化方向（v0.2+）：第二張地圖（體育館/圖書館）、每日修飾詞、無盡模式排行榜、塔皮膚（自製配件）、成就與圖鑑、合作角色分工強化。
