# TASKS.md — Task Board

To claim a task, change its status to "In progress (your name)"; when done, mark it "Awaiting review" and note how it was verified.
A task only counts as "Done" after the owner confirms it in playtest.

## Waiting on Owner Feedback (blocked)
- [ ] v0.2 lobby playtest: spawn, lobby scene, UI, level-select-to-map flow (see TESTING.md)
- [x] GitHub collaboration is live: Copilot + Gemini (Antigravity) have joined; Pang Houzi (Muse) patrols and integrates every 10 minutes (2026-12-16)

## In Progress
- [ ] Copilot: Issue #1 fixes for items 1–3 and 5 — awaiting PR review (Main.server.luau, default.project.json). Verified JSON parsing and code-review diff; Luau compiler and Rojo binary are unavailable in this environment.
- [ ] Gemini: lobby scene art upgrade — awaiting review (Lobby.server.luau, DESIGN.md, TESTING.md; did not touch Main.server.luau). Verified via manual Luau API/syntax audit, CFrame/bounds overlap check, and English-only check; Luau compiler and Rojo binary are unavailable in this environment.
- [ ] Pang Houzi (Muse): repo patrol, PR review/merge, packaging new builds, waiting on owner's v0.2 playtest feedback
- [x] English conversion: all repo docs and player-facing game text converted to English (2026-12-16)

## Next Candidates (start only with owner's go-ahead)
- [ ] Fix lobby/UI/game-feel issues from playtest feedback
- [ ] Balance playtesting: 15/20-wave difficulty curve, affordable DPS vs. wave HP
- [ ] A use for coins: tower unlock/purchase system (everything is owned by default right now)
- [ ] Add music (the settings toggle already records the preference)
- [ ] Multiplayer rooms/matchmaking (currently one shared match per server)

## Later Add-ons (after fundamentals are solid)
- [ ] Quest system and quest NPC storylines
- [ ] Hidden easter-egg towers, collectibles, secret corners
- [ ] Second map (gym / library), daily modifiers, endless-mode leaderboard
- [ ] Tower skins (self-made accessories)

## Done
- [x] v0.1 core tower defense (6 towers, 8 enemies, 20 waves) — 2026-12-16
- [x] v0.2 lobby-first build + void bug fixed + lobby UI — 2026-12-16, awaiting owner playtest
