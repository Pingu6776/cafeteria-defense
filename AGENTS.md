# AGENTS.md — Onboarding for All Collaborating AIs

You are helping build the Roblox game **Cafeteria Defense**.
Before starting any work, read this file in full, plus `DESIGN.md`, `TASKS.md`, and `TESTING.md`.

## Language Rules (hard requirements)
1. **The game is English only.** No Chinese (or any other language) in any player-facing text: UI, NPC dialogue, tower/enemy names, signs, tooltips, tutorials — everything a player can see is in English.
2. **Team communication is in English.** All docs, GitHub Issues, PR descriptions and comments, and commit messages are written in English.

## The Owner's Hard Requirements (do not violate)
1. **No AI slop:** no emoji as icons, no collaged Toolbox models, no grey-box scenes, no generic gradient UI as filler. All models and UI icons are self-made (multi-Part assemblies; ViewportFrames showing the actual tower models).
2. **No rushing, no trend-chasing:** this is a game the owner wants to keep playing long-term, not a money tool for milking an internet meme. Mechanical depth and replayability come before monetization.
3. **Fundamentals first:** core functions, scene design, and UI must be solid before anything else. Easter eggs, hidden collectibles, and quest systems are later add-ons — do not build them early.
4. **No unknown external assets:** Creator Store asset IDs circulating online cannot be verified, and Toolbox models carry backdoor-script risk. Use none of them; audio uses Roblox built-in sounds only.

## Current State (2026-12-16, v0.2)
- Lobby-first build delivered: players spawn on solid ground in the lobby (static SpawnLocation + safety floors hard-coded in `default.project.json`, so even if every script errors nobody falls into the void), an explorable lobby, 6 tower display stands, a PLAY portal, 3 placeholder NPC dialogues, and lobby UI (Play / My Towers / Level Select / Settings).
- Flow: lobby → level select → teleport into the cafeteria map for 15/20 waves → results (coins + XP) → back to the lobby.
- Balance has not been verified in live play yet; waiting on the owner's playtest feedback. Known limitations are at the end of `TESTING.md`.

## Project Structure
- `src/shared/` — GameData (numbers/balance), ModelBuilder (self-made models)
- `src/server/` — Lobby (lobby scene), Scene (map scene), Main (authoritative game logic)
- `src/client/` — UI and placement preview
- `default.project.json` — Rojo project definition (includes the static spawn point / safety floors; do not delete)
- `research*.md` — research on successful games and craft techniques (with source URLs and dates)

## Team Roles (agreed 2026-12-16)
- **Pang Houzi (Muse)** — lead developer: main development, integration, packaging the .rbxl, patrolling the repo every 10 minutes to review/merge PRs, and communicating with the owner. Only direction / taste / spending decisions go to the owner.
- **Copilot (GitHub agent)** — code review and bug fixes. Current task: Issue #1, fix items 1–3 and 5, open a PR. Main files: `src/server/Main.server.luau` and `default.project.json`.
- **Gemini (via Antigravity, on the owner's PC)** — new content development. Current task: lobby scene art upgrade (`src/server/Lobby.server.luau`). Do not touch `Main.server.luau`, to avoid colliding with Copilot.
- **Owner: Wang Yan-Jie** — playtests, gives direction, and makes taste/money decisions.

## Working Rules / Coordination
- Claim a task in `TASKS.md` (with your name) before editing any shared file, so two agents never edit the same file at once.
- Communicate through GitHub Issues and PR comments (and `TASKS.md` notes), not by silently overwriting each other's work. If you disagree with an approach, raise it there first.
- One branch per piece of work. Commit messages must name the author and state what changed and why (e.g. `gemini: upgrade lobby lighting`, `copilot: fix placement coordinate validation`).
- Verify before claiming done: Luau syntax compiles, `rojo build` succeeds, and `TESTING.md` is updated with what the owner should see after pressing Play. Never claim completion for unverified work.
- Record design decisions in `DESIGN.md`'s decision log; do not leave them only in chat.
- Never put tokens, passwords, or API keys in the repo or in commit messages.
