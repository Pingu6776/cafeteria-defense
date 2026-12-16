> **Internal research notes (2026-12-16).** Market research on successful Roblox tower-defense games (Anime Adventures, Toilet Tower Defense, Tower Defense Simulator, Garden Tower Defense, and others): dated CCU/visit snapshots with sources, what drives retention, why similar games fail, and what Cafeteria Defense should copy or avoid. The body below is mostly in English with some original-language notes; locked decisions are summarized in `DESIGN.md`.

# Roblox Tower Defense Research — for 食堂塔防 Cafeteria Defense

**Researched:** 2026-12-16 (Asia/Taipei)  
**Theme constraint:** apple-fork / cafeteria / principal-confiscating-forks meme. Towers are apple-fork contraptions; enemies are the principal (and staff) confiscating forks.  
**Build constraint assumed:** first game, solo dev + AI-written Luau, Part-built models, 5+ towers, 15+ waves, solo/co-op.  
**Quality bar:** user rejected crude prototypes — polish, readability and juice are not optional extras; they are the product.

> **How to read player counts:** Roblox CCU (concurrent players) swings hard by hour, weekend and update day. Every number below is a dated snapshot from a named tracker sampling Roblox's public API, **not** a daily average unless stated. Revenue figures from trackers are **modelled estimates, not Roblox data** — labelled as such. Guide-site balance numbers change every patch; treat them as shape, not gospel.

---

## 1. The market right now (snapshots, 2026-12-16 unless noted)

| Game | Launched | Visits (lifetime) | CCU snapshot | Recent peak | Rating | Read |
|---|---|---|---|---|---|---|
| **Anime Adventures** (Gomu) | 2021-12-21 | ~2.8B | **74,991** on 2026-12-16 09:07 UTC [1]; 76,175 at 05:00 UTC same day [2] | 141,555 observed (RoVitals, tracking since 2026-08-13) [3] | ~92% | Current #1 TD by CCU. Anime gacha, still growing on Update 21/21.5. |
| **Toilet Tower Defense** (Telanthric) | 2023-06-17 | ~6.4B | **54,861–59,834** on 2026-12-16 [4][5] | **191k–195k on 2026-12-06** (admin-abuse / EP82 spike) [4][5] | ~87% | Meme IP + trading economy. Volatile: ~4k avg in Oct 2026 → ~50k avg last 30d after updates [6]. Proof updates/events resurrect a game — and that baseline without them decays. |
| **Anime Crusaders X** (32x) — 2025-26 hit | universe 2025-05-07; relaunched 2026-11-16 | ~205M | ~43–44k on 2026-12-16 lists [7]; **122,557 on 2026-12-01** [8]; 129,223 snapshot 2026-11-30 [9] | ~129k (relaunch) | ~98% | Biggest 2025-born TD story: relaunch with reset meta/economy tripled CCU in days [9]. Fresh-start fairness is a feature. |
| **Tower Defense Simulator / TDS** (Paradoxum) | 2019-06-05 | ~5.1B | **8,457–9,925** on 2026-12-16 [10][11] | 56,230 30-day peak (2026-11-27); all-time 159,824 on 2025-10-04 [12] | ~94% | The classic, non-gacha reference. Smaller CCU than gacha giants, highest design respect. Avg session ~14 min [12]. |
| **Garden Tower Defense** (Garden Defenders) — 2025 hit | 2025-05-14 | ~854M | ~4,264–4,704 mid-Dec 2026 [7][13] | 26,978 30-day peak; 24,157 7-day peak on 2026-12-07 [12] | **98.2%** | Original (non-anime, non-meme-IP) theme can win: 350+ plant units, weekly Saturday updates, Morph Mode [13]. Closest analogue to Cafeteria Defense's original-theme bet. |
| **All Star Tower Defense [OG]** (Top Down Games) | 2020-05-07 | ~8.0B | **~958–1,441** on 2026-12-15/16 [14][15] | 13,893–14,924 observed since Oct 2026 [14][15] | ~92% | Cautionary tale: most visits in genre, now ~1k CCU. ASTD X successor also near-dead (~20–24 CCU in Nov/Dec snapshots [16]). Content volume ≠ retention when grind/pacing rots. |
| **Anime Pixel Defense** — late-2026 newcomer | Nov 2026 | 3.8M | ~10.7k at last check [17] | — | 99% | New TDs can still break in fast with a clear visual hook (pixel) + update tags in title. |
| Tower Defense X, Reverse TD, Toilet Masters TD, Build a Tower Defense | 2022 / 2026 / 2026 / 2026 | various | ~5.6k / ~5.0k / ~2.8k / ~3.0k mid-Dec [18][17] | TDX 15,060 30-day peak [12] | 90–97% | Long tail is crowded: ~270k CCU across 601 tracked TD games, 2.4% of Roblox [19]. Discovery is the boss fight. |

