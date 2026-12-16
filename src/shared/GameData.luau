-- GameData.luau — all balance definitions for Cafeteria Defense (shared by server and client)
-- Design basis: see research.md — 6 towers with distinct roles, per-type caps to prevent spam, and each enemy type teaches one counter.

local GameData = {}

GameData.StartCash = 260
GameData.StartLives = 20
GameData.SellRefund = 0.7
GameData.GridSize = 4 -- placement grid cell size (studs)

-- Tower definitions: levels[1..3]; cost is that level's price (level 1 = build cost, levels 2/3 = upgrade costs)
GameData.Towers = {
	Launcher = {
		Name = "Apple Fork Launcher",
		Desc = "Cheap and reliable, fires forks in rapid succession. Your early-game workhorse.",
		Role = "DPS",
		Cap = 14,
		Color = Color3.fromRGB(235, 64, 64),
		Levels = {
			{ Cost = 100, Damage = 6, Range = 17, Cooldown = 0.65 },
			{ Cost = 120, Damage = 11, Range = 18, Cooldown = 0.6 },
			{ Cost = 260, Damage = 20, Range = 20, Cooldown = 0.5 },
		},
	},
	Ladle = {
		Name = "Soup Ladle Splash Cannon",
		Desc = "Hurls a whole ladle of hot soup for splash damage that clears crowds.",
		Role = "AoE",
		Cap = 10,
		Color = Color3.fromRGB(245, 166, 35),
		Levels = {
			{ Cost = 220, Damage = 14, Range = 15, Cooldown = 1.7, Splash = 6 },
			{ Cost = 240, Damage = 26, Range = 16, Cooldown = 1.6, Splash = 7 },
			{ Cost = 520, Damage = 48, Range = 17, Cooldown = 1.45, Splash = 8.5 },
		},
	},
	Sniper = {
		Name = "Chopstick Sniper",
		Desc = "Can only be placed on the serving-counter high ground. Extreme range; can hit hidden and flying enemies.",
		Role = "Sniper",
		Cap = 8,
		HillOnly = true,
		CanHitHidden = true,
		CanHitFlying = true,
		Color = Color3.fromRGB(90, 200, 250),
		Levels = {
			{ Cost = 350, Damage = 55, Range = 42, Cooldown = 2.6 },
			{ Cost = 380, Damage = 110, Range = 46, Cooldown = 2.4 },
			{ Cost = 850, Damage = 240, Range = 52, Cooldown = 2.1 },
		},
	},
	Freezer = {
		Name = "Milk Carton Freezer",
		Desc = "Sprays icy milk to slow enemies down. The bane of Late Runners.",
		Role = "Slow",
		Cap = 8,
		Color = Color3.fromRGB(170, 225, 255),
		Levels = {
			{ Cost = 180, Damage = 2, Range = 15, Cooldown = 0.9, SlowFactor = 0.55, SlowTime = 1.6 },
			{ Cost = 200, Damage = 4, Range = 16, Cooldown = 0.85, SlowFactor = 0.45, SlowTime = 2.0 },
			{ Cost = 450, Damage = 8, Range = 18, Cooldown = 0.8, SlowFactor = 0.35, SlowTime = 2.6 },
		},
	},
	TrayStacker = {
		Name = "Tray Stacker",
		Desc = "Doesn't attack; produces forks at the end of each wave. Pays for itself in about 6 waves.",
		Role = "Economy",
		Cap = 8,
		Color = Color3.fromRGB(120, 220, 140),
		Levels = {
			{ Cost = 250, Income = 45 },
			{ Cost = 300, Income = 85 },
			{ Cost = 650, Income = 160 },
		},
	},
	Bell = {
		Name = "Lunch Bell",
		Desc = "Bell aura: towers in range gain fire rate and damage.",
		Role = "Support",
		Cap = 2,
		Color = Color3.fromRGB(255, 215, 90),
		Levels = {
			{ Cost = 300, Range = 18, FireRateBuff = 0.15, DamageBuff = 0.10 },
			{ Cost = 350, Range = 20, FireRateBuff = 0.22, DamageBuff = 0.16 },
			{ Cost = 800, Range = 23, FireRateBuff = 0.32, DamageBuff = 0.25 },
		},
	},
}
GameData.TowerOrder = { "Launcher", "Ladle", "Freezer", "Sniper", "TrayStacker", "Bell" }

