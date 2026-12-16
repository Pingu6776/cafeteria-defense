# DESIGN.md — Design Decision Log

Full research and sources: `research.md`, `research-td-games.md`, `research-craft.md`.
This file only records what has already been decided. Append new decisions below; do not rewrite old entries.

## Positioning
- Classic TDS-style loadout tower defense + cafeteria-meme readability; we do not compete with gacha giants on collection size.
- Defend the Fork Vault and stop the Principal from confiscating every fork. 1–4 player co-op, Quick mode 15 waves / Normal mode 20 waves.
- Long-term replayability first: decision density (tower placement / economy / targeting / upgrade timing), a mastery curve, deterministic progression. Monetization, if any, is skins/convenience only — no paid gacha.

## Locked Decisions
- **6 towers**, each with 3 levels and visible model/projectile changes; deterministic unlocks and per-type caps to prevent spam:
  Apple Fork Launcher (early DPS), Soup Ladle Splash Cannon (AoE), Chopstick Sniper (serving-counter high ground only; hits stealth/flying), Milk Carton Freezer (slow), Tray Stacker (economy), Lunch Bell (aura support).
- **Every enemy type teaches one counter:** basic / fast / swarm / armored / stealth / flying / tower-stunning mini-boss / Principal boss (three phases). Anchor-path movement, no Humanoids, to keep mobile performance.
- **Map:** an S-bend cafeteria; counter tops are sniper high-ground tiles; path arrows, green/red placement preview plus range ring.
- **Lobby first** (owner's direction, 2026-12-16): enter the lobby, look at towers, pick a level, then enter the map. Easter eggs / hidden towers / quest NPCs are later add-ons; fundamentals (functions/scene/UI) come first.
- **Visuals:** all models and icons self-made, zero emoji, zero external assets; small color palette, silhouette-first, scene trim and storytelling props, an apple-fork landmark. Details in the craft section of `research.md`.
- **Server-authoritative:** cash/placement/damage are validated by the server; player data saves to DataStore, and if Studio API access is off it falls back to in-memory saves without crashing.

## Decision Log
- 2026-12-16: Dropped the pord / Third Option theme; chose Cafeteria Defense instead.
- 2026-12-16: Prototypes were judged crude and boring (no self-made models, emoji icons, school-website-style UI). Bar raised: self-created models/UI, free Studio resources allowed only if verified safe, research successful games first, then innovate.
- 2026-12-16: v0.1 dropped players into the void on join (non-collidable floors + script-created spawn). Fix: spawn point and safety floors hard-coded statically in the project file, plus a fall rescue. Never revert to purely script-generated spawns.
- 2026-12-16: v0.2 lobby build delivered; easter eggs/quests deferred, fundamentals first.
- 2026-12-16 (Gemini): Upgraded lobby scene art in `Lobby.server.luau` while preserving all spawn, NPC, showcase stand, and portal layouts/interactions: added Marble/SmoothPlastic checkerboard floor with shade jitter and slate/brass perimeter trim, wall pilasters with sconces, wood ceiling coffers and central skylight with angled light shafts, serving counter front panels/tray rails/5 distinct 3D food wells/copper heat lamps/back prep shelves, per-stand cantilevered spotlights and tower-specific storytelling props, 4 varied dining tables, west-facing east-wall clock set to 3:12, double-sided aisle banners, southeast cork bulletin board, apple soda vending machine, water fountain, and stacked chairs (all self-made Parts; 2 shadow-casting lights total).