Sources: [1] https://pretrend.app/theme/tower-defense/ (2026-12-16) · [2] https://bloxbunny.com/games/3183403065/update-anime-adventures (2026-12-16) · [3] https://rovitals.com/compare/8304191830-vs-108533757090220 · [4] https://bloxism.com/toilet-tower-defense/analytics (2026-12-16) · [5] https://livecounts.nl/roblox-game-player-count/?id=13775256536 (2026-12-16) · [6] https://bloxodes.com/stats/games/toilet-tower-defense-4778845442 · [7] https://bloxg.com/games/tower-defense · [8] https://milostudiosx.com/roblox-tower-defense-games/ (2026-12-01) · [9] https://animecrusadersx.fyi/faq (2026-11-30) · [10] https://www.towerdefensesimulator.com/ (fetched 2026-12-16) · [11] https://bloxism.com/tower-defense-simulator/analytics (2026-12-16) · [12] https://adellion.com/roblox-tower-defense (Rolimons capture 2026-12-07) · [13] https://bloxed.gg/games/garden-tower-defense · [14] https://bloxg.com/games/all-star-tower-defense (2026-12-15) · [15] https://rovitals.com/compare/4996049426-vs-71629130314861 · [16] https://gamingroute.com/all-star-tower-defense-codes/ (2026-11-10) · [17] https://bloxg.com/games/tower-defense/new · [18] https://www.bloxmarket.shop/genres/strategy (2026-12-15) · [19] https://statroblox.com/genres/strategy/tower-defense

**Takeaway:** the genre splits into (a) **gacha-collector TD** (Anime Adventures / Crusaders X / ASTD / Garden / Toilet) — biggest CCU, monetizes collection; and (b) **classic loadout TD** (TDS / TDX / Tower Blitz / Tower Heroes) — smaller, fairer, teaches better. Cafeteria Defense with 5-6 hand-built towers cannot out-collect (a). It must win as (b) with (a)'s juice, humour and update theatre — i.e. TDS's legible strategy + Toilet/Garden's meme readability.

---

## 2. What makes them retain and monetize

### Retention engines (in order of strength observed)
1. **A legible core loop with a decision every ~10 seconds** — place vs upgrade vs save vs sell; each wave asks a question (fast? armoured? hidden? boss?) [20]. Progression bolted onto a boring loop does not retain; strip rewards away and the loop itself must still be fun for 10 minutes [21].
2. **Collection + rarity chase** (gacha games): summon → team-build → clear harder stage → earn summon currency → summon again [22]. Traits/evolutions add a second/third optimisation axis on a unit you already like [23][24].
3. **Trading / market meta-game** (Toilet): units are tradeable, values quoted in Gems, Trading Plaza + Marketplace + auctions; the economy *is* a second game [25][26]. Powerful, but needs anti-scam, value lists, duping defence — **out of scope for a first solo game.**
4. **Mode ladder + named pressures**: TDS Easy→Casual→Intermediate→Molten→Fallen→Hardcore, each adding a specific enemy pressure, level-gated [27]; Garden Classic/Survival/Endless/PvP with Easy→Insane per map [28]; Anime Adventures Story acts → Legend Stages → Raids → Infinite leaderboard [24].
5. **LiveOps cadence players can set a watch by**: Garden weekly Saturday updates [13]; Anime Vanguards/Crusaders constant banners/events [29]; Toilet episode updates (EP82) + admin-abuse events spiking to ~195k [4]. Title tags (`[🔥EP 82]`, `[⏰UPDATE📖]`) are free billboards in search/home.
6. **Co-op roles, not parallel solo**: economy / DPS / support / crowd-control split makes friends necessary and conversation natural [29][20].
7. **Daily/weekly quests, codes, battle/event passes, AFK rewards** — return hooks (Toilet daily quests 5 Gems, weekly more [30]; ASTD Star Pass tiers granting 7-stars [31]). Works only if the loop underneath is good [21].