-- Enemy definitions
GameData.Enemies = {
	Monitor = {
		Name = "Hall Monitor", HP = 26, Speed = 5.2, Reward = 7, Damage = 1, Scale = 1,
	},
	Runner = {
		Name = "Late Runner", HP = 20, Speed = 9.5, Reward = 8, Damage = 1, Scale = 0.95,
	},
	Swarm = {
		Name = "Queue Student", HP = 13, Speed = 6.4, Reward = 4, Damage = 1, Scale = 0.85,
	},
	ShieldTeacher = {
		Name = "Tray-Shield Teacher", HP = 150, Speed = 3.8, Reward = 18, Damage = 2, Scale = 1.1, Armor = 0.45,
	},
	Undercover = {
		Name = "Undercover Principal", HP = 90, Speed = 6.0, Reward = 22, Damage = 2, Scale = 1, Hidden = true,
	},
	Drone = {
		Name = "Confiscation Drone", HP = 70, Speed = 7.2, Reward = 20, Damage = 2, Scale = 1, Flying = true,
	},
	VicePrincipal = {
		Name = "Vice Principal", HP = 650, Speed = 3.4, Reward = 160, Damage = 6, Scale = 1.35, MiniBoss = true, StunAura = true,
	},
	Principal = {
		Name = "The Principal", HP = 2600, Speed = 2.9, Reward = 900, Damage = 20, Scale = 1.7, Boss = true,
	},
}

-- Waves: { {enemy type, count, interval in seconds}, ... }, 20 waves (quick mode uses the first 15)
GameData.Waves = {
	{ { "Monitor", 6, 1.1 } },
	{ { "Monitor", 10, 0.9 } },
	{ { "Monitor", 8, 0.8 }, { "Runner", 3, 0.7 } },
	{ { "Swarm", 16, 0.45 }, { "Monitor", 6, 0.8 } },
	{ { "Monitor", 10, 0.7 }, { "VicePrincipal", 1, 1 } },
	{ { "Runner", 12, 0.55 }, { "Swarm", 12, 0.4 } },
	{ { "ShieldTeacher", 4, 1.6 }, { "Monitor", 10, 0.6 } },
	{ { "Swarm", 26, 0.32 }, { "Runner", 8, 0.5 } },
	{ { "Undercover", 5, 1.2 }, { "Monitor", 12, 0.55 } },
	{ { "ShieldTeacher", 6, 1.4 }, { "VicePrincipal", 1, 1 }, { "Runner", 10, 0.5 } },
	{ { "Drone", 6, 1.1 }, { "Swarm", 20, 0.35 } },
	{ { "Runner", 20, 0.4 }, { "Undercover", 6, 1.0 } },
	{ { "ShieldTeacher", 10, 1.1 }, { "Drone", 6, 1.0 } },
	{ { "Swarm", 40, 0.26 }, { "ShieldTeacher", 6, 1.2 } },
	{ { "VicePrincipal", 2, 6 }, { "Undercover", 8, 0.9 }, { "Runner", 14, 0.45 } },
	{ { "Drone", 12, 0.8 }, { "ShieldTeacher", 10, 1.0 } },
	{ { "Runner", 30, 0.32 }, { "Swarm", 30, 0.28 } },
	{ { "Undercover", 14, 0.7 }, { "ShieldTeacher", 12, 0.9 } },
	{ { "VicePrincipal", 3, 5 }, { "Drone", 10, 0.8 }, { "Runner", 20, 0.4 } },
	{ { "Principal", 1, 1 }, { "Monitor", 16, 0.6 }, { "Runner", 16, 0.5 } },
}

