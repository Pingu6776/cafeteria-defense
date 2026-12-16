-- Main.server.luau — Cafeteria Defense server-authoritative logic
-- Placement/cash/damage are all server-validated; enemies move along path waypoints (no Humanoid, for mobile performance).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local ModelBuilder = require(Shared:WaitForChild("ModelBuilder"))

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlaceTower = Remotes:WaitForChild("PlaceTower")
local UpgradeTower = Remotes:WaitForChild("UpgradeTower")
local SellTower = Remotes:WaitForChild("SellTower")
local SetTargetMode = Remotes:WaitForChild("SetTargetMode")
local StartWave = Remotes:WaitForChild("StartWave")
local SetSpeed = Remotes:WaitForChild("SetSpeed")
local RestartGame = Remotes:WaitForChild("RestartGame")
local GameStateEvent = Remotes:WaitForChild("GameState")
local FxEvent = Remotes:WaitForChild("Fx")
local StartMatchEvent = Remotes:WaitForChild("StartMatch")
local ReturnToLobbyEvent = Remotes:WaitForChild("ReturnToLobby")
local ProfileUpdateEvent = Remotes:WaitForChild("ProfileUpdate")
local ToastEvent = Remotes:WaitForChild("Toast")
local RequestSyncEvent = Remotes:WaitForChild("RequestSync")

-- Lobby sits at X=400, match map at the origin; spawn switching + teleports key off these two coordinates
local LOBBY_SPAWN_CF = CFrame.new(400, 3.5, 32)
local MAP_SPAWN_CF = CFrame.new(-52, 3.5, 26)
local playerLocation = {} -- [Player] = "Lobby" | "Match"

local SOUNDS = {
	Place = "rbxasset://sounds/action_jump_land.mp3",
	Shoot = "rbxasset://sounds/swordslash.wav",
	Splash = "rbxasset://sounds/impact_water.mp3",
	Sniper = "rbxasset://sounds/Rocket whoosh 01.wav",
	Coin = "rbxasset://sounds/clickfast.wav",
	Leak = "rbxasset://sounds/collide.wav",
	BossDie = "rbxasset://sounds/uuhhh.mp3",
	WaveClear = "rbxasset://sounds/action_jump.mp3",
}

local function playSound(parent: Instance, id: string, volume: number, pitch: number?)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = (pitch or 1) * (0.94 + math.random() * 0.12)
	s.Parent = parent
	s:Play()
	task.delay(2.5, function()
		s:Destroy()
	end)
end

-- ===== State =====
local state = {
	InMatch = false, -- false = everyone in the lobby; true = match in progress (Phase is the match sub-state)
	Difficulty = "Normal", -- Normal / Hard
	Rewarded = false, -- whether end-of-match rewards were already granted (anti-duplicate)
	MatchGen = 0, -- increments each match so stale wave coroutines invalidate themselves
	Phase = "Lobby", -- Lobby / Wave / Victory / Defeat
	Wave = 0,
	MaxWave = 15,
	Lives = GameData.StartLives,
	Speed = 1,
	Spawning = false,
	AutoStart = false,
	LeaksThisWave = 0,
}
local playerCash = {} -- [Player] = number
local towers = {} -- {Id, Type, Level, Owner, Model, Pos, CooldownLeft, TargetMode, Invested}
local enemies = {} -- {Id, Type, Model, HP, MaxHP, Dist, Speed, SlowUntil, SlowFactor, Parts, BaseCFs, WalkPhase, Dead}
local occupied = {} -- ["x,z"] = tower
local nextId = 1

local towersFolder = Instance.new("Folder")
towersFolder.Name = "Towers"
towersFolder.Parent = workspace
local enemiesFolder = Instance.new("Folder")
enemiesFolder.Name = "Enemies"
enemiesFolder.Parent = workspace
local fxFolder = Instance.new("Folder")
fxFolder.Name = "Fx"
fxFolder.Parent = workspace

-- Cumulative path length
local pathPts = GameData.PathPoints
local pathSegs = {}
local pathTotal = 0
for i = 1, #pathPts - 1 do
	local len = (pathPts[i + 1] - pathPts[i]).Magnitude
	table.insert(pathSegs, { A = pathPts[i], B = pathPts[i + 1], Len = len, Start = pathTotal })
	pathTotal += len
end