### Monetization patterns (and the line)
- **Currencies:** in-match cash (Yen/Coins/$ — resets each match) vs permanent summon/unlock currency (Gems/Seeds/Coins) vs premium (Robux/Gems). Anime Adventures: 50 Gems/summon, 40 with VIP pass [22]. Toilet: 100 Coins/summon, 900/10, Mythic Crate 1,200 [25]. Garden: Classic summon 100 Seeds, Enchanted 200 [13].
- **Sold:** VIP/2x currency & luck boosts, extra loadout/placement slots, exclusive units/crates, event/battle passes, skins, private-server perks, skip-stage/world-skip.
- **Accepted vs resented:** paying for towers/convenience/looks is accepted; the line is crossed when the *only* winning strategy is purchasable, especially in co-op where one wallet changes everyone's match [20]. TDS is praised as best-in-class F2P fairness (deterministic coin unlocks, no gacha) [29]; gacha games are explicitly luck-gated [29].
- **Modelled revenue (estimates only):** trackers model Toilet at ~$1.1M/mo in Dec 2026 spike conditions [32] and ASTD at ~$47–69k/mo in late 2026 [33] — **modelled, not Roblox-reported; do not plan a budget on these.** Lesson is directional: collection + trading + passes monetize far harder than pure TD, at far higher build/liveops cost.
- **Compliance:** if random summons are bought with Robux/paid currency, odds must be shown before purchase [20]. Cafeteria Defense should avoid paid gacha entirely at launch (see §9).

[20] https://www.rocode.app/guides/how-to-make-a-tower-defense-game · [21] https://rowatcher.com/news/the-core-loop-mistake-killing-most-roblox-games · [22] https://getrobloxcodes.com/anime-adventures-guide (2026-12-16) · [23] https://roblox.mgame.gg/guides/anime-adventures-beginner-guide (checked 2026-12-07) · [24] https://bloxdex.gg/games/anime-adventures · [25] https://www.mmodude.com/leveling-guides/toilet-tower-defense-leveling-guide/ · [26] https://bloxodes.com/wiki/toilet-tower-defense/crates · [27] https://roblox.mgame.gg/guides/tower-defense-simulator-beginner-guide (checked 2026-11-08) · [28] https://techwiser.com/garden-tower-defense-modes/ · [29] https://dungeonpath.com/posts/pillar/roblox-tower-defense-games-compared/ (Oct 2026 state) · [30] https://roblox.mgame.gg/guides/toilet-tower-defense-beginner-guide (checked 2026-12-08) · [31] https://allstartowerdefense.org/units/ (2026-12-14) · [32] https://baseplate.tools/en/games/4778845442 · [33] https://pulse.shipfox.me/studios/group/5292947

---

## 3. Tower / unit design

**Roles every successful roster covers** [20][34]: early cheap DPS · splash/AoE vs swarms · single-target vs boss/armour · slow/freeze vs fast · detection (hidden/flying/lead) · economy (Farm) · support/buff (Commander/DJ). Design towers and the enemy that *requires* each role together, or the role is decoration.

