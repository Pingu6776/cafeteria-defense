# Cafeteria Defense

Defend the Fork Vault — don't let the Principal confiscate every fork. 1–4 player co-op tower defense, Quick mode 15 waves / Normal mode 20 waves.

## How to Play
- Click a tower card at the bottom (or press 1–6), then click the floor to place it. Hold Shift to place repeatedly, Esc to cancel.
- Click a placed tower to upgrade it (3 levels, the model changes), sell it, or switch targeting (First / Strongest / Last).
- The Chopstick Sniper can only be placed on the serving-counter high ground; the Lunch Bell buffs neighboring towers with an aura; the Tray Stacker produces forks every wave.
- Wave-end rewards + perfect-wave bonus + interest on saved forks; 2x speed toggle any time.
- Enemies: Hall Monitor, Late Runner, Queue Students, Tray-Shield Teacher (armored), Undercover Principal (stealth — only the sniper can hit him), Confiscation Drone (flying), Vice Principal (megaphone stuns towers), and the Principal himself (boss, three speed-up phases).

## Development
- Rojo project: run `rojo serve` and connect the Studio plugin for live sync, or open the packaged `cafeteria-defense-v0.2.rbxl` (lobby build) directly. Testing steps are in `TESTING.md`.
- Structure: `src/shared/` (GameData numbers, self-made ModelBuilder models), `src/server/` (Lobby, map Scene, authoritative Main logic), `src/client/` (UI and placement preview).
- All models and UI icons are self-made; no external assets, no emoji icons; audio uses Roblox built-in sounds.
- The game and all team communication are in English. See `AGENTS.md` for the rules every collaborator follows.
- Research and design decisions: `research.md`.
