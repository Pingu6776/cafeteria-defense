> **Internal research notes (2026-12-16).** Lobby and UI patterns from Tower Defense Simulator (physical lobby, tower statues, edge HUD, inventory/inspect flow, level select) and how they were applied to the Cafeteria Defense v0.2 lobby. The body below is kept as originally written.

# Lobby & UI research (2026-12-16)

Sources: TDS official wiki https://tds.wiki/w/Gameplay ; https://www.towerdefensesimulator-wiki.wiki/guides/first-match/ ; https://tds.fandom.com/wiki/How_to_Play

## TDS lobby patterns
- Join → physical lobby + custom UI icons around screen edges: Store, Items/Inventory (tower loadout), Skills, Index, Settings, Party.
- Play flow: big Play button above loadout OR walk to matchmaking statues in lobby; choose solo/duo/trio/quad; mode vote inside match (Easy→Fallen).
- Inventory: grid of towers, select → inspect stats → Buy/Equip into loadout slots (5 slots).
- Daily login reward in lobby; tutorial walks new players statue→inventory→match with green arrow guidance.
- Victory/defeat returns to lobby with coins/EXP — lobby is home base, meta progression lives there.

## Applied to Cafeteria Defense v0.2
- Physical explorable cafeteria lobby (spawn here), tower statues on display stands = TDS statue pattern, PLAY portal door.
- Edge HUD: profile corner (level/XP/coins), left menu buttons (Play / Towers / Quests / Settings), big Play CTA.
- Towers screen = inventory grid with 3D ViewportFrame models + stats panel (inspect pattern).
- Level select = map cards + difficulty (Normal/Hard) + Solo, locked maps "coming soon".
- NPC quest givers + hidden golden forks = exploration reason to stay in lobby (Garden TD-style charm), secret tower statue easter egg.
- Match end returns to lobby.