- **TDS (loadout model):** bring 5 towers (5th slot at level 15); start Scout ($125) + Sniper ($450, cliff-only, hidden/flying/lead); save Coins for Farm (2,000; up to 10 placed; max Farm pays for itself in ~6 waves), Commander (4,000, fire-rate buff), Minigunner (8,000) [27]. Placement cap scales with party: **40 solo / 30 duo / 25 trio / 20 quad** [35]. Ground vs cliff placement; 3–6 upgrades per tower, two paths (main/bottom, E/T keys); 7 targeting modes (First default, Strongest for bosses) [36]. Deterministic unlocks by Coins/Gems + level gates — no gacha.
- **Anime Adventures / ASTD (gacha model):** equip 6 units; Ground vs Hill placement [22]. Rarities Rare→Epic→Legendary→Mythic→Secret. AA Special banner: 81.9% Rare / 16% Epic / 2% Legendary / 0.5% Mythic, Secret ~1/400,000, Mythic pity at 400 summons **but pity resets hourly with banner refresh** [22][23] — a retention/FOMO device players resent; do not copy. ASTD: 3★–6★ (+7★ evolutions), 5★ ~2%, 6★ ~1%, secret ~1/2,000, hourly rotating banners X/Y/Z, pity 80 (5★) / 140 (6★) [37][38]. Evolution needs secondary units + materials; final in-match upgrade often unlocks a new attack [38]. Traits rerolled with scarce currency (AA Unique trait 0.1%/reroll [23]).
- **Toilet (crate model):** loadout 5–6; Basic Crate odds Basic 49.89% / Uncommon 30% / Rare 15% / Epic 4% / Legendary 1% / Mythic 0.1% / Godly 0.01% / Ultimate 0.0001%; Mythic Crate removes commons [26]. Shiny variants, booster units, farm units. Rarity inflation to Celestial/Ultimate is the treadmill.
- **Garden:** 350+ units is a liveops factory, not a design target for us. Its transferable ideas: original theme, Morph Mode (become your unit — a *verb*, not a stat) [13], economy-first opening (Sunflowers before DPS) [28].

**Upgrade design lesson:** upgrading a few towers beats spamming weak ones in every guide [27][22][30] — so upgrades must be *visible* (model grows a part, new projectile, sound change), not +10% invisible DPS. Cap placements per tower type (e.g. Farm ≤8, support ≤2) to prevent solved spam [20].

[34] https://dungeonpath.com/posts/tower-defense-simulator/loadout-guide/ (2026-05-10) · [35] https://www.towerdefensesimulator-wiki.wiki/guides/first-match/ · [36] https://www.towerdefensesimulator-wiki.wiki/guides/placement-and-targeting/ · [37] https://allstartd.fandom.com/wiki/Hero_Summon · [38] https://getrobloxcodes.com/all-star-tower-defense-guide (2026-12-16)

---

## 4. Wave / boss design

- Wave counts: TDS Tutorial 3, Easy 20, Casual 30, Molten 35, Fallen 40, Hardcore 45 [27]; Garden Easy 20 → Insane 40 [28]; Toilet hardest modes 60 waves [39]. Session target ~11–14 min average [12][13] — **a 20-wave, 10–12 minute match is the sweet spot; 15 waves is a good Quick mode.**
- **Teach, then test:** introduce one enemy type, let players master the counter, then combine. Difficulty cliffs (easy 20 min → brick wall demanding untaught economy/synergy knowledge) are the genre's #1 churn point [29].
- **Alternate the question:** basic → fast → swarm → armoured → hidden/flying → mini-boss → breather/economy wave → boss [20]. Waves that only scale HP make every match identical [20].
- **Bosses:** big HP bar on screen, name + entrance sting, phases/abilities (TDS Fallen King wave 40 [34]; Warden stuns towers, Necromancer spawns adds [36]). Boss = exam on targeting mode + slow + single-target DPS.
- **Skip-wave button** paying reward early for confident players (risk/reward, speeds farming) [36]; **speed toggle** (1x/2x) is expected QoL.
- **Endless/Infinite** after campaign: scaling waves + leaderboard, best EXP farm (Toilet [25], AA [24]) — cheap to build, high retention per dev-hour.

[39] https://www.lolga.com/news/toilet-tower-defense-episode-80-update-guide-astro-mode-all-11-new-units-and-best-units-ranked

---

## 5. Progression

Three tracks, kept separate and legible: **account level** (gates modes/features), **roster** (unlock/summon), **in-match economy** (place/upgrade). TDS tower XP vs account XP confusion is a known stall point [40] — label everything plainly.