local function pathPosition(dist: number): (Vector3, Vector3)
	dist = math.clamp(dist, 0, pathTotal)
	for _, seg in pathSegs do
		if dist <= seg.Start + seg.Len then
			local t = seg.Len > 0 and (dist - seg.Start) / seg.Len or 0
			local pos = seg.A:Lerp(seg.B, t)
			local dir = (seg.B - seg.A).Unit
			return pos, dir
		end
	end
	local last = pathSegs[#pathSegs]
	return last.B, (last.B - last.A).Unit
end

local function broadcastState()
	local cash = {}
	for player, amount in playerCash do
		cash[player.UserId] = amount
	end
	local inMatchPlayers = {}
	for player, loc in playerLocation do
		if loc == "Match" then
			inMatchPlayers[player.UserId] = true
		end
	end
	GameStateEvent:FireAllClients({
		InMatch = state.InMatch,
		InMatchPlayers = inMatchPlayers,
		Difficulty = state.Difficulty,
		Phase = state.Phase,
		Wave = state.Wave,
		MaxWave = state.MaxWave,
		Lives = state.Lives,
		Speed = state.Speed,
		EnemiesLeft = #enemies,
		Cash = cash,
	})
end

local function addCash(player: Player, amount: number)
	if player and playerCash[player] ~= nil then
		playerCash[player] += amount
	end
end

-- ===== Profile (XP/Level/Wins) =====
local profileStore = nil
pcall(function()
	profileStore = DataStoreService:GetDataStore("CafeteriaDefense_v1")
end)
local profiles = {}

local PROFILE_DEFAULTS = { XP = 0, Wins = 0, Games = 0, Coins = 150 }
local function loadProfile(player: Player)
	local data = table.clone(PROFILE_DEFAULTS)
	if profileStore then
		local ok, result = pcall(function()
			return profileStore:GetAsync("player_" .. player.UserId)
		end)
		if ok and type(result) == "table" then
			for key, default in PROFILE_DEFAULTS do
				if type(result[key]) == "number" then
					data[key] = result[key]
				end
			end
		end
	end
	profiles[player] = data
	return data
end

-- Level curve: Lv L requires 120*(L-1)^2 XP
local function levelForXP(xp: number): number
	return math.floor(math.sqrt(math.max(xp, 0) / 120)) + 1
end
local function xpForLevel(level: number): number
	return 120 * (level - 1) * (level - 1)
end

local function sendProfile(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	local level = levelForXP(profile.XP)
	ProfileUpdateEvent:FireClient(player, {
		Coins = profile.Coins,
		XP = profile.XP,
		Level = level,
		XPIntoLevel = profile.XP - xpForLevel(level),
		XPForNext = xpForLevel(level + 1) - xpForLevel(level),
		Wins = profile.Wins,
		Games = profile.Games,
	})
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local lv = leaderstats:FindFirstChild("Level")
		if lv then lv.Value = level end
		local coins = leaderstats:FindFirstChild("Coins")
		if coins then coins.Value = profile.Coins end
		local xpVal = leaderstats:FindFirstChild("XP")
		if xpVal then xpVal.Value = profile.XP end
		local winsVal = leaderstats:FindFirstChild("Wins")
		if winsVal then winsVal.Value = profile.Wins end
	end
end

local function awardMeta(player: Player, coins: number, xp: number, reason: string)
	local profile = profiles[player]
	if not profile then
		return
	end
	local levelBefore = levelForXP(profile.XP)
	profile.Coins += coins
	profile.XP += xp
	sendProfile(player)
	ToastEvent:FireClient(player, ("%s  +%d coins · +%d XP"):format(reason, coins, xp), "Reward")
	local levelAfter = levelForXP(profile.XP)
	if levelAfter > levelBefore then
		ToastEvent:FireClient(player, ("Level up! You're now Lv.%d"):format(levelAfter), "LevelUp")
	end
end

local function difficultyMult(): number
	return state.Difficulty == "Hard" and 1.6 or 1
end

local function saveProfile(player: Player)
	local data = profiles[player]
	if not data or not profileStore then
		return
	end
	pcall(function()
		profileStore:SetAsync("player_" .. player.UserId, data)
	end)
end

-- ===== Players =====
local function teleportPlayer(player: Player, cf: CFrame)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		character:PivotTo(cf)
	end
end

local function onPlayerAdded(player: Player)
	playerCash[player] = GameData.StartCash
	playerLocation[player] = "Lobby"
	local profile = loadProfile(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	local xp = Instance.new("IntValue")
	xp.Name = "XP"
	xp.Value = profile.XP
	xp.Parent = leaderstats
	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = profile.Wins
	wins.Parent = leaderstats
	local level = Instance.new("IntValue")
	level.Name = "Level"
	level.Value = levelForXP(profile.XP)
	level.Parent = leaderstats
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = profile.Coins
	coins.Parent = leaderstats
	-- After respawn, keep the player in the correct area (lobby/map); guards against spawn-switch races
	player.CharacterAdded:Connect(function(character)
		task.defer(function()
			local root = character:FindFirstChild("HumanoidRootPart")
			if not root then
				return
			end
			local loc = playerLocation[player] or "Lobby"
			if loc == "Lobby" and root.Position.X < 200 then
				teleportPlayer(player, LOBBY_SPAWN_CF)
			elseif loc == "Match" and root.Position.X > 200 then
				teleportPlayer(player, MAP_SPAWN_CF)
			end
		end)
	end)
	sendProfile(player)
	broadcastState()
	task.delay(2, function()
		if player.Parent then
			sendProfile(player)
			broadcastState()
		end
	end)
end

local function onPlayerRemoving(player: Player)
	saveProfile(player)
	playerCash[player] = nil
	profiles[player] = nil
	playerLocation[player] = nil
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

-- ===== Towers =====
local function towerStats(tower)
	return GameData.Towers[tower.Type].Levels[tower.Level]
end

local function countTowers(player: Player, towerId: string): number
	local n = 0
	for _, t in towers do
		if t.Owner == player and t.Type == towerId then
			n += 1
		end
	end
	return n
end

local function attachRangeRing(model: Model, range: number)
	local ring = Instance.new("Part")
	ring.Name = "RangeRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.25, range * 2, range * 2)
	ring.CFrame = CFrame.new(0, 0.35, 0) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = Color3.fromRGB(255, 255, 255)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.92
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanTouch = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Parent = model
	return ring
end

local function buildTowerModel(tower)
	if tower.Model then
		tower.Model:Destroy()
	end
	local model = ModelBuilder.BuildTower(tower.Type, tower.Level)
	model:PivotTo(CFrame.new(tower.Pos))
	model:SetAttribute("TowerId", tower.Id)
	model:SetAttribute("TowerType", tower.Type)
	model:SetAttribute("Level", tower.Level)
	model:SetAttribute("OwnerId", tower.Owner.UserId)
	local stats = towerStats(tower)
	if stats.Range then
		attachRangeRing(model, stats.Range)
	end
	model.Parent = towersFolder
	tower.Model = model
end

PlaceTower.OnServerEvent:Connect(function(player: Player, towerId: any, gx: any, gz: any)
	if type(towerId) ~= "string" or type(gx) ~= "number" or type(gz) ~= "number" then
		return
	end
	if gx ~= gx or gz ~= gz or math.abs(gx) == math.huge or math.abs(gz) == math.huge then
		return
	end
	local def = GameData.Towers[towerId]
	if not def or not state.InMatch or playerLocation[player] ~= "Match"
		or state.Phase == "Victory" or state.Phase == "Defeat" then
		return
	end
	gx, gz = GameData.SnapToGrid(Vector3.new(gx, 0, gz))
	local canPlace, groundY = GameData.CanPlace(towerId, gx, gz)
	local key = gx .. "," .. gz
	if not canPlace or occupied[key] then
		return
	end
	if countTowers(player, towerId) >= def.Cap then
		return
	end
	local cost = def.Levels[1].Cost
	if (playerCash[player] or 0) < cost then
		return
	end
	playerCash[player] -= cost
	local tower = {
		Id = nextId, Type = towerId, Level = 1, Owner = player,
		Pos = Vector3.new(gx, groundY, gz), CooldownLeft = 0,
		TargetMode = "First", Invested = cost, Key = key, Yaw = 0,
	}
	nextId += 1
	occupied[key] = tower
	table.insert(towers, tower)
	buildTowerModel(tower)
	playSound(tower.Model.PrimaryPart or tower.Model, SOUNDS.Place, 0.7, 0.9)
	FxEvent:FireAllClients("PlacePuff", tower.Pos)
	broadcastState()
end)

local function findTower(id: any)
	for _, t in towers do
		if t.Id == id then
			return t
		end
	end
	return nil
end

UpgradeTower.OnServerEvent:Connect(function(player: Player, id: any)
	if not state.InMatch or playerLocation[player] ~= "Match" then
		return
	end
	local tower = findTower(id)
	if not tower or tower.Owner ~= player or tower.Level >= 3 then
		return
	end
	local cost = GameData.Towers[tower.Type].Levels[tower.Level + 1].Cost
	if (playerCash[player] or 0) < cost then
		return
	end
	playerCash[player] -= cost
	tower.Invested += cost
	tower.Level += 1
	buildTowerModel(tower)
	playSound(tower.Model, SOUNDS.WaveClear, 0.6, 1.3)
	FxEvent:FireAllClients("UpgradeBurst", tower.Pos)
	broadcastState()
end)

SellTower.OnServerEvent:Connect(function(player: Player, id: any)
	if not state.InMatch or playerLocation[player] ~= "Match" then
		return
	end
	local tower = findTower(id)
	if not tower or tower.Owner ~= player then
		return
	end
	addCash(player, math.floor(tower.Invested * GameData.SellRefund))
	occupied[tower.Key] = nil
	if tower.Model then
		tower.Model:Destroy()
	end
	for i, t in towers do
		if t == tower then
			table.remove(towers, i)
			break
		end
	end
	broadcastState()
end)

SetTargetMode.OnServerEvent:Connect(function(player: Player, id: any, mode: any)
	if not state.InMatch or playerLocation[player] ~= "Match" then
		return
	end
	local tower = findTower(id)
	if tower and tower.Owner == player and (mode == "First" or mode == "Strong" or mode == "Last") then
		tower.TargetMode = mode
	end
end)

-- ===== Enemies =====
local function makeHealthBar(model: Model, scale: number, isBoss: boolean)
	local anchor = Instance.new("Part")
	anchor.Name = "BarAnchor"
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.CFrame = CFrame.new(0, (isBoss and 9.5 or 6.1) * scale, 0)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.CastShadow = false
	anchor.Parent = model
	local gui = Instance.new("BillboardGui")
	gui.Name = "HealthBar"
	gui.Size = UDim2.fromOffset(isBoss and 150 or 74, isBoss and 16 or 10)
	gui.AlwaysOnTop = true
	gui.Parent = anchor
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(28, 26, 34)
	bg.BackgroundTransparency = 0.25
	bg.BorderSizePixel = 0
	bg.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = bg
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(110, 230, 120)
	fill.BorderSizePixel = 0
	fill.Parent = bg
	local corner2 = Instance.new("UICorner")
	corner2.CornerRadius = UDim.new(0.5, 0)
	corner2.Parent = fill
	return fill
end

local function spawnEnemy(enemyId: string, wave: number)
	local def = GameData.Enemies[enemyId]
	local partyScale = ({ 1, 1.6, 2.2, 2.8 })[math.clamp(#Players:GetPlayers(), 1, 4)]
	local hp = math.floor(def.HP * GameData.HPScale(wave) * partyScale * (state.Difficulty == "Hard" and 1.45 or 1))
	local model = ModelBuilder.BuildEnemy(enemyId)
	if def.Hidden then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.Transparency = math.max(d.Transparency, 0.55)
			end
		end
	end
	local startPos = pathPts[1]
	local flyY = def.Flying and 7 or 0
	model:PivotTo(CFrame.new(startPos.X, flyY, startPos.Z))
	model.Parent = enemiesFolder
	local baseCFs = {}
	local spawnPivot = model:GetPivot()
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			baseCFs[d] = d.CFrame * spawnPivot:Inverse()
		end
	end
	local enemy = {
		Id = nextId, Type = enemyId, Model = model, HP = hp, MaxHP = hp,
		Dist = 0, Speed = def.Speed, Def = def, FlyY = flyY,
		SlowUntil = 0, SlowFactor = 1, WalkPhase = math.random() * 6,
		BaseCFs = baseCFs, Dead = false, StunCd = 0,
		BarFill = makeHealthBar(model, def.Scale or 1, def.Boss or def.MiniBoss),
		Pos = Vector3.new(startPos.X, flyY, startPos.Z),
	}
	nextId += 1
	table.insert(enemies, enemy)
	if def.Boss then
		FxEvent:FireAllClients("BossBanner", def.Name)
	end
	return enemy
end

local function removeEnemy(enemy)
	if enemy.Model then
		enemy.Model:Destroy()
	end
	for i, e in enemies do
		if e == enemy then
			table.remove(enemies, i)
			break
		end
	end
end

local function damageEnemy(enemy, amount: number, sourcePlayer: Player?, isCrit: boolean?)
	if enemy.Dead then
		return
	end
	local def = enemy.Def
	if def.Armor then
		amount *= (1 - def.Armor)
	end
	enemy.HP -= amount
	if enemy.Def.Boss and enemy.HP > 0 then
		local frac = enemy.HP / enemy.MaxHP
		local phase = frac <= 0.25 and 3 or frac <= 0.5 and 2 or frac <= 0.75 and 1 or 0
		if phase > (enemy.Phase or 0) then
			enemy.Phase = phase
			enemy.Speed = enemy.Def.Speed * (1 + phase * 0.22)
			local lines = { "Forks are rationed!", "Everything confiscated!", "This is your final warning!" }
			FxEvent:FireAllClients("BossLine", lines[phase])
			playSound(workspace, SOUNDS.BossDie, 0.7, 1.4)
		end
	end
	FxEvent:FireAllClients("DamageNumber", enemy.Pos + Vector3.new(0, 5.5 * (def.Scale or 1), 0), math.floor(amount + 0.5), isCrit == true)
	if enemy.BarFill then
		local frac = math.clamp(enemy.HP / enemy.MaxHP, 0, 1)
		enemy.BarFill.Size = UDim2.fromScale(frac, 1)
		enemy.BarFill.BackgroundColor3 = frac > 0.5 and Color3.fromRGB(110, 230, 120)
			or frac > 0.25 and Color3.fromRGB(255, 200, 80) or Color3.fromRGB(255, 90, 80)
	end
	if enemy.HP <= 0 then
		enemy.Dead = true
		local cashReward = math.floor(def.Reward * (state.Difficulty == "Hard" and 1.25 or 1))
		if sourcePlayer then
			addCash(sourcePlayer, cashReward)
		else
			for player in playerCash do
				addCash(player, cashReward)
			end
		end
		FxEvent:FireAllClients("EnemyDeath", enemy.Pos, def.Boss or def.MiniBoss)
		if def.Boss or def.MiniBoss then
			playSound(workspace, SOUNDS.BossDie, 0.9, def.Boss and 0.7 or 1)
		end
		removeEnemy(enemy)
		broadcastState()
	end
end

-- ===== Projectiles =====
local projectiles = {}
local function fireProjectile(tower, target, stats, buffs)
	local muzzle = tower.Model and tower.Model:FindFirstChild("Muzzle", true)
	local from = muzzle and muzzle.WorldPosition or (tower.Pos + Vector3.new(0, 3.5, 0))
	local proj = Instance.new("Part")
	proj.Name = "Projectile"
	proj.Anchored = true
	proj.CanCollide = false
	proj.CanTouch = false
	proj.CanQuery = false
	proj.CastShadow = false
	local kind = tower.Type
	if kind == "Launcher" then
		-- Spinning mini apple
		proj.Shape = Enum.PartType.Ball
		proj.Size = Vector3.new(0.85, 0.85, 0.85)
		proj.Color = Color3.fromRGB(226, 48, 48)
		proj.Material = Enum.Material.SmoothPlastic
	elseif kind == "Ladle" then
		proj.Shape = Enum.PartType.Ball
		proj.Size = Vector3.new(1.5, 1.5, 1.5)
		proj.Color = Color3.fromRGB(255, 140, 40)
		proj.Material = Enum.Material.Neon
	elseif kind == "Sniper" then
		proj.Size = Vector3.new(0.22, 0.22, 2.4)
		proj.Color = Color3.fromRGB(160, 230, 255)
		proj.Material = Enum.Material.Neon
	elseif kind == "Freezer" then
		proj.Shape = Enum.PartType.Ball
		proj.Size = Vector3.new(0.95, 0.95, 0.95)
		proj.Color = Color3.fromRGB(190, 235, 255)
		proj.Material = Enum.Material.Glass
		proj.Transparency = 0.2
	end
	proj.CFrame = CFrame.new(from)
	proj.Parent = fxFolder
	-- Trail
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.3, 0)
	a0.Parent = proj
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.3, 0)
	a1.Parent = proj
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Lifetime = 0.25
	trail.Color = ColorSequence.new(proj.Color)
	trail.Transparency = NumberSequence.new(0.25, 1)
	trail.Parent = proj
	local speed = kind == "Sniper" and 130 or kind == "Ladle" and 42 or 68
	table.insert(projectiles, {
		Part = proj, Target = target, Speed = speed, Tower = tower,
		Stats = stats, DamageBuff = buffs.Damage, Spin = math.random() * 6,
		LastPos = target.Pos,
	})
	-- Firing sound + recoil (pivot jitter instead of scaling the tower body)
	local soundId = kind == "Sniper" and SOUNDS.Sniper or kind == "Ladle" and SOUNDS.Splash or SOUNDS.Shoot
	playSound(proj, soundId, kind == "Sniper" and 0.5 or 0.32, kind == "Freezer" and 1.5 or 1)
	FxEvent:FireAllClients("MuzzleFlash", from, kind)
end

local function impactProjectile(p)
	local target = p.Target
	local stats = p.Stats
	local damage = (stats.Damage or 0) * (1 + (p.DamageBuff or 0))
	local crit = math.random() < 0.08
	if crit then
		damage *= 1.8
	end
	local hitPos = p.Part.Position
	FxEvent:FireAllClients("HitBurst", hitPos, p.Tower.Type)
	if stats.Splash then
		for _, enemy in table.clone(enemies) do
			if not enemy.Dead and (enemy.Pos - hitPos).Magnitude <= stats.Splash + 1.5 then
				damageEnemy(enemy, damage, p.Tower.Owner, crit)
			end
		end
		playSound(workspace, SOUNDS.Splash, 0.45, 0.85)
	else
		if target and not target.Dead then
			if stats.SlowFactor then
				target.SlowFactor = math.min(target.SlowFactor, stats.SlowFactor)
				target.SlowUntil = os.clock() + stats.SlowTime
			end
			damageEnemy(target, damage, p.Tower.Owner, crit)
		end
	end
	p.Part:Destroy()
end

-- ===== Waves =====
local function endWave()
	state.Phase = "Lobby"
	local reward = GameData.WaveReward(state.Wave)
	local perfect = state.LeaksThisWave == 0
	for player in playerCash do
		local income = reward + (perfect and 30 or 0)
		-- Interest: saving pays (cap 60), making "upgrade now or save" a real decision
		income += math.min(60, math.floor((playerCash[player] or 0) * 0.05))
		for _, t in towers do
			if t.Owner == player and t.Type == "TrayStacker" then
				income += towerStats(t).Income
			end
		end
		addCash(player, income)
		local profile = profiles[player]
		if profile then
			profile.XP += 10 + state.Wave * 2
		end
	end
	playSound(workspace, SOUNDS.WaveClear, 0.6, 1.15)
	FxEvent:FireAllClients("WaveClear", state.Wave, reward + (perfect and 30 or 0))
	if state.Wave >= state.MaxWave then
		state.Phase = "Victory"
		if not state.Rewarded then
			state.Rewarded = true
			for player, profile in profiles do
				if playerLocation[player] == "Match" then
					profile.Wins += 1
					profile.Games += 1
					awardMeta(player,
						math.floor((80 + state.MaxWave * 4) * difficultyMult()),
						math.floor(150 * difficultyMult()), "Victory reward")
					saveProfile(player)
				end
			end
		end
		FxEvent:FireAllClients("Victory")
	end
	broadcastState()
end

local function runWave()
	local gen = state.MatchGen
	state.Phase = "Wave"
	state.Wave += 1
	state.Spawning = true
	state.LeaksThisWave = 0
	broadcastState()
	FxEvent:FireAllClients("WaveStart", state.Wave)
	local groups = GameData.Waves[state.Wave]
	for _, group in groups do
		local enemyId, count, interval = group[1], group[2], group[3]
		for _ = 1, count do
			if state.Phase ~= "Wave" or state.MatchGen ~= gen then
				return
			end
			spawnEnemy(enemyId, state.Wave)
			task.wait(interval / state.Speed)
		end
		task.wait(1.2 / state.Speed)
	end
	state.Spawning = false
end

StartWave.OnServerEvent:Connect(function(player: Player, maxWave: any)
	if not state.InMatch or playerLocation[player] ~= "Match"
		or state.Phase ~= "Lobby" or state.Spawning
		or state.Wave >= state.MaxWave then
		return
	end
	if state.Wave == 0 and (maxWave == 15 or maxWave == 20) then
		state.MaxWave = maxWave
	end
	state.Spawning = true
	task.spawn(runWave)
end)

SetSpeed.OnServerEvent:Connect(function(player: Player, speed: any)
	if not state.InMatch or playerLocation[player] ~= "Match" then
		return
	end
	if speed == 1 or speed == 2 then
		state.Speed = speed
		broadcastState()
	end
end)

local function resetMatch()
	for _, t in towers do
		if t.Model then
			t.Model:Destroy()
		end
	end
	for _, e in table.clone(enemies) do
		removeEnemy(e)
	end
	for _, p in projectiles do
		p.Part:Destroy()
	end
	table.clear(towers)
	table.clear(enemies)
	table.clear(projectiles)
	table.clear(occupied)
	state.Phase = "Lobby"
	state.Wave = 0
	state.Lives = GameData.StartLives
	state.Speed = 1
	state.Spawning = false
	state.Rewarded = false
	state.MatchGen += 1
	for player in playerCash do
		playerCash[player] = GameData.StartCash
	end
end

local function setSpawnMode(inMatch: boolean)
	local lobbySpawn = workspace:FindFirstChild("LobbySpawn")
	if lobbySpawn and lobbySpawn:IsA("SpawnLocation") then
		lobbySpawn.Enabled = not inMatch
	end
	local mapSpawn = workspace:FindFirstChild("MapSpawn", true)
	if mapSpawn and mapSpawn:IsA("SpawnLocation") then
		mapSpawn.Enabled = inMatch
	end
end

StartMatchEvent.OnServerEvent:Connect(function(player: Player, difficulty: any, maxWave: any)
	if playerLocation[player] ~= "Lobby" then
		return
	end
	if state.InMatch and state.Phase ~= "Victory" and state.Phase ~= "Defeat" then
		ToastEvent:FireClient(player, "Match in progress — finish this one before starting another!", "Info")
		return
	end
	resetMatch()
	state.InMatch = true
	state.Difficulty = difficulty == "Hard" and "Hard" or "Normal"
	state.MaxWave = maxWave == 20 and 20 or 15
	setSpawnMode(true)
	local offset = 0
	for _, p in Players:GetPlayers() do
		playerLocation[p] = "Match"
		teleportPlayer(p, MAP_SPAWN_CF + Vector3.new(offset % 3 * 4 - 4, 0, math.floor(offset / 3) * 4))
		offset += 1
		ToastEvent:FireClient(p, state.Difficulty == "Hard"
			and "Hard mode! Tougher enemies, bigger rewards." or "Match started! Place your towers and defend the Fork Vault!", "Info")
	end
	broadcastState()
end)

ReturnToLobbyEvent.OnServerEvent:Connect(function(player: Player)
	if not state.InMatch or playerLocation[player] ~= "Match" then
		return
	end
	resetMatch()
	state.InMatch = false
	setSpawnMode(false)
	local offset = 0
	for _, p in Players:GetPlayers() do
		playerLocation[p] = "Lobby"
		teleportPlayer(p, LOBBY_SPAWN_CF + Vector3.new(offset % 3 * 4 - 4, 0, math.floor(offset / 3) * 4))
		offset += 1
	end
	broadcastState()
end)

RestartGame.OnServerEvent:Connect(function(player: Player)
	if not state.InMatch or playerLocation[player] ~= "Match" then
		return
	end
	resetMatch()
	broadcastState()
end)

RequestSyncEvent.OnServerEvent:Connect(function(player: Player)
	sendProfile(player)
	broadcastState()
end)

-- Fall rescue: anyone below Y=-20 gets fished back to their area (belt-and-suspenders; the safety floor normally catches them)
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root.Position.Y < -20 then
				teleportPlayer(player, playerLocation[player] == "Match" and MAP_SPAWN_CF or LOBBY_SPAWN_CF)
				ToastEvent:FireClient(player, "Lunch Lady Mei fished you back!", "Info")
			end
		end
	end
end)

-- Autosave + save on shutdown
task.spawn(function()
	while true do
		task.wait(120)
		for player in profiles do
			saveProfile(player)
		end
	end
end)
game:BindToClose(function()
	for player in profiles do
		saveProfile(player)
	end
end)

-- ===== Main loop =====
local function bellBuffsFor(tower)
	local fireRate, damage = 0, 0
	for _, t in towers do
		if t.Type == "Bell" and t ~= tower then
			local stats = towerStats(t)
			if (t.Pos - tower.Pos).Magnitude <= stats.Range then
				fireRate = math.max(fireRate, stats.FireRateBuff)
				damage = math.max(damage, stats.DamageBuff)
			end
		end
	end
	return { FireRate = fireRate, Damage = damage }
end

local accumulator = 0
RunService.Heartbeat:Connect(function(dt)
	dt = math.min(dt, 0.1) * state.Speed
	accumulator += dt
	local now = os.clock()

	-- Enemy movement + walk animation
	for _, enemy in table.clone(enemies) do
		if enemy.Dead then
			continue
		end
		local slow = now < enemy.SlowUntil and enemy.SlowFactor or 1
		if slow == 1 then
			enemy.SlowFactor = 1
		end
		enemy.Dist += enemy.Speed * slow * dt
		enemy.WalkPhase += dt * enemy.Speed * 1.55
		if enemy.Dist >= pathTotal then
			-- Breached the vault
			state.Lives -= enemy.Def.Damage
			state.LeaksThisWave += 1
			FxEvent:FireAllClients("VaultHit", enemy.Def.Damage)
			playSound(workspace, SOUNDS.Leak, 0.8, 0.8)
			enemy.Dead = true
			removeEnemy(enemy)
			if state.Lives <= 0 then
				state.Lives = 0
				state.Phase = "Defeat"
				if not state.Rewarded then
					state.Rewarded = true
					for player, profile in profiles do
						if playerLocation[player] == "Match" then
							profile.Games += 1
							awardMeta(player,
								math.floor((15 + state.Wave * 2) * difficultyMult()),
								math.floor((20 + state.Wave * 4) * difficultyMult()), "Hard-fought reward")
							saveProfile(player)
						end
					end
				end
				FxEvent:FireAllClients("Defeat", state.Wave)
			end
			broadcastState()
			continue
		end
		local pos, dir = pathPosition(enemy.Dist)
		local bob = enemy.Def.Flying and math.sin(now * 3 + enemy.WalkPhase) * 0.35
			or math.abs(math.sin(enemy.WalkPhase)) * 0.22
		enemy.Pos = Vector3.new(pos.X, enemy.FlyY + bob, pos.Z)
		local yaw = math.atan2(dir.X, dir.Z)
		local rootCF = CFrame.new(enemy.Pos) * CFrame.Angles(0, yaw, 0)
		-- Move via the model pivot, then swing legs/arms (relative to the original CFrame)
		local model = enemy.Model
		if model then
			model:PivotTo(rootCF)
			for part, baseCF in enemy.BaseCFs do
				if part.Parent then
					part.CFrame = rootCF * baseCF
				end
			end
			if not enemy.Def.Flying then
				local swing = math.sin(enemy.WalkPhase) * 0.55
				for _, name in { "LegL", "LegR", "ArmL", "ArmR" } do
					local limb = model:FindFirstChild(name, true)
					if limb and limb:IsA("BasePart") then
						local sign = (name == "LegL" or name == "ArmR") and 1 or -1
						local hipY = enemy.Pos.Y + (name:sub(1, 3) == "Leg" and 1.7 or 3.55) * (enemy.Def.Scale or 1)
						local pivot = CFrame.new(limb.Position.X, hipY, limb.Position.Z)
						limb.CFrame = pivot * CFrame.Angles(swing * sign, yaw, 0) * pivot:Inverse() * limb.CFrame
					end
				end
			else
				for _, d in model:GetDescendants() do
					if d.Name == "Rotor" and d:IsA("BasePart") then
						d.CFrame = d.CFrame * CFrame.Angles(0, dt * 28, 0)
					end
				end
			end
		end
		-- Vice Principal megaphone stuns towers
		if enemy.Def.StunAura then
			enemy.StunCd -= dt
			if enemy.StunCd <= 0 then
				enemy.StunCd = 6
				for _, t in towers do
					if (t.Pos - enemy.Pos).Magnitude <= 20 then
						t.CooldownLeft = math.max(t.CooldownLeft, 2.2)
						FxEvent:FireAllClients("TowerStunned", t.Pos)
					end
				end
			end
		end
	end

	-- Tower targeting & firing
	for _, tower in towers do
		local stats = towerStats(tower)
		if not stats.Damage then
			continue
		end
		tower.CooldownLeft -= dt
		local def = GameData.Towers[tower.Type]
		local best, bestKey = nil, nil
		for _, enemy in enemies do
			if enemy.Dead then
				continue
			end
			if enemy.Def.Hidden and not def.CanHitHidden then
				continue
			end
			if enemy.Def.Flying and not def.CanHitFlying and tower.Type ~= "Launcher" then
				continue
			end
			local dist = (enemy.Pos - tower.Pos).Magnitude
			if dist > stats.Range then
				continue
			end
			local key
			if tower.TargetMode == "Strong" then
				key = enemy.HP
			elseif tower.TargetMode == "Last" then
				key = -enemy.Dist
			else
				key = enemy.Dist
			end
			if not best or key > bestKey then
				best, bestKey = enemy, key
			end
		end
		if best then
			-- Tower turns toward its target
			local targetYaw = math.atan2(best.Pos.X - tower.Pos.X, best.Pos.Z - tower.Pos.Z)
			local diff = (targetYaw - tower.Yaw + math.pi) % (math.pi * 2) - math.pi
			tower.Yaw += diff * math.min(1, dt * 10)
			if tower.Model then
				tower.Model:PivotTo(CFrame.new(tower.Pos) * CFrame.Angles(0, tower.Yaw, 0))
			end
			if tower.CooldownLeft <= 0 then
				local buffs = bellBuffsFor(tower)
				tower.CooldownLeft = stats.Cooldown / (1 + buffs.FireRate)
				fireProjectile(tower, best, stats, buffs)
			end
		end
	end

	-- Projectile flight (homing)
	for i = #projectiles, 1, -1 do
		local p = projectiles[i]
		local target = p.Target
		local aimPos = (target and not target.Dead)
			and (target.Pos + Vector3.new(0, 2.6 * (target.Def.Scale or 1), 0))
			or p.LastPos
		p.LastPos = aimPos
		local toTarget = aimPos - p.Part.Position
		local step = p.Speed * dt
		if toTarget.Magnitude <= math.max(step, 1.6) then
			table.remove(projectiles, i)
			impactProjectile(p)
		else
			p.Spin += dt * 14
			p.Part.CFrame = CFrame.lookAt(p.Part.Position + toTarget.Unit * step, aimPos)
				* CFrame.Angles(p.Spin, 0, 0)
		end
	end

	-- Wave-end check
	if state.Phase == "Wave" and not state.Spawning and #enemies == 0 then
		endWave()
	end

	-- Periodic broadcast (cash/enemy-count sync)
	if accumulator > 0.5 then
		accumulator = 0
		broadcastState()
	end
end)

broadcastState()
print("[Server] Cafeteria Defense ready")