-- Wave completion reward (forks)
function GameData.WaveReward(wave: number): number
	return 60 + wave * 14
end

-- Enemy HP scaling by wave (pressure comes mainly from composition; HP only rises slowly)
function GameData.HPScale(wave: number): number
	return 1 + (wave - 1) * 0.06
end

-- Map geometry (shared with scene building, so path/grid stay consistent)
-- Cafeteria bounds x∈[-62,62], z∈[-42,42]; the path is an S-curve with three horizontal lanes
GameData.PathPoints = {
	Vector3.new(-70, 0, -26),
	Vector3.new(34, 0, -26),
	Vector3.new(34, 0, 0),
	Vector3.new(-34, 0, 0),
	Vector3.new(-34, 0, 26),
	Vector3.new(52, 0, 26),
}
GameData.Bounds = { MinX = -58, MaxX = 58, MinZ = -38, MaxZ = 38 }
-- Serving-counter high ground (sniper-only): two counter sections
GameData.HillZones = {
	{ MinX = -24, MaxX = 24, MinZ = -19, MaxZ = -15, TopY = 4.2 },
	{ MinX = -24, MaxX = 24, MinZ = 15, MaxZ = 19, TopY = 4.2 },
}
-- No-placement zones (placeholder footprints for table clusters, kitchen, statue, vault, etc.)
GameData.BlockedZones = {
	{ MinX = -52, MaxX = -40, MinZ = -14, MaxZ = -6 },
	{ MinX = -52, MaxX = -40, MinZ = 6, MaxZ = 14 },
	{ MinX = 42, MaxX = 56, MinZ = -14, MaxZ = 14 },
	{ MinX = -8, MaxX = 8, MinZ = -9, MaxZ = 9 },
	{ MinX = 44, MaxX = 60, MinZ = 18, MaxZ = 34 },
}

local function inZone(x: number, z: number, zone): boolean
	return x >= zone.MinX and x <= zone.MaxX and z >= zone.MinZ and z <= zone.MaxZ
end

-- Checks whether a grid cell center can be placed on; returns (can place, ground Y)
function GameData.CanPlace(towerId: string, x: number, z: number): (boolean, number)
	local b = GameData.Bounds
	if x < b.MinX or x > b.MaxX or z < b.MinZ or z > b.MaxZ then
		return false, 0
	end
	-- Path width 7: a cell center within 5.5 of any path segment cannot be placed on
	local pts = GameData.PathPoints
	for i = 1, #pts - 1 do
		local a, c = pts[i], pts[i + 1]
		local ab = Vector2.new(c.X - a.X, c.Z - a.Z)
		local ap = Vector2.new(x - a.X, z - a.Z)
		local t = math.clamp(ap:Dot(ab) / ab:Dot(ab), 0, 1)
		local closest = Vector2.new(a.X, a.Z) + ab * t
		if (Vector2.new(x, z) - closest).Magnitude < 5.5 then
			return false, 0
		end
	end
	for _, zone in GameData.BlockedZones do
		if inZone(x, z, zone) then
			return false, 0
		end
	end
	local hillY = nil
	for _, zone in GameData.HillZones do
		if inZone(x, z, zone) then
			hillY = zone.TopY
		end
	end
	local def = GameData.Towers[towerId]
	if def and def.HillOnly then
		if hillY then
			return true, hillY
		end
		return false, 0
	end
	if hillY then
		return false, 0 -- countertop is reserved for the Chopstick Sniper
	end
	return true, 0
end

function GameData.SnapToGrid(pos: Vector3): (number, number)
	local g = GameData.GridSize
	return math.round(pos.X / g) * g, math.round(pos.Z / g) * g
end

return GameData
