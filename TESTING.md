# v0.2 Testing Guide

Open `~/workspace/roblox-game/cafeteria-defense-v0.2.rbxl` and press Play (F5).
(Or run `rojo serve` and sync `default.project.json` with the Studio plugin.)

## 1. Spawn (the v0.1 fall-into-the-void bug is fixed)
- You should spawn on the teal spawn pad on the south side of the **cafeteria lobby**, **standing on solid ground**, facing north.
- Behind you is the entrance arch with a sign reading "CAFETERIA DEFENSE".
- Even if the server scripts error, you cannot fall: the spawn point and the lobby/map safety floors are static objects hard-coded in `default.project.json`, independent of any script.
- Top-left is your profile panel (avatar, name, level, XP bar, coins); on the left are four buttons: Play / Towers / Quests / Settings. **The match HUD does not appear in the lobby.**

## 2. Exploring the Lobby (WASD to move, mouse to look around)
- A central red carpet leads north; in the middle is the slowly rotating **Apple Fork Shrine** (giant apple + gold/silver fork ring + halo).
- Three **tower display stands** on each side (east and west): the level-3 tower itself standing on a pedestal, a colored banner behind it, and a nameplate in front. Walk up to a nameplate and press **E (View Tower)** to open the Towers collection at that tower.
- In the center of the north wall is the glowing **PLAY portal** (green light gate + gold fork relief + lamp posts on both sides). Walk up and press **E** to open level select.
- Northwest is the serving counter (food warming trays, menu wall, red queue rope); northeast is the **level wall** (press E there to open level select too).
- Also: four sets of cafeteria tables and chairs, posters, a clock, potted plants, a tray return rack, a janitor closet door, hanging banners, and ring chandeliers. You can jump up and stand on walls, counters, tables, and display stands.
- **Lobby Art Upgrade Checkpoints (2026-12-16)**:
  - **Floor & Architecture**: Marble/SmoothPlastic checkerboard tiles with subtle shade jitter, slate/brass perimeter trim, wall pilasters with brass sconces, framed posters, central glass skylight flanked by ceiling coffers, afternoon window light shafts, west-facing east-wall clock with hour ticks (set to 3:12), and double-sided aisle banners ("CAFETERIA" / "DEFENSE").
  - **Serving Counter**: Paneled counter front with a 3-rail stainless tray slide, five distinct 3D food wells (steaming soup with ladle, curry & rice, apple salad, meatballs, cinnamon rolls) under copper heat lamps, segmented drooping red velvet queue ropes, back-wall prep shelves with hanging pans, and a napkin/cutlery/register station.
  - **Tables, Stands & Perimeter Props**: Four dining tables with condiment caddies and varied tray meals (plus Jay's notebook and pencil at the southeast table); each tower stand has a cantilevered pole spotlight, brass corner bollards, and tower-specific storytelling props (apple crate/fork rack, copper soup pot/bowls, ice crystals/milk stack, chopstick quiver/bullseye, mini tray tower/gold tokens, brass bell/gold apples); south/east corners feature a cork bulletin board ("CLUBS & INVENTIONS"), Apple Soda vending machine, water fountain, stacked chairs, and wet-floor sign by the janitor's closet.
  - **Flow Check**: Spawn position, all 6 tower plaque **E (View Tower)** prompts, PLAY portal and level wall **E** prompts, and all 3 NPC **E (Talk)** dialogues remain unobstructed and in English.

## 3. NPC Dialogue (walk up and press E to talk)
- **Lunch Lady Mei**: behind the serving counter, wearing a chef hat and holding a ladle.
- **Jay**: by the southeast tables, backpack on, toast in mouth; gives tower-defense tips.
- **Old Chen**: by the janitor closet on the east wall, holding a mop.
- The dialogue box sits at the bottom of the screen with a typewriter effect; press "Continue" for the next line (pressing it mid-typing shows the full line instantly), "Close" or Esc to end. This is greeting/tutorial dialogue for now — **there is no quest system yet** (that comes later).

## 4. UI Screens (left-side buttons)
- **Play → Level Select**: Cafeteria Classic (playable; thumbnail is a hand-drawn S-path scene), plus Gym / Library as locked cards (clicking shows a notice). Below, pick **Difficulty** (Normal / Hard: enemy HP +45%, kill forks +25%, results rewards +60%) and **Length** (Quick 15 waves / Normal 20 waves), then press "Solo Start" to enter the match.
- **Towers**: a grid of the 6 towers as 3D models; click one to see a large model on the right with its description, a Lv.1–3 stat table (damage / range / cooldown / special effect), and an "Owned" badge. All towers are available.
- **Quests**: placeholder screen (shows your level / wins / coins + a list of upcoming quests).
- **Settings**: Music (preference is recorded; the music itself comes later), Sound Effects (local mute, takes effect immediately), Damage Numbers toggle (immediate).
- Screens close by clicking the background, the X at top-right, or Esc; they auto-scale on phone-sized screens.

## 5. Match Flow
- Press Solo Start → you are teleported to the gathering point on the west side of the match map and the TD HUD appears (forks/lives/wave at the top, 6 tower cards at the bottom, Start Wave / speed / mode at bottom-right).
- Placing towers: click a tower card (or press 1–6) → move the mouse over the floor to see a ghost preview + range ring (green = valid, red = invalid) → click to place; Shift for repeat placement, Esc to cancel. The Chopstick Sniper only fits on the serving-counter high ground.
- Click a placed tower to upgrade / sell / switch targeting. Spacebar or the button starts the next wave.
- When the match ends (victory, or the vault is overrun) → results screen plus a toast at top-right granting rewards (coins + XP, possibly a level-up). Press "**Back to Lobby**" to teleport back and restore the lobby HUD, or "Play Again" to restart in place.
- Player data (coins/XP/level/wins) saves to DataStore; if API access is off in Studio testing it automatically falls back to in-memory saves (reset on restart) without errors.

## 6. Security and Spawn Regression
- Sending NaN or infinite placement coordinates should produce no tower placement and no model/CFrame errors.
- Match controls (starting waves, changing speed, restarting, or returning to lobby) should affect the match only from a player whose location is the match. Lobby players should not reset or control an active match.
- Starting a wave twice quickly should start only one wave.
- Enemy models should keep their intended body pose and should not drift farther out of position as they walk or fly.
- `MapSpawn` should exist in the static project data and remain usable even before `Scene.server.luau` creates its runtime map.

## Known Limitations
- Multiplayer: one shared match per server (anyone pressing start teleports everyone into the map; players who join mid-match wait in the lobby for the next match). No rooms/matchmaking.
- Quests, golden-fork treasure hunts, and secret rooms are **not in v0.2** (fundamentals first, per the owner's direction; they come later).
- Music is not added yet (the settings toggle records the preference first); sound effects are Roblox built-in sounds.
- All towers in the collection are owned by default; there is no unlock/purchase system yet, and coins currently only accumulate.
- Avatars use Roblox's official thumbnail service; offline Studio testing may show a blank avatar (with a backing frame).