- Deterministic (TDS): Coins from wins → buy exact tower → level it. Fair, learnable, slower monetization.
- Gacha (AA/ASTD/Toilet/Garden): currency → random unit → evolve/trait/limit-break (AA level cap 100→110, +5% team damage per limit-broken unit [41]). Faster monetization, luck gap, pity/FOMO resentment.
- **For Cafeteria Defense:** deterministic unlocks + cosmetic rarity only. Rarity colours (Common/Rare/Epic/Legendary skins for the *same* tower) give collection feel without balance debt. First unlock within one match; a visible "next tower in 2 wins" goal at all times.

[40] https://dungeonpath.com/posts/tower-defense-simulator/progression-timeline-guide/ · [41] https://tierlistanimeadventures.com/guides/anime-adventures-evolution/

---

## 6. Co-op

- Lobby with pads/elevators per map+difficulty → teleport group to match server; or single-place with party pads (Toilet: step on platform [30]). For a first game, **one place, party pads, no teleport complexity** until CCU demands it.
- Party size 1–4. Scale enemy HP/count and placement caps by party size (TDS 40/30/25/20 [35]); split cash per player (no griefing by spending shared pool), shared base HP, shared win reward + personal performance bonus [20][42].
- Rewards even on loss (partial coins/XP by waves cleared) so new players progress [42]; vote difficulty, tie → easiest; Ready button cuts timer [35].
- Anti-carry/anti-AFK: damage/kill contribution shown at end; AFK kick in match; a carried newbie should still have a job (place economy/slow).

[42] https://bloxiq.app/blog/how-to-make-a-tower-defense-game-on-roblox

---

## 7. Map design

- One great map > five grey ones: long path with bends (corners = kill zones covering two path stretches), 2–3 obvious choke points, clear placement tiles vs path vs cliff/high ground (tables/counters in cafeteria = hill) [20][42].
- Path arrows at match start; enemies stay on path; placement ghost green/white = legal, red = illegal, range ring shown [35][36].
- Second path merging mid-map (Normal+) forces split defence; shortcut lane for fast enemies in Hard.
- Theme readability: cafeteria floor tiles, serving counter, tray return, principal's office door as base. Silhouette + colour per enemy type readable at phone size, from top-down-ish camera.
- Performance: late waves = hundreds of enemies; avoid full Humanoids/physics per enemy — server moves anchored models along waypoints by distance-along-path, client renders effects; test worst-case wave on a phone early [42][20].

---

## 8. UI/UX patterns

- **Hotbar bottom-centre** (thumb zone): tower cards with cost, hotkeys 1–6 on PC, greyed + red cost when unaffordable; tap card → ghost + range ring → tap to place, tap elsewhere/Q to cancel; mobile double-tap confirm pattern exists in TDS [36] — simpler: tap-to-place with big confirm/cancel buttons.
- **Selected-tower panel:** portrait, level pips, DPS/range stats, Upgrade button (cost + what changes, icons for new detection), Sell (70% refund), Targeting cycle (First/Strongest/Last/Closest — 4 is enough).
- **Top bar:** wave x/20, base HP hearts, cash, speed toggle, skip-wave, pause/menu. Boss HP bar top-centre with name.
- **Feedback/juice:** hit flash, damage numbers (toggleable), coin pop on kill, placement thunk + scale-pop, upgrade burst, leak screen-edge red pulse + alarm, win confetti + reward tally counting up. Zero feedback = FTUE killer [43].
- **Progressive disclosure:** first match shows only hotbar + cash + wave; shop/quests/passes icons appear after first win [43].
- Colourblind-safe rarity/role icons (shape + colour), text ≥ readable on phone, no dashboard-of-buttons lobby.

[43] https://github.com/mattqdev/mattqdev.github.io/blob/HEAD/content/blog/how-to-make-good-roblox-games-with-ux.md (2026-03-17)

---

## 9. Difficulty balancing

- Spreadsheet first: per wave, total enemy HP vs affordable team DPS at that point; cash income (kills + wave bonus + economy) vs upgrade costs [42]. Tune so wave 3 is a near-loss in greybox, first win is close [20].
- Enemy HP scaling ~+12–18%/wave in a 20-wave match with composition changes doing the real work; boss HP ≈ 25–35% of that wave's total HP.
- Economy tower ROI: pays for itself in ~5–7 waves [27]; placing it must hurt *now* (leak risk) to pay later.
- Solo must be winnable with starter towers on Easy; co-op scaling adds HP, not just count (count = lag + splash value inflation).
- Playtest metric: if a tester wins without changing strategy, a tower is too strong; if everyone leaks the same wave, teach earlier or soften that wave — smaller damage gap, not more starting cash [42][20].

## 10. Update cadence (solo-realistic)

Big games: weekly (Garden Sat) to constant banners/events. Solo dev cannot match volume — match *predictability*: **one named update every 2 weeks** (new enemy *or* tower skin *or* map variant *or* mode modifier), title tag updated (`[🍎 UPD 2]`), codes at like/favourite milestones, patch notes in description + Discord/DevForum post. Seasonal event (Halloween/Christmas cafeteria) quarterly. Hotfix balance within 48h of launch — Crusaders X launch-week hotfixes + thank-you codes built goodwill [9]. Never promise dates you cannot hit; a slipped weekly cadence reads as dead game.

## 11. First-minute experience (FTUE)

First 30–90 seconds decide stay/leave; goal is one complete loop — intention → action → result → feedback → next choice — not a tutorial slideshow [44][43]. One visually dominant first action, contextual prompt that disappears after success, first reward inside a minute, fun within ~5 minutes [44][45].

**Cafeteria script (target):** 0:00 spawn *in* the cafeteria looking at path + principal door, big PLAY pad / auto-queue solo Quick if first time (no lobby wandering) → 0:10 "Place the Apple-Fork Launcher!" arrow + highlighted tile, starting cash exactly affords it → 0:25 first principal walks, fork *thunks*, coins pop → 0:45 wave 1 cleared, "+50 🍎" tally, prompt "Upgrade it!" → 1:00 wave 2 fast enemy teaches slow tower (pre-unlocked loaner) → by 3:00 first mini-boss (Vice Principal) → match ends ~8 min (Quick 15 waves) with first tower unlock + "Next: Soup Splash in 1 win". Skippable, resumable, no text walls [45].

[44] https://marpla-analytics.com/en/resources/roblox-first-session-retention · [45] https://roblox.alovelylight.com/articles/roblox-game-onboarding-mistakes/

## 12. Why new TD games fail

1. One dominant tower / spam wins → solved game → leave [20].
2. HP-only wave scaling; short path where placement doesn't matter [20].
3. Difficulty cliff: untaught mechanic demanded at wave 15–22; newbie does 4% team damage and quits [29].
4. Progression over empty loop (XP bar ≠ fun) [21]; grind stretch where nothing interesting happens (ASTD mid-game [29]).
5. Copying gacha/trading surface without economy, anti-exploit, liveops staff — server must validate cash/placement/damage; client only asks [20][42].
6. Lobby friction, empty servers, no solo mode, long waits; confusing FTUE/dashboard UI; no feedback/juice [43][44].
7. Mobile performance collapse in late waves; placement exploits [42][20].
8. No update rhythm / dead title tag; thumbnail/icon doesn't read at small size; borrowed IP (anime/Skibidi clones) with no original hook [42].
9. Monetization wall: best strategy pay-only, pity resets, FOMO passes before trust exists [20][22].
10. Crude visuals: grey Parts, no silhouette/colour language, no animation/sound — on Roblox the thumbnail and first screenshot *are* the marketing. (Directly relevant: prior prototypes were rejected on quality.)

---

## 13. Concrete design for 食堂塔防 Cafeteria Defense

### Towers (6 at launch; 5-slot loadout, all deterministic unlocks)
| # | Tower | Role / counter | Place cost* | Upgrades (3 levels, visible change) | Placement |
|---|---|---|---|---|---|
| 1 | **Apple-Fork Launcher** 苹果叉发射器 | Cheap early single-target; starter | 100 | L2 faster fork · L3 double-fork (2 targets) | Ground/table, cap 12 |
| 2 | **Soup Splash Ladle** 汤勺溅射 | Splash vs swarm | 250 | bigger splash · burning soup DoT | Ground, cap 8 |
| 3 | **Chopstick Sniper** 筷子狙击 | Long-range, hidden+flying detection, boss DPS | 400 | pierce · crit vs boss | Counter-top (hill) only, cap 6 |
| 4 | **Milk-Carton Freezer** 牛奶盒冰冻 | Slow/freeze vs fast runners | 200 | stronger slow · brief full freeze | Ground, cap 6 |
| 5 | **Tray Stacker** 餐盘叠叠乐 | Economy: +cash/wave, no attack | 300 | +income, pays back ~6 waves | Ground, cap 8 |
| 6 | **Lunch Bell** 午餐铃 | Support: +fire-rate/range aura | 350 | wider aura · active ring (stun 1s, 30s CD) | Ground, cap 2 |

\*In-match cash; starting cash 250 solo (afford Launcher + save, or Freezer+Launcher by wave 2). Unlocks: 1–2 starter, 3–6 by wins/coins (e.g. 300/500/800/1,200 permanent 🍎 Apples) — first unlock after match 1, all within ~6 matches. Skins (Golden Fork etc.) = cosmetic rarity chase + passes, never stats.

### Enemies (principal confiscating forks — each teaches a counter)
Hall Monitor (basic) · Detention Runner (fast → Freezer) · Lunch-Line Swarm (many weak → Splash) · Tray-Shield Teacher (armoured, splash-resistant → Sniper) · Sneaky Student-Principal? → **Undercover Principal** (hidden → Sniper L2/Bell reveal) · Drone confiscator (flying → Sniper/Launcher L3) · **Vice Principal** mini-boss w5/w10 (stuns nearest tower 2s) · **THE PRINCIPAL** boss w15 Quick / w20 Normal: phases at 75/50/25% HP (summons monitors, speed burst, fork-confiscate aura disabling economy towers briefly), big HP bar, entrance sting + speech bubble ("NO FORKS IN MY CAFETERIA!").

### Modes & waves
- **Quick (15 waves, ~8 min)** default/first match · **Normal (20 waves, ~11 min)** · **Hard (20 waves, dual-lane + modifiers)** unlocked after Normal win · **Endless** (scaling + leaderboard) after first win. Daily modifier (e.g. "Double Detention: fast enemies, +50% Apples") — cheap LiveOps.
- Wave shape: 1 basic, 2 fast intro, 3 swarm, 4 armoured intro, **5 mini-boss**, 6 breather/economy, 7 hidden intro, 8 flying intro, 9 combo, **10 mini-boss+adds**, 11–14 mixed exams, **15/20 Principal**. Skip-wave + 2x speed from match 1.
- Solo/co-op 1–4: enemy HP ×1 / ×1.6 / ×2.2 / ×2.8, placement cap 30/24/20/16 per player, split cash, shared 20 base HP (leak damage = enemy tier, boss leak = instant −10), partial rewards on loss.

### Map (1 polished map at launch, variant in update 2)
S-bend path through cafeteria: entrance → serving counter choke → table maze → tray-return choke → Principal's Office door (base). Counter-tops = hill tiles. Bright palette (cream/red/apple-green), tile floor, readable path (darker runner carpet + arrows), Part-built but bevelled/trimmed, consistent 3-colour language per tower/enemy, idle bob + recoil tween + muzzle fork projectile + hit particles + sounds for every tower. **No grey prototype parts ship.**

### Monetization (trust-first)
Free: all towers/modes. Paid: Golden Fork skin pack, 2x Apples pass, VIP (chat tag + lobby aura + extra skin), private-server free, supporter crate = skins only with odds shown. No paid gacha, no pay-only tower, no pity traps. Codes at milestones.

### Build order (solo + AI Luau)
1. Greybox: waypoint path, server-authoritative enemies/towers/cash, 3 towers, 10 waves, solo — tune wave 3 near-loss.
2. Placement ghost/range, hotbar, selected panel, targeting, sell/upgrade, wave/boss UI, juice pass.
3. 6 towers, 15/20 waves, boss phases, co-op scaling, DataStore unlocks, FTUE script, phone test worst wave.
4. Polish pass (models, sounds, thumbnail/icon, title tag), soft launch to friends, balance hotfix, then public + biweekly update rhythm.

**Success metric for v1:** a new player places a tower in <15s, finishes Quick in ~8 min, unlocks a tower, and can say what the Principal boss does — and wants one more run with a friend.
